// Command api is the Arvi Home HTTP API.
//
//	api migrate       apply goose migrations
//	api ensure-role   set the arvi_home_api password from API_DB_PASSWORD
//	api serve         listen for HTTP
//	api boot          migrate, ensure-role, then serve (container entrypoint)
//	api healthcheck   exit 0 when /healthz returns 200
package main

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	// Zone data is not on the distroless rootfs.
	_ "time/tzdata"

	"github.com/St0mpie/arvi-home/api/internal/config"
	"github.com/St0mpie/arvi-home/api/internal/httpserver"
	"github.com/St0mpie/arvi-home/api/internal/migrate"
	"github.com/St0mpie/arvi-home/api/internal/store"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "%s\n", err)
		os.Exit(1)
	}
	slog.SetDefault(slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{Level: cfg.LogLevel})))

	cmd := "serve"
	if len(os.Args) > 1 {
		cmd = os.Args[1]
	}
	ctx := context.Background()
	if err := run(ctx, cmd, cfg); err != nil {
		slog.Error("exit", "command", cmd, "err", err)
		os.Exit(1)
	}
}

func run(ctx context.Context, cmd string, cfg config.Config) error {
	switch cmd {
	case "migrate":
		return migrateUp(ctx, cfg)
	case "ensure-role":
		return migrate.EnsureAPIRolePassword(ctx, cfg.MigrateDatabaseURL, cfg.APIDBPassword)
	case "serve":
		return serve(ctx, cfg)
	case "boot":
		if err := migrateUp(ctx, cfg); err != nil {
			return err
		}
		if err := migrate.EnsureAPIRolePassword(ctx, cfg.MigrateDatabaseURL, cfg.APIDBPassword); err != nil {
			return err
		}
		return serve(ctx, cfg)
	case "healthcheck":
		return healthcheck(cfg.HTTPAddr)
	default:
		return fmt.Errorf("unknown command %q (want migrate, ensure-role, serve, boot or healthcheck)", cmd)
	}
}

func migrateUp(ctx context.Context, cfg config.Config) error {
	dir, err := migrate.ResolveDir(cfg.MigrationsDir)
	if err != nil {
		return err
	}
	slog.Info("migrate", "dir", dir)
	if err := migrate.Up(ctx, cfg.MigrateDatabaseURL, dir); err != nil {
		return err
	}
	slog.Info("migrate", "result", "up to date")
	return nil
}

func serve(ctx context.Context, cfg config.Config) error {
	db, err := store.Connect(ctx, cfg.DatabaseURL)
	if err != nil {
		return err
	}
	defer db.Close()

	srv := &http.Server{
		Addr:              cfg.HTTPAddr,
		Handler:           httpserver.New(slog.Default(), db),
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       30 * time.Second,
		WriteTimeout:      30 * time.Second,
		IdleTimeout:       60 * time.Second,
		MaxHeaderBytes:    1 << 20,
	}

	errCh := make(chan error, 1)
	go func() {
		slog.Info("listening", "addr", cfg.HTTPAddr)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			errCh <- err
		}
		close(errCh)
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, os.Interrupt, syscall.SIGTERM)
	select {
	case err := <-errCh:
		return err
	case sig := <-stop:
		slog.Info("shutting down", "signal", sig.String())
	}

	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		return fmt.Errorf("shutdown: %w", err)
	}
	return nil
}

func healthcheck(addr string) error {
	host := addr
	if len(host) > 0 && host[0] == ':' {
		host = "127.0.0.1" + host
	}
	client := &http.Client{Timeout: 3 * time.Second}
	resp, err := client.Get("http://" + host + "/healthz")
	if err != nil {
		return fmt.Errorf("healthcheck: %w", err)
	}
	defer func() { _ = resp.Body.Close() }()
	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("healthcheck: %s", resp.Status)
	}
	return nil
}

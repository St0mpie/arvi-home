// Package migrate applies the forward-only goose migrations in db/migrations.
package migrate

import (
	"context"
	"database/sql"
	"fmt"
	"os"
	"path/filepath"

	"github.com/jackc/pgx/v5"
	_ "github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"
)

// ResolveDir finds the migrations directory. explicit wins, then
// MIGRATIONS_DIR, then a walk upward from the working directory.
func ResolveDir(explicit string) (string, error) {
	if explicit != "" {
		if err := dirExists(explicit); err != nil {
			return "", err
		}
		return explicit, nil
	}
	if env := os.Getenv("MIGRATIONS_DIR"); env != "" {
		if err := dirExists(env); err != nil {
			return "", err
		}
		return env, nil
	}
	wd, err := os.Getwd()
	if err != nil {
		return "", fmt.Errorf("migrate: working directory: %w", err)
	}
	dir := wd
	for {
		candidate := filepath.Join(dir, "db", "migrations")
		if st, statErr := os.Stat(candidate); statErr == nil && st.IsDir() {
			return candidate, nil
		}
		parent := filepath.Dir(dir)
		if parent == dir {
			break
		}
		dir = parent
	}
	return "", fmt.Errorf("migrate: db/migrations not found from %s", wd)
}

// Up applies any pending migrations. It is safe to call on every boot.
func Up(ctx context.Context, databaseURL, dir string) error {
	if databaseURL == "" {
		return fmt.Errorf("migrate: database url is required")
	}
	if err := dirExists(dir); err != nil {
		return err
	}
	db, err := sql.Open("pgx", databaseURL)
	if err != nil {
		return fmt.Errorf("migrate: open: %w", err)
	}
	defer func() { _ = db.Close() }()
	if err := db.PingContext(ctx); err != nil {
		return fmt.Errorf("migrate: ping: %w", err)
	}
	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("migrate: dialect: %w", err)
	}
	if err := goose.UpContext(ctx, db, dir); err != nil {
		return fmt.Errorf("migrate: up: %w", err)
	}
	return nil
}

// EnsureAPIRolePassword sets the login password for arvi_home_api.
// The password is never written into a migration. databaseURL must be a role
// allowed to ALTER ROLE (the migrator), not the API role itself.
func EnsureAPIRolePassword(ctx context.Context, databaseURL, password string) error {
	if databaseURL == "" {
		return fmt.Errorf("migrate: database url is required to set the API role password")
	}
	if password == "" {
		return fmt.Errorf("config: API_DB_PASSWORD is required")
	}
	conn, err := pgx.Connect(ctx, databaseURL)
	if err != nil {
		return fmt.Errorf("migrate: connect to set API role password: %w", err)
	}
	defer func() { _ = conn.Close(ctx) }()

	var statement string
	if err := conn.QueryRow(ctx, `
		SELECT format('ALTER ROLE arvi_home_api WITH LOGIN PASSWORD %L', $1::text)`,
		password,
	).Scan(&statement); err != nil {
		return fmt.Errorf("migrate: build API role password statement: %w", err)
	}
	if _, err := conn.Exec(ctx, statement); err != nil {
		return fmt.Errorf("migrate: set API role password: %w", err)
	}
	return nil
}

func dirExists(dir string) error {
	st, err := os.Stat(dir) //nolint:gosec // dir is the migrations path from config, not request input
	if err != nil {
		return fmt.Errorf("migrate: %s: %w", dir, err)
	}
	if !st.IsDir() {
		return fmt.Errorf("migrate: %s is not a directory", dir)
	}
	return nil
}

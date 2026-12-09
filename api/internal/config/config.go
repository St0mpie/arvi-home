// Package config loads process configuration from the environment.
// Missing required values stop the process before it listens or migrates.
package config

import (
	"fmt"
	"log/slog"
	"os"
	"strings"
)

// Config is the process configuration. DatabaseURL is the API role
// (arvi_home_api). MigrateDatabaseURL is the role that owns the schema.
type Config struct {
	DatabaseURL        string
	MigrateDatabaseURL string
	APIDBPassword      string
	HTTPAddr           string
	LogLevel           slog.Level
	MigrationsDir      string
}

// Load reads configuration from the environment.
func Load() (Config, error) {
	return LoadFrom(os.Getenv)
}

// LoadFrom reads configuration using getenv. Tests pass a map-backed function.
func LoadFrom(getenv func(string) string) (Config, error) {
	if getenv == nil {
		return Config{}, fmt.Errorf("config: getenv is required")
	}
	databaseURL := strings.TrimSpace(getenv("DATABASE_URL"))
	if databaseURL == "" {
		return Config{}, fmt.Errorf("config: DATABASE_URL is required")
	}
	migrateURL := strings.TrimSpace(getenv("MIGRATE_DATABASE_URL"))
	if migrateURL == "" {
		migrateURL = databaseURL
	}
	addr := strings.TrimSpace(getenv("HTTP_ADDR"))
	if addr == "" {
		addr = ":8080"
	}
	level, err := parseLevel(getenv("LOG_LEVEL"))
	if err != nil {
		return Config{}, err
	}
	return Config{
		DatabaseURL:        databaseURL,
		MigrateDatabaseURL: migrateURL,
		APIDBPassword:      getenv("API_DB_PASSWORD"),
		HTTPAddr:           addr,
		LogLevel:           level,
		MigrationsDir:      strings.TrimSpace(getenv("MIGRATIONS_DIR")),
	}, nil
}

func parseLevel(raw string) (slog.Level, error) {
	switch strings.ToLower(strings.TrimSpace(raw)) {
	case "", "info":
		return slog.LevelInfo, nil
	case "debug":
		return slog.LevelDebug, nil
	case "warn", "warning":
		return slog.LevelWarn, nil
	case "error":
		return slog.LevelError, nil
	default:
		return 0, fmt.Errorf("config: LOG_LEVEL must be debug, info, warn or error")
	}
}

package config_test

import (
	"strings"
	"testing"

	"github.com/St0mpie/arvi-home/api/internal/config"
)

func TestLoadMissingDatabaseURL(t *testing.T) {
	_, err := config.LoadFrom(func(string) string { return "" })
	if err == nil {
		t.Fatal("expected config to fail when DATABASE_URL is missing")
	}
	if !strings.Contains(err.Error(), "DATABASE_URL is required") {
		t.Fatalf("error %q does not say DATABASE_URL is required", err)
	}
}

func TestLoadDefaults(t *testing.T) {
	cfg, err := config.LoadFrom(func(key string) string {
		if key == "DATABASE_URL" {
			return "postgres://arvi_home_api:local-dev-only@localhost:5432/arvi_home?sslmode=disable"
		}
		return ""
	})
	if err != nil {
		t.Fatal(err)
	}
	if cfg.HTTPAddr != ":8080" {
		t.Fatalf("HTTPAddr = %q, want :8080", cfg.HTTPAddr)
	}
	if cfg.MigrateDatabaseURL != cfg.DatabaseURL {
		t.Fatal("MigrateDatabaseURL should fall back to DATABASE_URL")
	}
}

func TestLoadRejectsUnknownLogLevel(t *testing.T) {
	_, err := config.LoadFrom(func(key string) string {
		switch key {
		case "DATABASE_URL":
			return "postgres://example"
		case "LOG_LEVEL":
			return "loud"
		default:
			return ""
		}
	})
	if err == nil {
		t.Fatal("expected unknown LOG_LEVEL to fail")
	}
	if !strings.Contains(err.Error(), "LOG_LEVEL") {
		t.Fatalf("error %q does not mention LOG_LEVEL", err)
	}
}

package store_test

import (
	"context"
	"os"
	"path/filepath"
	"reflect"
	"runtime"
	"strings"
	"testing"

	"github.com/google/uuid"

	"github.com/St0mpie/arvi-home/api/internal/store"
)

func TestHouseholdFieldsAreUnexported(t *testing.T) {
	assertUnexported(t, reflect.TypeOf(store.Household{}))
	assertUnexported(t, reflect.TypeOf(store.Audit{}))
	assertUnexported(t, reflect.TypeOf(store.Store{}))
}

func assertUnexported(t *testing.T, typ reflect.Type) {
	t.Helper()
	if typ.NumField() == 0 {
		t.Fatalf("%s has no fields", typ.Name())
	}
	for i := 0; i < typ.NumField(); i++ {
		field := typ.Field(i)
		if field.IsExported() {
			t.Fatalf("%s.%s is exported, so another package could build it without Store.Household", typ.Name(), field.Name)
		}
	}
}

func TestNilStoreRejected(t *testing.T) {
	var zero store.Store
	_, err := zero.Household(uuid.MustParse("11111111-1111-1111-1111-111111111111"))
	if err == nil {
		t.Fatal("expected a zero store to fail")
	}
}

func TestZeroAuditRecordFails(t *testing.T) {
	var audit store.Audit
	_, err := audit.Record(context.Background(), store.Record{
		Via:    store.ViaSystem,
		Action: "household.create",
		Entity: "household",
	})
	if err == nil {
		t.Fatal("expected a zero audit handle to fail")
	}
}

func TestStoreQueriesAreHouseholdScoped(t *testing.T) {
	_, file, _, ok := runtime.Caller(0)
	if !ok {
		t.Fatal("runtime caller")
	}
	dir := filepath.Join(filepath.Dir(file), "queries")
	entries, err := os.ReadDir(dir)
	if err != nil {
		t.Fatal(err)
	}
	if len(entries) == 0 {
		t.Fatal("no store queries")
	}
	for _, entry := range entries {
		if entry.IsDir() || !strings.HasSuffix(entry.Name(), ".sql") {
			continue
		}
		body, err := os.ReadFile(filepath.Join(dir, entry.Name())) //nolint:gosec // query file is next to this test
		if err != nil {
			t.Fatal(err)
		}
		parts := strings.Split(string(body), "-- name:")
		sawQuery := false
		for _, part := range parts[1:] {
			sawQuery = true
			if !strings.Contains(part, "household_id") {
				t.Fatalf("%s has a query without household_id:\n%s", entry.Name(), part)
			}
		}
		if !sawQuery {
			t.Fatalf("%s has no named queries", entry.Name())
		}
	}
}

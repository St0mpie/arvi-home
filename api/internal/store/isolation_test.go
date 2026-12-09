package store

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/testcontainers/testcontainers-go"
	"github.com/testcontainers/testcontainers-go/modules/postgres"

	"github.com/St0mpie/arvi-home/api/internal/migrate"
)

var (
	testStore *Store
	testDSN   string
)

func TestMain(m *testing.M) {
	code := runIntegration(m)
	os.Exit(code)
}

func runIntegration(m *testing.M) int {
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Minute)
	defer cancel()

	pg, err := postgres.Run(ctx,
		"pgvector/pgvector:pg16",
		postgres.WithDatabase("arvi_home"),
		postgres.WithUsername("arvi"),
		postgres.WithPassword("local-dev-only"),
		postgres.BasicWaitStrategies(),
	)
	if err != nil {
		fmt.Fprintf(os.Stderr, "postgres container: %v\n", err)
		return 1
	}
	defer func() {
		_ = testcontainers.TerminateContainer(pg)
	}()

	dsn, err := pg.ConnectionString(ctx, "sslmode=disable")
	if err != nil {
		fmt.Fprintf(os.Stderr, "connection string: %v\n", err)
		return 1
	}
	dir, err := migrationsDir()
	if err != nil {
		fmt.Fprintf(os.Stderr, "migrations: %v\n", err)
		return 1
	}
	if err := migrate.Up(ctx, dsn, dir); err != nil {
		fmt.Fprintf(os.Stderr, "migrate: %v\n", err)
		return 1
	}
	st, err := Connect(ctx, dsn)
	if err != nil {
		fmt.Fprintf(os.Stderr, "connect: %v\n", err)
		return 1
	}
	defer st.Close()
	testStore = st
	testDSN = dsn
	return m.Run()
}

func TestHouseholdRequiresID(t *testing.T) {
	_, err := testStore.Household(uuid.Nil)
	if !errors.Is(err, ErrHouseholdIDRequired) {
		t.Fatalf("err = %v, want ErrHouseholdIDRequired", err)
	}
}

func TestHouseholdIsolation(t *testing.T) {
	ctx := context.Background()
	householdA := insertHousehold(t, ctx, "Household A")
	householdB := insertHousehold(t, ctx, "Household B")

	handleA, err := testStore.Household(householdA)
	if err != nil {
		t.Fatal(err)
	}
	handleB, err := testStore.Household(householdB)
	if err != nil {
		t.Fatal(err)
	}

	if _, err := handleA.Audit().Record(ctx, Record{
		Via:    ViaSystem,
		Action: "household.create",
		Entity: "household",
		After:  map[string]string{"name": "Household A"},
	}); err != nil {
		t.Fatal(err)
	}
	if _, err := handleB.Audit().Record(ctx, Record{
		Via:    ViaUI,
		Action: "member.add",
		Entity: "member",
		After:  map[string]string{"name": "Household B"},
	}); err != nil {
		t.Fatal(err)
	}

	// A row written outside the store, still owned by B, must stay invisible to A.
	if _, err := testStore.pool.Exec(ctx, `
		INSERT INTO audit_log (household_id, via, action, entity)
		VALUES ($1, 'system', 'consent.given', 'consent_record')`, householdB); err != nil {
		t.Fatal(err)
	}

	rows, err := handleA.Audit().List(ctx)
	if err != nil {
		t.Fatal(err)
	}
	if len(rows) != 1 {
		t.Fatalf("household A saw %d rows, want 1", len(rows))
	}
	if rows[0].HouseholdID != householdA {
		t.Fatalf("row household = %s, want %s", rows[0].HouseholdID, householdA)
	}
	if rows[0].Action != "household.create" {
		t.Fatalf("action = %s", rows[0].Action)
	}
	if string(rows[0].AfterJSON) == "" {
		t.Fatal("expected after_json")
	}

	rowsB, err := handleB.Audit().List(ctx)
	if err != nil {
		t.Fatal(err)
	}
	if len(rowsB) != 2 {
		t.Fatalf("household B saw %d rows, want 2", len(rowsB))
	}
	for _, row := range rowsB {
		if row.HouseholdID != householdB {
			t.Fatalf("household B list included %s", row.HouseholdID)
		}
	}
}

func TestWithTxRollsBackAuditRecord(t *testing.T) {
	ctx := context.Background()
	hid := insertHousehold(t, ctx, "Rollback household")
	handle, err := testStore.Household(hid)
	if err != nil {
		t.Fatal(err)
	}
	want := errors.New("stop")
	err = handle.WithTx(ctx, func(ctx context.Context, tx Household) error {
		if tx.ID() != hid {
			t.Fatalf("tx household = %s, want %s", tx.ID(), hid)
		}
		if _, err := tx.Audit().Record(ctx, Record{
			Via:    ViaAI,
			Action: "ai_action.applied",
			Entity: "ai_action",
		}); err != nil {
			return err
		}
		return want
	})
	if !errors.Is(err, want) {
		t.Fatalf("err = %v, want stop", err)
	}
	rows, err := handle.Audit().List(ctx)
	if err != nil {
		t.Fatal(err)
	}
	if len(rows) != 0 {
		t.Fatalf("rolled back transaction left %d rows", len(rows))
	}
}

func TestAPIRoleCannotUpdateOrDeleteAuditLog(t *testing.T) {
	ctx := context.Background()
	hid := insertHousehold(t, ctx, "Role household")
	handle, err := testStore.Household(hid)
	if err != nil {
		t.Fatal(err)
	}
	entry, err := handle.Audit().Record(ctx, Record{
		Via:    ViaSystem,
		Action: "permission.set",
		Entity: "member_permission",
	})
	if err != nil {
		t.Fatal(err)
	}

	conn, err := pgx.Connect(ctx, testDSN)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = conn.Close(ctx) }()
	if _, err := conn.Exec(ctx, `SET ROLE arvi_home_api`); err != nil {
		t.Fatal(err)
	}

	var action string
	if err := conn.QueryRow(ctx, `SELECT action FROM audit_log WHERE id = $1`, entry.ID).Scan(&action); err != nil {
		t.Fatalf("API role should be able to read audit_log: %v", err)
	}

	_, err = conn.Exec(ctx, `UPDATE audit_log SET action = 'tampered' WHERE id = $1`, entry.ID)
	assertInsufficientPrivilege(t, err)
	_, err = conn.Exec(ctx, `DELETE FROM audit_log WHERE id = $1`, entry.ID)
	assertInsufficientPrivilege(t, err)

	// The owner is also blocked by the append-only trigger. Reset the role first.
	if _, err := conn.Exec(ctx, `RESET ROLE`); err != nil {
		t.Fatal(err)
	}
	_, err = conn.Exec(ctx, `UPDATE audit_log SET action = 'tampered' WHERE id = $1`, entry.ID)
	var pgErr *pgconn.PgError
	if !errors.As(err, &pgErr) || pgErr.Code != "P0001" {
		t.Fatalf("owner update err = %v, want append_only SQLSTATE P0001", err)
	}
}

func assertInsufficientPrivilege(t *testing.T, err error) {
	t.Helper()
	var pgErr *pgconn.PgError
	if !errors.As(err, &pgErr) || pgErr.Code != "42501" {
		t.Fatalf("err = %v, want SQLSTATE 42501 insufficient_privilege", err)
	}
}

func insertHousehold(t *testing.T, ctx context.Context, name string) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := testStore.pool.QueryRow(ctx, `
		INSERT INTO household (name, privacy_notice_version)
		VALUES ($1, 'test-notice')
		RETURNING id`, name).Scan(&id)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func migrationsDir() (string, error) {
	_, file, _, ok := runtime.Caller(0)
	if !ok {
		return "", fmt.Errorf("runtime caller")
	}
	dir := filepath.Dir(file)
	for i := 0; i < 8; i++ {
		candidate := filepath.Join(dir, "db", "migrations")
		if st, err := os.Stat(candidate); err == nil && st.IsDir() {
			return candidate, nil
		}
		dir = filepath.Dir(dir)
	}
	return "", fmt.Errorf("db/migrations not found from %s", file)
}

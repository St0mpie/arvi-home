// Package store is the only way application code touches household data.
//
// A Household handle is returned by Store.Household. Its fields are
// unexported, so another package cannot build one and cannot call a
// repository without a household id. That is the compile-time choke-point
// (the Tradesman Store.Tenant pattern, renamed for a household).
package store

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
	pgxuuid "github.com/vgarvardt/pgx-google-uuid/v5"

	"github.com/St0mpie/arvi-home/api/internal/store/sqlc"
)

// ErrHouseholdIDRequired is returned when Store.Household is called with a nil id.
var ErrHouseholdIDRequired = errors.New("store: household id is required")

// Store owns the connection pool. It is not household-scoped.
type Store struct {
	pool *pgxpool.Pool
	q    *sqlc.Queries
}

// Connect dials Postgres and registers the uuid codec used by sqlc.
func Connect(ctx context.Context, databaseURL string) (*Store, error) {
	if databaseURL == "" {
		return nil, fmt.Errorf("store: database url is required")
	}
	cfg, err := pgxpool.ParseConfig(databaseURL)
	if err != nil {
		return nil, fmt.Errorf("store: parse database url: %w", err)
	}
	cfg.AfterConnect = func(ctx context.Context, conn *pgx.Conn) error {
		pgxuuid.Register(conn.TypeMap())
		return nil
	}
	pool, err := pgxpool.NewWithConfig(ctx, cfg)
	if err != nil {
		return nil, fmt.Errorf("store: connect: %w", err)
	}
	if err := pool.Ping(ctx); err != nil {
		pool.Close()
		return nil, fmt.Errorf("store: ping: %w", err)
	}
	return &Store{pool: pool, q: sqlc.New(pool)}, nil
}

// Close releases the pool.
func (s *Store) Close() {
	if s != nil && s.pool != nil {
		s.pool.Close()
	}
}

// Ping checks that the pool can reach Postgres. /healthz uses it.
func (s *Store) Ping(ctx context.Context) error {
	if s == nil || s.pool == nil {
		return errors.New("store: no database")
	}
	return s.pool.Ping(ctx)
}

// Household returns the handle for one household. Repository methods exist
// only on this handle, so a caller cannot query without a household id.
func (s *Store) Household(id uuid.UUID) (Household, error) {
	if s == nil || s.pool == nil || s.q == nil {
		return Household{}, fmt.Errorf("store: database is not connected")
	}
	if id == uuid.Nil {
		return Household{}, ErrHouseholdIDRequired
	}
	return Household{id: id, q: s.q, pool: s.pool}, nil
}

// Household is a repository handle bound to one household.
// Other packages cannot set its fields.
type Household struct {
	id   uuid.UUID
	q    *sqlc.Queries
	pool *pgxpool.Pool
}

// ID is the household this handle is bound to.
func (h Household) ID() uuid.UUID { return h.id }

// WithTx runs fn in a transaction that keeps the same household id.
// The handle passed to fn has no pool of its own, so it cannot begin
// another transaction.
func (h Household) WithTx(ctx context.Context, fn func(ctx context.Context, tx Household) error) error {
	if h.id == uuid.Nil || h.q == nil {
		return fmt.Errorf("store: household handle is empty")
	}
	if h.pool == nil {
		return fmt.Errorf("store: WithTx called on a household handle that is already in a transaction")
	}
	if fn == nil {
		return fmt.Errorf("store: transaction function is required")
	}
	pgtx, err := h.pool.Begin(ctx)
	if err != nil {
		return fmt.Errorf("store: begin: %w", err)
	}
	defer func() { _ = pgtx.Rollback(ctx) }()

	txHousehold := Household{id: h.id, q: h.q.WithTx(pgtx)}
	if err := fn(ctx, txHousehold); err != nil {
		return err
	}
	if err := pgtx.Commit(ctx); err != nil {
		return fmt.Errorf("store: commit: %w", err)
	}
	return nil
}

func (h Household) ready() error {
	if h.id == uuid.Nil || h.q == nil {
		return fmt.Errorf("store: household handle is empty")
	}
	return nil
}

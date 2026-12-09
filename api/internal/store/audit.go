package store

import (
	"context"
	"encoding/json"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/St0mpie/arvi-home/api/internal/store/sqlc"
)

// Via is how an audit row was produced. Values match the audit_via enum.
type Via string

const (
	ViaUI     Via = "ui"
	ViaAI     Via = "ai"
	ViaSystem Via = "system"
)

// Record is one audit event. HouseholdID is not a field: the Household
// handle supplies it, so a caller cannot write another household's log.
type Record struct {
	ActorMemberID *uuid.UUID
	Via           Via
	Action        string
	Entity        string
	EntityID      *uuid.UUID
	Before        any
	After         any
}

// Entry is one stored audit row.
type Entry struct {
	ID            int64
	HouseholdID   uuid.UUID
	ActorMemberID *uuid.UUID
	Via           Via
	Action        string
	Entity        string
	EntityID      *uuid.UUID
	BeforeJSON    json.RawMessage
	AfterJSON     json.RawMessage
	At            time.Time
}

// Audit is the audit log for one household.
type Audit struct {
	household Household
}

// Audit returns the audit log repository for this household.
func (h Household) Audit() Audit {
	return Audit{household: h}
}

// Record appends one audit row for this household.
func (a Audit) Record(ctx context.Context, in Record) (Entry, error) {
	if err := a.household.ready(); err != nil {
		return Entry{}, err
	}
	if err := in.validate(); err != nil {
		return Entry{}, err
	}
	before, err := marshalJSON(in.Before)
	if err != nil {
		return Entry{}, err
	}
	after, err := marshalJSON(in.After)
	if err != nil {
		return Entry{}, err
	}
	row, err := a.household.q.InsertAuditLog(ctx, sqlc.InsertAuditLogParams{
		HouseholdID:   a.household.id,
		ActorMemberID: uuidPtr(in.ActorMemberID),
		Via:           sqlc.AuditVia(in.Via),
		Action:        in.Action,
		Entity:        in.Entity,
		EntityID:      uuidPtr(in.EntityID),
		BeforeJson:    before,
		AfterJson:     after,
	})
	if err != nil {
		return Entry{}, fmt.Errorf("audit: record: %w", err)
	}
	entry, err := entryFrom(row)
	if err != nil {
		return Entry{}, err
	}
	return entry, nil
}

// List returns this household's audit rows, newest first.
// Rows from any other household are not included.
func (a Audit) List(ctx context.Context) ([]Entry, error) {
	if err := a.household.ready(); err != nil {
		return nil, err
	}
	rows, err := a.household.q.ListAuditLogByHousehold(ctx, a.household.id)
	if err != nil {
		return nil, fmt.Errorf("audit: list: %w", err)
	}
	out := make([]Entry, 0, len(rows))
	for _, row := range rows {
		entry, err := entryFrom(row)
		if err != nil {
			return nil, err
		}
		if entry.HouseholdID != a.household.id {
			return nil, fmt.Errorf("audit: list returned household %s on handle %s", entry.HouseholdID, a.household.id)
		}
		out = append(out, entry)
	}
	return out, nil
}

func (in Record) validate() error {
	switch in.Via {
	case ViaUI, ViaAI, ViaSystem:
	default:
		return fmt.Errorf("audit: via must be ui, ai or system")
	}
	if in.Action == "" {
		return fmt.Errorf("audit: action is required")
	}
	if in.Entity == "" {
		return fmt.Errorf("audit: entity is required")
	}
	return nil
}

func marshalJSON(v any) ([]byte, error) {
	if v == nil {
		return nil, nil
	}
	b, err := json.Marshal(v)
	if err != nil {
		return nil, fmt.Errorf("audit: marshal json: %w", err)
	}
	return b, nil
}

func uuidPtr(id *uuid.UUID) pgtype.UUID {
	if id == nil || *id == uuid.Nil {
		return pgtype.UUID{}
	}
	return pgtype.UUID{Bytes: *id, Valid: true}
}

func entryFrom(row sqlc.AuditLog) (Entry, error) {
	if !row.At.Valid {
		return Entry{}, fmt.Errorf("audit: row %d has no timestamp", row.ID)
	}
	return Entry{
		ID:            row.ID,
		HouseholdID:   row.HouseholdID,
		ActorMemberID: uuidFromPG(row.ActorMemberID),
		Via:           Via(row.Via),
		Action:        row.Action,
		Entity:        row.Entity,
		EntityID:      uuidFromPG(row.EntityID),
		BeforeJSON:    rawOrNil(row.BeforeJson),
		AfterJSON:     rawOrNil(row.AfterJson),
		At:            row.At.Time,
	}, nil
}

func uuidFromPG(v pgtype.UUID) *uuid.UUID {
	if !v.Valid {
		return nil
	}
	id := uuid.UUID(v.Bytes)
	return &id
}

func rawOrNil(b []byte) json.RawMessage {
	if len(b) == 0 {
		return nil
	}
	out := make(json.RawMessage, len(b))
	copy(out, b)
	return out
}

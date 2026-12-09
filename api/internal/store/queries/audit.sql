-- name: InsertAuditLog :one
INSERT INTO audit_log (
    household_id,
    actor_member_id,
    via,
    action,
    entity,
    entity_id,
    before_json,
    after_json
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8
)
RETURNING
    id,
    household_id,
    actor_member_id,
    via,
    action,
    entity,
    entity_id,
    before_json,
    after_json,
    at;

-- name: ListAuditLogByHousehold :many
SELECT
    id,
    household_id,
    actor_member_id,
    via,
    action,
    entity,
    entity_id,
    before_json,
    after_json,
    at
FROM audit_log
WHERE household_id = $1
ORDER BY at DESC, id DESC;

# Arvi Home

Household meal planning, pantry and shopping assistant for Arvi Holdings.

Phase 1 planning lives in [`docs/planning/`](docs/planning/README.md). Rules for working in this repo are in [`CLAUDE.md`](CLAUDE.md).

This branch is the foundation: a Go API, Postgres 16 with pgvector, and a Flutter shell. Auth, households as a product feature, and the meal planner come in later tasks.

## Requirements

- Docker with Compose v2
- Go 1.26.12
- Flutter stable (the app shell). The API can be run without Flutter.

## Run it locally

From the repo root:

```bash
cp .env.example .env
make up
curl -sS localhost:8080/healthz
```

`make up` starts Postgres (pgvector), Mailpit, MinIO and the API, applies the migrations, and waits until the health check passes. A healthy response is HTTP 200:

```json
{"status":"ok","database":"ok"}
```

Stop it with `make down`.

The values in `.env.example` are placeholders for the database on your machine. Do not point them at a shared or production database.

### Run the API on the host instead of in Docker

Useful when you want `go run` and a debugger. Postgres still comes from Docker.

```bash
cp .env.example .env
docker compose up -d db mailpit minio
make migrate
make serve
```

In another terminal:

```bash
curl -sS localhost:8080/healthz
```

`make migrate` applies `db/migrations` as the database owner, then sets the `arvi_home_api` password from `API_DB_PASSWORD`. The server connects as `arvi_home_api`. That role cannot update or delete `audit_log`.

Mailpit is on <http://localhost:8025> (SMTP port 1025). MinIO is on <http://localhost:9001> (S3 port 9000). Nothing in the API calls them yet. The MinIO image is the public Bitnami legacy build, because `minio/minio` on Docker Hub is not anonymously pullable.

### Tests and lint

```bash
make test
make lint
```

Go integration tests start their own Postgres with pgvector via testcontainers. Docker must be running. Flutter tests need the Flutter SDK.

Regenerate sqlc (and the Flutter Riverpod code) with `make gen`.

## Layout

```
api/             Go API (chi, pgx, sqlc, goose)
app/             Flutter app (Riverpod, go_router)
db/migrations/   goose migrations, forward-only
docs/planning/   Phase 1 plan
```

.PHONY: up down migrate serve test lint gen

GO ?= go

# Start Postgres, Mailpit, MinIO and the API. Blocks until /healthz is healthy.
up:
	docker compose --profile app up -d --build --wait

down:
	docker compose --profile app down

# Apply migrations and set the API role password. Requires .env.
migrate:
	@test -f .env || (echo "Copy .env.example to .env first" && exit 1)
	set -a; . ./.env; set +a; \
		$(GO) -C api run ./cmd/api migrate && \
		$(GO) -C api run ./cmd/api ensure-role

# Run the API on the host. Requires .env and a migrated database.
serve:
	@test -f .env || (echo "Copy .env.example to .env first" && exit 1)
	set -a; . ./.env; set +a; \
		$(GO) -C api run ./cmd/api serve

test:
	$(GO) -C api test ./...
	cd app && flutter test

lint:
	$(GO) -C api vet ./...
	cd api && golangci-lint run ./...
	cd app && flutter analyze
	@if grep -RIn --include='*.dart' 'setState(' app/lib app/test; then \
		echo "setState is not allowed"; exit 1; \
	fi

gen:
	cd api && $(GO) run github.com/sqlc-dev/sqlc/cmd/sqlc@v1.30.0 generate
	cd app && dart run build_runner build --delete-conflicting-outputs

-include .env
export

DB_SERVICES := identity dispatch food comms

.PHONY: up down logs build test vet migrate migration

up:
	docker compose up -d --build

down:
	docker compose down

logs:
	docker compose logs -f

build:
	go build ./...

test:
	go test -race ./...

vet:
	go vet ./...

# Starts Postgres if needed, then migrates every service that has migrations.
migrate:
	docker compose up -d --wait postgres
	@set -e; for s in $(DB_SERVICES); do \
		if ! ls services/$$s/migrations/*.sql >/dev/null 2>&1; then echo "$$s: no migrations yet"; continue; fi; \
		var=$$(echo $$s | tr a-z A-Z)_DATABASE_URL; \
		echo "$$s: migrating"; \
		goose -dir services/$$s/migrations postgres "$$(printenv $$var)" up; \
	done

# make migration s=identity name=create_users
migration:
	@test -n "$(s)" && test -n "$(name)" || { echo "usage: make migration s=<service> name=<name>"; exit 1; }
	goose -dir services/$(s)/migrations -s create $(name) sql

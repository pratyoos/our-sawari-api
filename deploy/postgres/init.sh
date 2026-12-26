#!/bin/sh
# Runs once, when the Postgres volume is first created.
# Gives each service its own user and a schema only that user can access.
set -eu

create_service() {
	psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v name="$1" -v password="$2" <<-'SQL'
		CREATE ROLE :"name" LOGIN PASSWORD :'password';
		CREATE SCHEMA :"name" AUTHORIZATION :"name";
		ALTER ROLE :"name" SET search_path = :"name", public;
	SQL
}

psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c 'CREATE EXTENSION IF NOT EXISTS postgis'

create_service identity "$IDENTITY_DB_PASSWORD"
create_service dispatch "$DISPATCH_DB_PASSWORD"
create_service food "$FOOD_DB_PASSWORD"
create_service comms "$COMMS_DB_PASSWORD"

#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_root"

if [ "$#" -gt 1 ]; then
  printf 'usage: scripts/check-postgres.sh [report-directory]\n' >&2
  exit 2
fi

temporary_reports=false
if [ "$#" -eq 1 ]; then
  report_dir=$1
  mkdir -p "$report_dir"
else
  report_dir=$(mktemp -d)
  temporary_reports=true
fi
report_dir=$(CDPATH= cd -- "$report_dir" && pwd)
case "$report_dir" in
  /|"$repo_root")
    printf 'postgres check failed: unsafe report directory\n' >&2
    exit 2
    ;;
esac
for report in runtime-failure-matrix.json service-workload.json postgres-recovery.json; do
  [ ! -e "$report_dir/$report" ] || {
    printf 'postgres check failed: report already exists: %s\n' "$report" >&2
    exit 2
  }
done

image="postgres:17.10-alpine3.24@sha256:742f40ea20b9ff2ff31db5458d127452988a2164df9e17441e191f3b72252193"
container=
password="sema-integration-only"
rehearsal_schema="sema_backup_rehearsal"
rehearsal_directory=""
container_dump="/tmp/sema-backup-rehearsal.dump"
recovery_schema="sema_standard_recovery"
recovery_directory=""
container_recovery_dump="/tmp/sema-standard-recovery.dump"

cleanup() {
  if [ -n "$container" ]; then
    docker rm -fv "$container" >/dev/null 2>&1 || true
  fi
  if [ -n "$rehearsal_directory" ]; then
    rm -f -- "$rehearsal_directory/v0.journal" "$rehearsal_directory/manifest.json"
    rmdir -- "$rehearsal_directory" >/dev/null 2>&1 || true
  fi
  if [ -n "$recovery_directory" ]; then
    rm -f -- "$recovery_directory/manifest.json"
    rmdir -- "$recovery_directory" >/dev/null 2>&1 || true
  fi
  if [ "$temporary_reports" = true ]; then
    rm -rf "$report_dir"
  fi
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

command -v docker >/dev/null 2>&1 || {
  printf 'postgres check failed: docker is required\n' >&2
  exit 1
}
docker info >/dev/null 2>&1 || {
  printf 'postgres check failed: docker daemon is unavailable\n' >&2
  exit 1
}

container=$(docker run --rm -d \
  --tmpfs /var/lib/postgresql/data \
  -e POSTGRES_DB=sema_test \
  -e POSTGRES_PASSWORD="$password" \
  -p 127.0.0.1::5432 \
  "$image")

attempt=0
until docker exec "$container" pg_isready -U postgres -d sema_test >/dev/null 2>&1; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 60 ]; then
    printf 'postgres check failed: database did not become ready\n' >&2
    exit 1
  fi
  sleep 1
done

address=$(docker port "$container" 5432/tcp | sed -n '1p')
[ -n "$address" ] || {
  printf 'postgres check failed: published address is missing\n' >&2
  exit 1
}

SEMA_POSTGRES_TEST_DSN="postgres://postgres:${password}@${address}/sema_test?sslmode=disable" \
  go test -race ./internal/repository/postgres ./internal/service ./internal/targetapi ./internal/serviceapp ./internal/runtimevalidation ./internal/serviceworkload ./internal/postgresrecovery ./cmd/sema-service ./cmd/sema-target-server ./cmd/sema-service-workload ./cmd/sema-postgres-recovery

SEMA_POSTGRES_TEST_DSN="postgres://postgres:${password}@${address}/sema_test?sslmode=disable" \
  go run ./cmd/sema-runtime-matrix -timeout 45s >"$report_dir/runtime-failure-matrix.json"

SEMA_POSTGRES_TEST_DSN="postgres://postgres:${password}@${address}/sema_test?sslmode=disable" \
  go run ./cmd/sema-service-workload -runs 3 -cycles 3 -tickets-per-cycle 100 \
  -concurrency 32 -timeout 2m -format json >"$report_dir/service-workload.json"

rehearsal_directory=$(mktemp -d "${TMPDIR:-/tmp}/sema-postgres-rehearsal.XXXXXX")
rehearsal_journal="$rehearsal_directory/v0.journal"
rehearsal_manifest="$rehearsal_directory/manifest.json"
rehearsal_dsn="postgres://postgres:${password}@${address}/sema_test?sslmode=disable"

docker exec "$container" psql -v ON_ERROR_STOP=1 -U postgres -d sema_test \
  -c "CREATE SCHEMA $rehearsal_schema" >/dev/null
SEMA_POSTGRES_TEST_DSN="$rehearsal_dsn" go run ./cmd/sema-postgres-rehearsal \
  -phase seed -schema "$rehearsal_schema" \
  -journal "$rehearsal_journal" -manifest "$rehearsal_manifest"

docker exec "$container" pg_dump -U postgres -d sema_test \
  --format=custom --no-owner --no-privileges \
  --schema="$rehearsal_schema" --file="$container_dump"
docker exec "$container" psql -v ON_ERROR_STOP=1 -U postgres -d sema_test \
  -c "SET client_min_messages TO warning; DROP SCHEMA $rehearsal_schema CASCADE" >/dev/null
docker exec "$container" pg_restore -U postgres -d sema_test \
  --exit-on-error --no-owner --no-privileges "$container_dump"

SEMA_POSTGRES_TEST_DSN="$rehearsal_dsn" go run ./cmd/sema-postgres-rehearsal \
  -phase verify -schema "$rehearsal_schema" \
  -journal "$rehearsal_journal" -manifest "$rehearsal_manifest"

docker exec "$container" psql -v ON_ERROR_STOP=1 -U postgres -d sema_test \
  -c "SET client_min_messages TO warning; DROP SCHEMA $rehearsal_schema CASCADE" >/dev/null
go run ./cmd/sema-postgres-rehearsal \
  -phase rollback -journal "$rehearsal_journal" -manifest "$rehearsal_manifest"

recovery_directory=$(mktemp -d "${TMPDIR:-/tmp}/sema-postgres-recovery.XXXXXX")
recovery_manifest="$recovery_directory/manifest.json"

docker exec "$container" psql -v ON_ERROR_STOP=1 -U postgres -d sema_test \
  -c "CREATE SCHEMA $recovery_schema" >/dev/null
SEMA_POSTGRES_TEST_DSN="$rehearsal_dsn" go run ./cmd/sema-postgres-recovery \
  -phase seed -schema "$recovery_schema" -manifest "$recovery_manifest" >/dev/null

docker exec "$container" pg_dump -U postgres -d sema_test \
  --format=custom --no-owner --no-privileges \
  --schema="$recovery_schema" --file="$container_recovery_dump"
SEMA_POSTGRES_TEST_DSN="$rehearsal_dsn" go run ./cmd/sema-postgres-recovery \
  -phase advance -schema "$recovery_schema" -manifest "$recovery_manifest" >/dev/null

docker exec "$container" psql -v ON_ERROR_STOP=1 -U postgres -d sema_test \
  -c "SET client_min_messages TO warning; DROP SCHEMA $recovery_schema CASCADE" >/dev/null
docker exec "$container" pg_restore -U postgres -d sema_test \
  --exit-on-error --no-owner --no-privileges "$container_recovery_dump"

SEMA_POSTGRES_TEST_DSN="$rehearsal_dsn" go run ./cmd/sema-postgres-recovery \
  -phase verify -schema "$recovery_schema" -manifest "$recovery_manifest" \
  >"$report_dir/postgres-recovery.json"

docker exec "$container" psql -v ON_ERROR_STOP=1 -U postgres -d sema_test \
  -c "SET client_min_messages TO warning; DROP SCHEMA $recovery_schema CASCADE" >/dev/null

printf 'sema postgres repository, workload, import, logical recovery, and service recovery acceptance passed\n'

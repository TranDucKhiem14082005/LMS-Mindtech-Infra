#!/bin/sh
# Sao lưu PostgreSQL và MinIO. Dùng: scripts/backup.sh [thư-mục-đích]
set -eu
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-.env.production}"
COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.prod.yml}"
KEEP_DAYS="${KEEP_DAYS:-14}"
dc() { docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" "$@"; }

ROOT="${1:-backups}"
STAMP="$(date +%Y-%m-%d-%H%M%S)"
TMP="$ROOT/.partial-$STAMP"
umask 077
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

dc exec -T postgres sh -c 'pg_dump -Fc -U "$POSTGRES_USER" "$POSTGRES_DB"' > "$TMP/postgres.dump"
dc exec -T minio sh -c 'tar -C /data -czf - .' > "$TMP/minio.tar.gz"
test -s "$TMP/postgres.dump"
gzip -t "$TMP/minio.tar.gz"
(cd "$TMP" && sha256sum postgres.dump minio.tar.gz > SHA256SUMS)

mv "$TMP" "$ROOT/$STAMP"
trap - EXIT
find "$ROOT" -mindepth 1 -maxdepth 1 -type d -name '20??-??-??-??????' -mtime "+$KEEP_DAYS" -exec rm -rf {} +
echo "$ROOT/$STAMP"

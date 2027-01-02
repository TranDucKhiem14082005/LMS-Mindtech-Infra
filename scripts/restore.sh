#!/bin/sh
# Phục hồi: GHI ĐÈ toàn bộ dữ liệu hiện tại. Dùng: scripts/restore.sh <thư-mục-sao-lưu> --yes
set -eu
SRC="$(cd "${1:?Thiếu thư mục sao lưu}" && pwd)"
[ "${2:-}" = "--yes" ] || { echo "Lệnh này ghi đè dữ liệu hiện tại. Thêm --yes để xác nhận." >&2; exit 1; }
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-.env.production}"
COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.prod.yml}"
dc() { docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" "$@"; }

(cd "$SRC" && sha256sum -c SHA256SUMS)
dc stop api 2>/dev/null || true
dc stop worker 2>/dev/null || true
dc up -d --wait postgres minio
dc exec -T postgres sh -c 'pg_restore --clean --if-exists --no-owner --exit-on-error --single-transaction -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < "$SRC/postgres.dump"
dc stop minio
dc run --rm -T --no-deps --entrypoint sh minio -c 'find /data -mindepth 1 -delete && tar -C /data -xzf -' < "$SRC/minio.tar.gz"
dc up -d --wait minio
echo "Đã phục hồi. Khởi động lại ứng dụng: docker compose --env-file $ENV_FILE -f $COMPOSE_FILE up -d"

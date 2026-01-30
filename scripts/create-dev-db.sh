#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <mac|linux|windows>"
  exit 1
}

[[ $# -lt 1 ]] && usage

OS="$1"

COMMON_ARGS=(
  --name postgres-dev
  -e POSTGRES_USER=nutrition_api
  -e POSTGRES_PASSWORD=password
  -e POSTGRES_DB=nutrition_api_development
  -p 5432:5432
  -d postgres:16
)

case "$OS" in
  mac)
    docker run --platform linux/arm64 "${COMMON_ARGS[@]}"
    ;;
  linux)
    docker run --platform linux/amd64 "${COMMON_ARGS[@]}"
    ;;
  windows)
    docker run --platform linux/amd64 "${COMMON_ARGS[@]}"
    ;;
  *)
    echo "Unknown OS: $OS"
    usage
    ;;
esac

echo "Postgres dev container started."

echo "Waiting for Postgres to be ready..."
until docker exec postgres-dev pg_isready -U nutrition_api > /dev/null 2>&1; do
  sleep 1
done
echo "Postgres is ready."

echo "=== Preparing database ==="
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR/nutrition-api"
bin/rails db:prepare
echo "Database ready."
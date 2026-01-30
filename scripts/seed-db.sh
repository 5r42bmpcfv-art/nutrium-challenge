#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== Seeding database ==="
cd "$ROOT_DIR/nutrition-api"
bin/rails db:seed
echo "Database seeded."
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== Bootstrapping Nutrition API (Rails) ==="
cd "$ROOT_DIR/nutrition-api"
bundle install
echo "=== Starting Rails server ==="
bin/rails server
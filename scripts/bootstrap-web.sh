#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== Bootstrapping Nutrium Web (Next.js) ==="
cd "$ROOT_DIR/nutrium-web"
npm install
echo "=== Starting Next.js dev server ==="
npm run dev
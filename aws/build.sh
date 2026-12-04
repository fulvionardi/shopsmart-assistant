#!/bin/bash
# Builds the Lambda package and the React site into aws/.build
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p aws/.build/api

uv export --project backend --frozen --no-dev --no-emit-project --no-hashes -q > aws/.build/constraints.txt
uv pip install --upgrade --target aws/.build/api \
  --python-platform x86_64-manylinux_2_28 --python-version 3.12 --only-binary :all: \
  -r aws/requirements.txt -c aws/.build/constraints.txt

# Copy files by name so .env.local never ends up in the package
cp backend/main.py backend/agent.py backend/db.py aws/run.sh aws/.build/api/
chmod +x aws/.build/api/run.sh

bun run build --outDir aws/.build/site --emptyOutDir

#!/usr/bin/env bash
# Build the site as it goes live, and check it. CI and Vercel run this one script,
# so a page without its corpus or engine fails to build instead of going live.
set -euo pipefail
cd "$(dirname "$0")/.."

# public/corpus/ is gitignored: generate it from the commit in corpus.lock.json.
bun scripts/setup.mjs --corpus-only
bun run build

# The site is mounted at /local (basePath), so the export moves one level down.
rm -rf serve
mkdir -p serve/local
cp -a out/. serve/local/

need() { # <file> <text>
  if ! grep -qF -- "$2" "serve/local/$1"; then
    echo "build-site: serve/local/$1 is missing or lacks: $2" >&2
    exit 1
  fi
}
need index.html "Axiom local"
need corpus/manifest.json '"format":"axiom-local.corpus.v1"'
need corpus/manifest.json '"headline":"snap_monthly_allotment"'
need corpus/modules/us/regulations/7-cfr/273/10.yaml "snap_monthly_allotment"
if ! test -s serve/local/engine/axiom_rules_engine_wasm_bg.wasm; then
  echo "build-site: the engine (axiom_rules_engine_wasm_bg.wasm) is missing" >&2
  exit 1
fi
echo "build-site: the page, the engine and the corpus are in serve/local"

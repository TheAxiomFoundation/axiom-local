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

if ! grep -qF "Axiom local" serve/local/index.html; then
  echo "build-site: serve/local/index.html isn't the page of Axiom local" >&2
  exit 1
fi
bun scripts/check-site.mjs
echo "build-site: the page, the engine and the corpus are in serve/local"

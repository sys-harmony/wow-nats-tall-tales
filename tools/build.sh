#!/bin/sh
# Checks, tests and packages Nat's Tall Tales.
#   sh tools/build.sh
# Writes NatsTallTales-<version>.zip next to the add-on folder, from the last commit.
# Development files (tools/, tests/, DEVELOPING.md...) are left out by .gitattributes.
set -e
cd "$(dirname "$0")/.."

# The TOC holds @project-version@, which the BigWigs packager fills in from the git tag.
# For a local zip, the version is the latest tag.
VERSION=$(git describe --tags --abbrev=0 2>/dev/null || true)
[ -n "$VERSION" ] || { echo "No git tag yet: tag the version first (git tag 0.5.0)"; exit 1; }

if [ -n "$(git status --porcelain)" ]; then
    echo "Uncommitted changes: commit them first, the zip is built from the last commit."
    exit 1
fi

python3 tools/check.py
[ -d tests/node_modules ] || (cd tests && npm install --silent)
node tests/run.js

OUT="../NatsTallTales-$VERSION.zip"
rm -f "$OUT"
git archive --format=zip --prefix=NatsTallTales/ -o "$OUT" HEAD
echo "Built $(cd .. && pwd)/NatsTallTales-$VERSION.zip"

#!/bin/sh
# Checks, tests and packages Nat's Tall Tales.
#   sh tools/build.sh
# Writes NatsTallTales-<version>.zip next to the repository folder, from the last commit.
# Only the NatsTallTales/ folder goes into the zip.
set -e
cd "$(dirname "$0")/.."

# The TOC holds @project-version@, which the BigWigs packager fills in from the git tag.
# For a local zip, the version is the latest tag.
VERSION=$(git describe --tags --abbrev=0 2>/dev/null || true)
[ -n "$VERSION" ] || { echo "No git tag yet: tag the version first (git tag 0.5.0-beta)"; exit 1; }

if [ -n "$(git status --porcelain)" ]; then
    echo "Uncommitted changes: commit them first, the zip is built from the last commit."
    exit 1
fi

python3 tools/check.py
[ -d tests/node_modules ] || (cd tests && npm install --silent)
node tests/run.js

OUT="../NatsTallTales-$VERSION.zip"
rm -f "$OUT"
git archive --format=zip --prefix=NatsTallTales/ -o "$OUT" HEAD:NatsTallTales
echo "Built $(cd .. && pwd)/NatsTallTales-$VERSION.zip"

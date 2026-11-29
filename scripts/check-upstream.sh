#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM="https://gitlab.com/famedly/conduit.git"

CURRENT="$(cat "$ROOT/UPSTREAM_VERSION")"

LATEST="$(
    git ls-remote --exit-code --tags --refs "$UPSTREAM" |
    awk '$2 ~ /^refs\/tags\/v[0-9]+\.[0-9]+\.[0-9]+$/ {
        sub(/^refs\/tags\//, "", $2)
        print $2
    }' |
    sort -V |
    tail -1
)"

if [[ -z "$LATEST" ]]; then
    echo "ERROR: No stable upstream tags found"
    exit 1
fi

echo "Current supported version: $CURRENT"
echo "Latest upstream version:   $LATEST"
echo "Changelog: https://conduit.rs/changelog/"

if [[ "$CURRENT" == "$LATEST" ]]; then
    echo "STATUS: UP_TO_DATE"
    exit 0
fi

NEWEST="$(printf '%s\n' "$CURRENT" "$LATEST" | sort -V | tail -1)"

if [[ "$NEWEST" == "$LATEST" ]]; then
    echo "STATUS: UPDATE_AVAILABLE"
    echo "Review upstream changes before rebuilding."
    exit 3
fi

echo "ERROR: Supported version is newer than detected upstream"
exit 1

#!/usr/bin/env bash
# Shallow-clone the pinned tag and verify the commit.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_cmd git

DEST="$(upstream_dir)"
mkdir -p "$(dirname "$DEST")"
if [[ -d "$DEST/.git" ]]; then
  echo "Existing clone at $DEST — fetching tag $MAGNITUDE_TAG"
  git -C "$DEST" fetch --depth 1 origin "refs/tags/${MAGNITUDE_TAG}:refs/tags/${MAGNITUDE_TAG}"
  git -C "$DEST" checkout -f "tags/${MAGNITUDE_TAG}"
else
  echo "Cloning $MAGNITUDE_UPSTREAM_REPO tag $MAGNITUDE_TAG -> $DEST"
  git clone --depth 1 --branch "$MAGNITUDE_TAG" "$MAGNITUDE_UPSTREAM_REPO" "$DEST"
fi
got="$(git -C "$DEST" rev-parse HEAD)"
echo "HEAD $got"
echo "expect $MAGNITUDE_COMMIT"
[[ "$got" == "$MAGNITUDE_COMMIT" ]] || die "clone HEAD $got != pin $MAGNITUDE_COMMIT"
echo "PASS shallow clone $MAGNITUDE_TAG @ $MAGNITUDE_COMMIT"
test -f "$DEST/LICENSE" || die "LICENSE missing"
rg -n 'Copyright 2026 Magnitude AI Inc\.' "$DEST/LICENSE" | head -n 3 || head -n 5 "$DEST/LICENSE"

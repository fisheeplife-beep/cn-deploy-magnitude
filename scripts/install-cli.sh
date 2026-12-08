#!/usr/bin/env bash
# Download the pinned CLI-only GitHub Release archive, verify SHA-256, and extract it.
# Prefer this over npm @magnitudedev/cli, floating latest, or unpinned curl|sh / irm|iex.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_cmd curl
need_cmd sha256sum
need_cmd tar

detect_asset
DEST="$(cli_dir)"
DL="$(download_dir)"
mkdir -p "$DEST" "$DL"

BASE="$(release_download_base)"
URL="${BASE}/${MAGNITUDE_ASSET}"

if [[ -n "${MAGNITUDE_ARCHIVE:-}" ]]; then
  ARCHIVE="$MAGNITUDE_ARCHIVE"
  [[ -f "$ARCHIVE" ]] || die "MAGNITUDE_ARCHIVE not found: $ARCHIVE"
  echo "Using provided archive $ARCHIVE"
else
  ARCHIVE="$DL/$MAGNITUDE_ASSET"
  if [[ -f "$ARCHIVE" ]]; then
    echo "Found existing $ARCHIVE — will verify before reuse"
  else
    echo "Downloading $URL"
    curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 --max-time 900 \
      -o "$ARCHIVE.partial" "$URL"
    mv "$ARCHIVE.partial" "$ARCHIVE"
  fi
fi

got="$(file_sha256 "$ARCHIVE")"
echo "got     $got"
echo "expect  $MAGNITUDE_ASSET_SHA256"
if [[ "$got" != "$MAGNITUDE_ASSET_SHA256" ]]; then
  rm -f "$ARCHIVE"
  die "SHA-256 mismatch for $ARCHIVE — deleted the bad file. Re-run or pass a verified MAGNITUDE_ARCHIVE."
fi
echo "PASS archive checksum ($MAGNITUDE_TARGET)"

case "$MAGNITUDE_ASSET" in
  *.tar.gz)
    rm -rf "$DEST/$MAGNITUDE_EXTRACT_DIR"
    mkdir -p "$DEST/$MAGNITUDE_EXTRACT_DIR"
    tar -xzf "$ARCHIVE" -C "$DEST/$MAGNITUDE_EXTRACT_DIR"
    ;;
  *.exe)
    mkdir -p "$DEST/$MAGNITUDE_EXTRACT_DIR"
    cp -f "$ARCHIVE" "$DEST/$MAGNITUDE_EXTRACT_DIR/"
    echo "Desktop installer copied (not executed on this host)."
    ;;
  *)
    die "unknown archive type: $MAGNITUDE_ASSET"
    ;;
esac

TREE="$DEST/$MAGNITUDE_EXTRACT_DIR"
[[ -d "$TREE" ]] || die "extract dir missing: $TREE"
echo "Extracted/copied under $TREE"
ls -la "$TREE" | head -n 20

BIN="$TREE/magnitude"
if [[ -x "$BIN" ]]; then
  echo "---- magnitude --version ----"
  "$BIN" --version
  echo "---- magnitude --help (head) ----"
  "$BIN" --help | head -n 25
else
  echo "No runnable magnitude binary in this asset on this host (e.g. Windows .exe on Linux)."
fi

echo
echo "Do NOT: npm i -g @magnitudedev/cli  (npm latest is still 0.0.15; GitHub formal is $MAGNITUDE_VERSION)"
echo "Do NOT: curl|sh / irm|iex without --version $MAGNITUDE_VERSION / -Version $MAGNITUDE_VERSION"
echo "Do NOT: follow floating latest / main; magnitude serve auto-updates unless pinned"
echo "Pin after install: magnitude update pin   OR   magnitude update install $MAGNITUDE_VERSION"
echo "See README.zh-CN.md for Windows + RTX 5060 Ti primary path and Docker digest pin."

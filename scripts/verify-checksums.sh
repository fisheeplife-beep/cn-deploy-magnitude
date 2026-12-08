#!/usr/bin/env bash
# Verify local downloads of pinned assets if present.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_cmd sha256sum
DL="$(download_dir)"
declare -A WANT=(
  ["magnitude-release.json"]="$MAGNITUDE_SHA256_RELEASE_JSON"
  ["magnitude-cli-only-linux-x64-gnu.tar.gz"]="$MAGNITUDE_SHA256_CLI_ONLY_LINUX_X64"
  ["magnitude-cli-only-windows-x64-msvc.tar.gz"]="$MAGNITUDE_SHA256_CLI_ONLY_WINDOWS_X64"
  ["magnitude-desktop-windows-x64-${MAGNITUDE_VERSION}.exe"]="$MAGNITUDE_SHA256_DESKTOP_WINDOWS_X64"
)
found=0
for name in "${!WANT[@]}"; do
  f="$DL/$name"
  if [[ -f "$f" ]]; then
    found=$((found+1))
    got="$(file_sha256 "$f")"
    echo "$name"
    echo "  got    $got"
    echo "  expect ${WANT[$name]}"
    [[ "$got" == "${WANT[$name]}" ]] || die "mismatch: $name"
    echo "  PASS"
  else
    echo "MISSING $f (ok if you only needed one platform)"
  fi
done
[[ "$found" -gt 0 ]] || die "no archives in $DL"
echo "verified $found archive(s)"

#!/usr/bin/env bash
# Check tools, platform, disk, Docker/GPU before following the guide.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

ok=0; warn=0; fail=0
note() { printf '%s\n' "$*"; }
pass() { printf 'PASS %s\n' "$*"; ok=$((ok+1)); }
warnf() { printf 'WARN %s\n' "$*"; warn=$((warn+1)); }
failf() { printf 'FAIL %s\n' "$*"; fail=$((fail+1)); }

note "cn-deploy-magnitude preflight"
note "root=$ROOT"
note "pin=$MAGNITUDE_TAG ($MAGNITUDE_COMMIT) version=$MAGNITUDE_VERSION"
note "published_utc=$MAGNITUDE_RELEASE_PUBLISHED_UTC (= 2026-12-08 08:19:53 Asia/Shanghai)"
note "image_digest=$MAGNITUDE_IMAGE_DIGEST"
note "host=$(uname -s) $(uname -m)"
note "date=$(date '+%Y-%m-%d %H:%M:%S %Z')"

for c in bash curl git tar sha256sum python3 uname; do
  if command -v "$c" >/dev/null 2>&1; then
    pass "command $c ($(command -v "$c"))"
  else
    failf "missing command: $c"
  fi
done

if have_docker; then
  if docker info >/dev/null 2>&1; then
    pass "docker present"
  else
    warnf "docker binary exists but the engine is not reachable"
  fi
else
  warnf "docker not found — Hub digests can still be probed over HTTP; docker pull / compose up not runnable here"
fi

if command -v nvidia-smi >/dev/null 2>&1; then
  pass "nvidia-smi present"
  nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader 2>/dev/null | while read -r line; do note "gpu $line"; done || true
else
  warnf "nvidia-smi missing — GPU smoke / CUDA path cannot be verified on this host"
fi

uname_s="$(uname -s)"; uname_m="$(uname -m)"
case "${uname_s}:${uname_m}" in
  Linux:x86_64|Linux:amd64)
    pass "platform has pinned CLI-only archive (linux-x64-gnu)"
    ;;
  *)
    warnf "unrecognized/other platform ${uname_s} ${uname_m} — Windows primary path is printed by print-windows-path.sh"
    ;;
esac

df -h "$ROOT" | tail -n +1 | while read -r line; do note "disk $line"; done
avail_k="$(df -Pk "$ROOT" | awk 'NR==2{print $4}')"
if [[ -n "$avail_k" && "$avail_k" -gt 2097152 ]]; then
  pass "free space on $ROOT looks enough for CLI-only / desktop installer archives"
else
  warnf "free space on $ROOT may be tight for desktop installer (~243MiB) + models"
fi

note "default bind intent: $MAGNITUDE_BIND:$MAGNITUDE_PORT (native default is loopback; Docker publishes 10100 and requires network key)"
note "DO NOT: npm i -g @magnitudedev/cli (npm latest still 0.0.15); curl|sh / irm|iex without --version/-Version; follow floating latest"
note "summary: pass=$ok warn=$warn fail=$fail"
if [[ "$fail" -gt 0 ]]; then exit 1; fi
exit 0

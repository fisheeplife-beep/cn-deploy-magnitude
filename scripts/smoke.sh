#!/usr/bin/env bash
# Non-GPU smoke on the extracted CLI-only tree. Honest about Docker/GPU gaps.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

BIN="$(magnitude_bin)" || die "no magnitude binary; run ./scripts/install-cli.sh first"
TREE="$(dirname "$BIN")"
echo "tree=$TREE"
echo "bin=$BIN"
echo "date=$(date '+%Y-%m-%d %H:%M:%S %Z')"

ok=0; warn=0; fail=0
pass() { printf 'PASS %s\n' "$*"; ok=$((ok+1)); }
warnf() { printf 'WARN %s\n' "$*"; warn=$((warn+1)); }
failf() { printf 'FAIL %s\n' "$*"; fail=$((fail+1)); }

[[ -f "$TREE/LICENSE" ]] && pass "LICENSE present" || failf "LICENSE missing"
if rg -q 'Copyright 2026 Magnitude AI Inc\.' "$TREE/LICENSE"; then
  pass "LICENSE Copyright 2026 Magnitude AI Inc. (Apache-2.0 appendix)"
else
  failf "LICENSE copyright line missing"
fi

ver="$("$BIN" --version 2>/dev/null | tr -d '\r' | head -n1)"
echo "version_output=$ver"
[[ "$ver" == "$MAGNITUDE_VERSION" ]] && pass "magnitude --version == $MAGNITUDE_VERSION" || failf "version mismatch: $ver"

if "$BIN" --help >/tmp/mag-help.txt 2>&1; then
  pass "magnitude --help"
  head -n 12 /tmp/mag-help.txt
else
  failf "magnitude --help failed"
fi

if "$BIN" update --help >/tmp/mag-update-help.txt 2>&1; then
  if rg -q 'pin|unpin|install' /tmp/mag-update-help.txt; then
    pass "magnitude update supports pin/unpin/install"
  else
    warnf "update help missing pin keywords"
  fi
else
  warnf "magnitude update --help failed"
fi

if ! is_loopback_bind "$MAGNITUDE_BIND"; then
  failf "MAGNITUDE_BIND=$MAGNITUDE_BIND is not loopback — companion refuses non-loopback defaults"
else
  pass "companion bind intent is loopback ($MAGNITUDE_BIND:$MAGNITUDE_PORT)"
fi

# Clear any stale serve from a previous run on this box
pkill -f "$BIN serve" 2>/dev/null || true
pkill -f "$(basename "$TREE")/magnitude-service" 2>/dev/null || true
sleep 1

# Short serve smoke in an isolated HOME
SMOKE_HOME="$(abs_under_root local/home-smoke)"
mkdir -p "$SMOKE_HOME"
export HOME="$SMOKE_HOME"
rm -f "$ROOT/local/serve-ready.log"
"$BIN" serve >"$ROOT/local/serve-ready.log" 2>&1 &
SPID=$!
ready=0
for _ in $(seq 1 40); do
  if rg -q 'Magnitude is ready' "$ROOT/local/serve-ready.log" 2>/dev/null; then ready=1; break; fi
  sleep 0.5
done
if [[ "$ready" -eq 1 ]]; then
  pass "magnitude serve became ready"
  if rg -q 'bind: 127.0.0.1' "$ROOT/local/serve-ready.log"; then
    pass "serve default bind is 127.0.0.1"
  else
    failf "could not confirm loopback bind in serve log"
  fi
  code=$(curl -s -o /tmp/mag-root.html -w '%{http_code}' -m 5 "http://127.0.0.1:${MAGNITUDE_PORT}/" || echo ERR)
  [[ "$code" == "200" ]] && pass "GET / on 127.0.0.1:${MAGNITUDE_PORT} -> 200" || failf "GET / -> $code"
  mcode=$(curl -s -o /tmp/mag-models.json -w '%{http_code}' -m 5 "http://127.0.0.1:${MAGNITUDE_PORT}/inference/v1/models" || echo ERR)
  [[ "$mcode" == "200" ]] && pass "GET /inference/v1/models -> 200 (empty list without models is OK)" || failf "models -> $mcode"
else
  failf "magnitude serve did not become ready"
  head -n 40 "$ROOT/local/serve-ready.log" || true
fi
kill "$SPID" 2>/dev/null || true
sleep 1
pkill -f "$BIN" 2>/dev/null || true
# wait for port clear
for _ in $(seq 1 10); do
  if ! curl -s -m 1 -o /dev/null "http://127.0.0.1:${MAGNITUDE_PORT}/" 2>/dev/null; then break; fi
  sleep 0.5
done

if have_docker; then
  warnf "docker present but this smoke does not pull/run the image — use print-docker-path.sh / compose on a GPU host"
else
  warnf "docker absent — Docker Desktop / NVIDIA path Not verified on author box"
fi
if ! command -v nvidia-smi >/dev/null 2>&1; then
  warnf "no nvidia-smi — GPU load / real chat Not verified"
fi

echo "summary: pass=$ok warn=$warn fail=$fail"
echo "NOT RUN: Windows installer execution, Docker pull/compose, model download, GPU inference, agent wiring"
if [[ "$fail" -gt 0 ]]; then exit 1; fi
exit 0

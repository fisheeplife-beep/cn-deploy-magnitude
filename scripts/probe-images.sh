#!/usr/bin/env bash
# Probe Docker Hub tags + registry manifest-list digest for the pin.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_cmd curl
need_cmd python3

note() { printf '%s\n' "$*"; }
note "cn-deploy-magnitude image probe"
note "date=$(date '+%Y-%m-%d %H:%M:%S %Z')"
note "pin_image=${MAGNITUDE_IMAGE}:${MAGNITUDE_VERSION}"
note "expect_index=$MAGNITUDE_IMAGE_DIGEST"
note "expect_amd64=$MAGNITUDE_IMAGE_DIGEST_AMD64"
note "expect_arm64=$MAGNITUDE_IMAGE_DIGEST_ARM64"

HUB="https://hub.docker.com/v2/repositories/magnitudedev/magnitude/tags/${MAGNITUDE_VERSION}"
code=$(curl -s -o /tmp/mag-hub-tag.json -w '%{http_code}' --max-time 30 "$HUB" || echo ERR)
note "hub_tag $code $HUB"
python3 - <<PY
import json
d=json.load(open("/tmp/mag-hub-tag.json", encoding="utf-8"))
print("hub_name", d.get("name"), "last_updated", d.get("last_updated"), "digest", d.get("digest"))
imgs=d.get("images") or []
for i in imgs:
    print(f"  arch={i.get('architecture')} digest={i.get('digest')} size={i.get('size')}")
assert d.get("name") == "${MAGNITUDE_VERSION}"
assert d.get("digest") == "${MAGNITUDE_IMAGE_DIGEST}", (d.get("digest"), "${MAGNITUDE_IMAGE_DIGEST}")
by={i.get("architecture"): i.get("digest") for i in imgs}
assert by.get("amd64") == "${MAGNITUDE_IMAGE_DIGEST_AMD64}"
assert by.get("arm64") == "${MAGNITUDE_IMAGE_DIGEST_ARM64}"
print("PASS Hub tag ${MAGNITUDE_VERSION} digests match pin")
# latest may currently equal 0.3.20 — still do not follow floating latest in deploy docs
PY

LATEST_CODE=$(curl -s -o /tmp/mag-hub-latest.json -w '%{http_code}' --max-time 30 \
  "https://hub.docker.com/v2/repositories/magnitudedev/magnitude/tags/latest" || echo ERR)
note "hub_latest $LATEST_CODE"
python3 - <<'PY'
import json
d=json.load(open("/tmp/mag-hub-latest.json", encoding="utf-8"))
print("latest_digest", d.get("digest"), "last_updated", d.get("last_updated"))
print("NOTE: even if latest == 0.3.20 today, pin the digest — latest will move")
PY

TOKEN=$(curl -fsSL --max-time 30 \
  "https://auth.docker.io/token?service=registry.docker.io&scope=repository:magnitudedev/magnitude:pull" \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["token"])')
curl -fsSL --max-time 30 \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/vnd.docker.distribution.manifest.list.v2+json" \
  -D /tmp/mag-reg.hdr \
  -o /tmp/mag-reg.json \
  "https://registry-1.docker.io/v2/magnitudedev/magnitude/manifests/${MAGNITUDE_VERSION}"
DIGEST=$(python3 - <<'PY'
import re
h=open("/tmp/mag-reg.hdr", encoding="utf-8", errors="replace").read()
m=re.search(r"(?im)^docker-content-digest:\s*(\S+)", h)
print(m.group(1).strip() if m else "")
PY
)
note "registry_docker_content_digest $DIGEST"
[[ "$DIGEST" == "$MAGNITUDE_IMAGE_DIGEST" ]] || die "registry digest $DIGEST != pin $MAGNITUDE_IMAGE_DIGEST"
python3 - <<PY
import json
d=json.load(open("/tmp/mag-reg.json", encoding="utf-8"))
print("mediaType", d.get("mediaType"))
for m in d.get("manifests") or []:
    p=m.get("platform") or {}
    print(f"  {p.get('os')}/{p.get('architecture')} {m.get('digest')}")
print("PASS registry manifest list matches pin")
print("Author box: docker pull NOT run (no Docker Engine). Prefer:")
print("  docker pull ${MAGNITUDE_IMAGE}@${MAGNITUDE_IMAGE_DIGEST}")
PY

if have_docker; then
  note "docker binary present — optional: docker pull ${MAGNITUDE_IMAGE}@${MAGNITUDE_IMAGE_DIGEST}"
else
  note "docker absent — image digests verified over Hub/registry HTTP only"
fi

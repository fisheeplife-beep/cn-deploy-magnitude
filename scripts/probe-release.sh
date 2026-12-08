#!/usr/bin/env bash
# Verify formal release metadata and key asset digests against the pin.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_cmd curl
need_cmd python3

ENC_TAG='%40magnitudedev%2Fcli%40'"$MAGNITUDE_VERSION"
API="https://api.github.com/repos/magnitudedev/magnitude/releases/tags/${ENC_TAG}"
TMP="$(mktemp)"
curl -fsSL -H "Accept: application/vnd.github+json" "$API" -o "$TMP"

python3 - "$TMP" "$MAGNITUDE_TAG" "$MAGNITUDE_VERSION" "$MAGNITUDE_COMMIT" \
  "$MAGNITUDE_SHA256_CLI_ONLY_LINUX_X64" "$MAGNITUDE_SHA256_CLI_ONLY_WINDOWS_X64" \
  "$MAGNITUDE_SHA256_DESKTOP_WINDOWS_X64" "$MAGNITUDE_SHA256_RELEASE_JSON" \
  "$MAGNITUDE_RELEASE_PUBLISHED_UTC" <<'PY'
import json, sys
path, tag, ver, commit, sha_linux, sha_win_cli, sha_win_desk, sha_json, pub = sys.argv[1:]
d = json.load(open(path, encoding="utf-8"))
print(f"tag={d.get('tag_name')} name={d.get('name')}")
print(f"draft={d.get('draft')} prerelease={d.get('prerelease')}")
print(f"published_at={d.get('published_at')}")
assert d.get("tag_name") == tag, d.get("tag_name")
assert d.get("draft") is False
assert d.get("prerelease") is False
assert d.get("published_at") == pub, (d.get("published_at"), pub)
print("PASS formal release (not draft / not pre-release)")
print(f"PASS published_at matches pin {pub} (= 2026-12-08 08:19:53 Asia/Shanghai)")

want = {
  f"magnitude-cli-only-linux-x64-gnu.tar.gz": sha_linux,
  f"magnitude-cli-only-windows-x64-msvc.tar.gz": sha_win_cli,
  f"magnitude-desktop-windows-x64-{ver}.exe": sha_win_desk,
  "magnitude-release.json": sha_json,
}
seen = {}
for a in d.get("assets") or []:
    name = a["name"]
    digest = (a.get("digest") or "").removeprefix("sha256:")
    size = a.get("size")
    if name in want:
        print(f"  {name}\t{size}\tsha256:{digest}")
        seen[name] = digest
missing = [k for k in want if k not in seen]
assert not missing, missing
for name, expect in want.items():
    got = seen[name]
    assert got == expect, (name, got, expect)
    print(f"PASS {name} digest matches pin")
print(f"pin commit (from tag object / companion): {commit}")
print("NOTE: do not follow releases/latest or npm @magnitudedev/cli@latest — download by tag", tag)
PY

REF="$(curl -fsSL -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/magnitudedev/magnitude/git/ref/tags/${ENC_TAG}")"
OBJ_SHA="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["object"]["sha"])' <<<"$REF")"
OBJ_TYPE="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["object"]["type"])' <<<"$REF")"
if [[ "$OBJ_TYPE" == "tag" ]]; then
  TAGOBJ="$(curl -fsSL -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/magnitudedev/magnitude/git/tags/${OBJ_SHA}")"
  COMMIT="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["object"]["sha"])' <<<"$TAGOBJ")"
else
  COMMIT="$OBJ_SHA"
fi
echo "tag resolves to commit $COMMIT"
[[ "$COMMIT" == "$MAGNITUDE_COMMIT" ]] || die "tag commit $COMMIT != pin $MAGNITUDE_COMMIT"
echo "PASS tag $MAGNITUDE_TAG -> $MAGNITUDE_COMMIT"
rm -f "$TMP"

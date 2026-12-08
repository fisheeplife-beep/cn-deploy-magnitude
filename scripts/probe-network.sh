#!/usr/bin/env bash
# Probe docs, GitHub, official Chinese README (expect 404), npm trap, third-party Chinese.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"
need_cmd curl

note() { printf '%s\n' "$*"; }
code_of() { curl -s -o /dev/null -w '%{http_code}' -L --max-time 20 "$1" || echo ERR; }

note "cn-deploy-magnitude network probe"
note "date=$(date '+%Y-%m-%d %H:%M:%S %Z')"

note "---- upstream / docs ----"
note "github_repo $(code_of "$MAGNITUDE_UPSTREAM_URL") $MAGNITUDE_UPSTREAM_URL"
ENC_TAG='%40magnitudedev%2Fcli%40'"$MAGNITUDE_VERSION"
note "release_page $(code_of "$MAGNITUDE_UPSTREAM_URL/releases/tag/@magnitudedev/cli@$MAGNITUDE_VERSION")"
note "docs_windows $(code_of "https://docs.magnitude.dev/installation/windows")"
note "docs_cli_only $(code_of "https://docs.magnitude.dev/installation/cli-only")"
note "docs_docker $(code_of "https://docs.magnitude.dev/installation/docker")"
note "docs_network $(code_of "https://docs.magnitude.dev/api/network-access")"
note "docs_llms $(code_of "https://docs.magnitude.dev/llms.txt")"
note "site $(code_of "https://magnitude.dev/")"

note "---- official Chinese README / docs paths (gap check) ----"
for p in README.zh-CN.md README.zh.md README_CN.md; do
  note "$p $(code_of "https://raw.githubusercontent.com/magnitudedev/magnitude/main/$p")"
done
for u in \
  "https://docs.magnitude.dev/zh" \
  "https://docs.magnitude.dev/zh-CN" \
  "https://docs.magnitude.dev/cn" \
  "https://docs.magnitude.dev/zh/get-started" \
  "https://magnitude.dev/zh"
do
  note "zh_path $(code_of "$u") $u"
done

note "---- npm trap (NOT the current GitHub formal line) ----"
note "npm_pkg $(code_of "https://registry.npmjs.org/@magnitudedev/cli")  # dist-tag latest still 0.0.15 (2026-09-17 Asia/Shanghai); no 0.3.20 on npm"
note "npm_latest_meta: use curl … | jq '.\"dist-tags\"' — do NOT npm i -g @magnitudedev/cli as the primary path"

note "---- third-party Chinese (link only; outdated install advice) ----"
note "macin_top $(code_of "https://macin.top/posts/9b2d869d/")  # pushes npm i -g; claims Windows only via WSL — contradicts official native Windows installer"

note "done"

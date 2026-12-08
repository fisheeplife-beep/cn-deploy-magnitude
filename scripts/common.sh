#!/usr/bin/env bash
# Shared helpers for cn-deploy-magnitude scripts. Source this file.
# shellcheck disable=SC2034

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi
if [[ -f "$ROOT/local/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/local/.env"
  set +a
fi

# Pinned formal release as of 2026-12-08 Asia/Shanghai.
# Do not retarget these at main, latest, npm @magnitudedev/cli@latest, or unpinned install.sh.
MAGNITUDE_VERSION="${MAGNITUDE_VERSION:-0.3.20}"
MAGNITUDE_TAG="${MAGNITUDE_TAG:-@magnitudedev/cli@0.3.20}"
MAGNITUDE_COMMIT="${MAGNITUDE_COMMIT:-85dcc5a8670583b4e03d831deba66f7184b13335}"
MAGNITUDE_RELEASE_PUBLISHED_UTC="${MAGNITUDE_RELEASE_PUBLISHED_UTC:-2026-12-08T00:19:53Z}"
MAGNITUDE_UPSTREAM_REPO="${MAGNITUDE_UPSTREAM_REPO:-https://github.com/magnitudedev/magnitude.git}"
MAGNITUDE_UPSTREAM_URL="${MAGNITUDE_UPSTREAM_URL:-https://github.com/magnitudedev/magnitude}"
MAGNITUDE_DEST="${MAGNITUDE_DEST:-data/upstream-magnitude}"
MAGNITUDE_DOWNLOAD_DIR="${MAGNITUDE_DOWNLOAD_DIR:-data/downloads}"
MAGNITUDE_CLI_DIR="${MAGNITUDE_CLI_DIR:-data/cli}"
MAGNITUDE_BIND="${MAGNITUDE_BIND:-127.0.0.1}"
MAGNITUDE_PORT="${MAGNITUDE_PORT:-10100}"
MAGNITUDE_IMAGE="${MAGNITUDE_IMAGE:-magnitudedev/magnitude}"
# Manifest-list / index digest for tag 0.3.20 (same as latest at probe time — still pin the digest).
MAGNITUDE_IMAGE_DIGEST="${MAGNITUDE_IMAGE_DIGEST:-sha256:7854f7d4312450f4d57689d663ee1f20e1eedbe2f887ce0a077526e613c72560}"
MAGNITUDE_IMAGE_DIGEST_AMD64="${MAGNITUDE_IMAGE_DIGEST_AMD64:-sha256:23baee6a0ada17e8dc1026bea5265c41164f3835775885f8cbbe504c558574e1}"
MAGNITUDE_IMAGE_DIGEST_ARM64="${MAGNITUDE_IMAGE_DIGEST_ARM64:-sha256:39ace16082b97650cd557bd19a31aecfde3f51c9093731d57157ddf83298c6ed}"

# GitHub Release asset SHA-256 (Release digest field + local sha256sum on 2026-12-08).
MAGNITUDE_SHA256_RELEASE_JSON="${MAGNITUDE_SHA256_RELEASE_JSON:-a47e55063eecbc264f9dceb3b6bf8b333a2de4bb514db2a1f76163ec63305b2d}"
MAGNITUDE_SHA256_CLI_ONLY_LINUX_X64="${MAGNITUDE_SHA256_CLI_ONLY_LINUX_X64:-b3313edc3384e7a6e7da19328d11fea65e205d0877fce23231a46462b5dc5dea}"
MAGNITUDE_SHA256_CLI_ONLY_WINDOWS_X64="${MAGNITUDE_SHA256_CLI_ONLY_WINDOWS_X64:-7b56cfeeb275e13af3a59727aa309c5200a3eab763d36716bb33a2d389567ace}"
MAGNITUDE_SHA256_DESKTOP_WINDOWS_X64="${MAGNITUDE_SHA256_DESKTOP_WINDOWS_X64:-ce820dc9ae492c526b2b28bc992ce71df41456ab37c466bdbdcb9ba7297370f8}"

abs_under_root() {
  local p="$1"
  if [[ "$p" = /* ]]; then
    printf '%s\n' "$p"
  else
    printf '%s\n' "$ROOT/$p"
  fi
}

upstream_dir() { abs_under_root "$MAGNITUDE_DEST"; }
download_dir() { abs_under_root "$MAGNITUDE_DOWNLOAD_DIR"; }
cli_dir() { abs_under_root "$MAGNITUDE_CLI_DIR"; }

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
need_cmd() { command -v "$1" >/dev/null 2>&1 || die "missing command: $1"; }

is_loopback_bind() {
  case "$1" in
    127.0.0.1|127.*|::1|localhost) return 0 ;;
    *) return 1 ;;
  esac
}

file_sha256() {
  sha256sum "$1" | awk '{print $1}'
}

release_download_base() {
  # GitHub encodes @ as %40 in release asset URLs.
  printf 'https://github.com/magnitudedev/magnitude/releases/download/%%40magnitudedev/cli%%40%s\n' "$MAGNITUDE_VERSION"
}

# Sets MAGNITUDE_TARGET / MAGNITUDE_ASSET / MAGNITUDE_ASSET_SHA256 / MAGNITUDE_EXTRACT_DIR
detect_asset() {
  if [[ -n "${MAGNITUDE_ASSET:-}" ]]; then
    case "$MAGNITUDE_ASSET" in
      *cli-only-linux-x64*)
        MAGNITUDE_TARGET="linux-x64"
        MAGNITUDE_ASSET_SHA256="$MAGNITUDE_SHA256_CLI_ONLY_LINUX_X64"
        MAGNITUDE_EXTRACT_DIR="linux-x64"
        ;;
      *cli-only-windows-x64*)
        MAGNITUDE_TARGET="windows-x64-cli-only"
        MAGNITUDE_ASSET_SHA256="$MAGNITUDE_SHA256_CLI_ONLY_WINDOWS_X64"
        MAGNITUDE_EXTRACT_DIR="windows-x64-cli-only"
        ;;
      *desktop-windows-x64*)
        MAGNITUDE_TARGET="windows-x64-desktop"
        MAGNITUDE_ASSET_SHA256="$MAGNITUDE_SHA256_DESKTOP_WINDOWS_X64"
        MAGNITUDE_EXTRACT_DIR="windows-x64-desktop"
        ;;
      *release.json*)
        MAGNITUDE_TARGET="release-json"
        MAGNITUDE_ASSET_SHA256="$MAGNITUDE_SHA256_RELEASE_JSON"
        MAGNITUDE_EXTRACT_DIR=""
        ;;
      *)
        die "unrecognized MAGNITUDE_ASSET=$MAGNITUDE_ASSET"
        ;;
    esac
    return 0
  fi

  local uname_s uname_m
  uname_s="$(uname -s)"
  uname_m="$(uname -m)"
  case "${uname_s}:${uname_m}" in
    Linux:x86_64|Linux:amd64)
      MAGNITUDE_TARGET="linux-x64"
      MAGNITUDE_ASSET="magnitude-cli-only-linux-x64-gnu.tar.gz"
      MAGNITUDE_ASSET_SHA256="$MAGNITUDE_SHA256_CLI_ONLY_LINUX_X64"
      MAGNITUDE_EXTRACT_DIR="linux-x64"
      ;;
    MINGW*|MSYS*|CYGWIN*|Windows_NT*)
      # Prefer CLI-only archive for scripting; desktop .exe is the user-facing primary path.
      MAGNITUDE_TARGET="windows-x64-cli-only"
      MAGNITUDE_ASSET="magnitude-cli-only-windows-x64-msvc.tar.gz"
      MAGNITUDE_ASSET_SHA256="$MAGNITUDE_SHA256_CLI_ONLY_WINDOWS_X64"
      MAGNITUDE_EXTRACT_DIR="windows-x64-cli-only"
      ;;
    Linux:aarch64|Linux:arm64)
      die "this companion pins linux-x64 / windows-x64 smoke assets. For arm64 use Docker digest $MAGNITUDE_IMAGE_DIGEST_ARM64 or the official arm64 Release assets from tag $MAGNITUDE_TAG."
      ;;
    Darwin:*)
      die "author scripts pin linux/windows smoke assets. On macOS use the official darwin desktop/CLI assets from tag $MAGNITUDE_TAG, or Docker (CPU-only in containers on Mac)."
      ;;
    *)
      die "unsupported or unpinned platform for companion scripts: ${uname_s} ${uname_m}"
      ;;
  esac
}

magnitude_bin() {
  local p
  p="$(cli_dir)/${MAGNITUDE_EXTRACT_DIR:-linux-x64}/magnitude"
  if [[ -x "$p" ]]; then
    printf '%s\n' "$p"
    return 0
  fi
  p="$(find "$(cli_dir)" -maxdepth 2 -type f -name magnitude 2>/dev/null | head -n1)"
  [[ -n "$p" && -x "$p" ]] || return 1
  printf '%s\n' "$p"
}

have_docker() { command -v docker >/dev/null 2>&1; }

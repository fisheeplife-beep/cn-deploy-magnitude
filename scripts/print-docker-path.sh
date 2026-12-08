#!/usr/bin/env bash
# Print (do not execute) Docker digest-pinned path for Windows Docker Desktop + NVIDIA.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

cat <<TXT
# Magnitude Docker path (print-only) — pin digest, not floating latest
# Image: $MAGNITUDE_IMAGE:$MAGNITUDE_VERSION
# Index digest: $MAGNITUDE_IMAGE_DIGEST
# linux/amd64: $MAGNITUDE_IMAGE_DIGEST_AMD64
# linux/arm64: $MAGNITUDE_IMAGE_DIGEST_ARM64

## Windows Docker Desktop + NVIDIA (WSL2 backend)
# 1) Install current NVIDIA driver on Windows; enable WSL2 backend + GPU in Docker Desktop.
# 2) Pull by digest:
docker pull ${MAGNITUDE_IMAGE}@${MAGNITUDE_IMAGE_DIGEST}

# 3) Run (host loopback publish; keep the named volume):
docker run -d --name magnitude --restart unless-stopped --gpus all \\
  -p 127.0.0.1:10100:10100 -v magnitude:/data \\
  ${MAGNITUDE_IMAGE}@${MAGNITUDE_IMAGE_DIGEST}

# Or: docker compose -f compose/docker-compose.pinned.yml up -d
# (compose file already pins the index digest; uncomment gpus: all on NVIDIA hosts)

# 4) First start prints a network key — required for calls through the published port.
#    Copy it once; treat as secret. Volume magnitude holds models + key + identity.
docker logs magnitude
docker exec magnitude magnitude --version
docker exec magnitude magnitude hardware
docker ps   # wait until healthy

# 5) Open http://127.0.0.1:10100 and sign in with the network key.
#    API: http://127.0.0.1:10100/inference/v1  (Authorization: Bearer <key>)

## Notes
- Containers on Windows cannot use AMD/Intel GPUs; NVIDIA needs --gpus all.
- Docker Desktop VM memory may be lower than host RAM — raise Resources if models look "too large".
- The container does NOT self-update the image; recreate with the same volume to upgrade.
- Author box (2026-12-08): no Docker Engine — digests verified over Hub/registry HTTP only.
TXT

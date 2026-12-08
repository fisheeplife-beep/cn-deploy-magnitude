#!/usr/bin/env bash
# Print (do not execute) the Windows + RTX 5060 Ti primary path for the user machine.
set -euo pipefail
# shellcheck disable=SC1091
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

cat <<TXT
# Magnitude Windows x64 primary path (print-only)
# Pin: $MAGNITUDE_TAG  version $MAGNITUDE_VERSION  commit $MAGNITUDE_COMMIT
# Published: $MAGNITUDE_RELEASE_PUBLISHED_UTC (= 2026-12-08 08:19:53 Asia/Shanghai)
# Desktop installer: magnitude-desktop-windows-x64-$MAGNITUDE_VERSION.exe
# SHA-256: $MAGNITUDE_SHA256_DESKTOP_WINDOWS_X64
# CLI-only archive: magnitude-cli-only-windows-x64-msvc.tar.gz
# SHA-256: $MAGNITUDE_SHA256_CLI_ONLY_WINDOWS_X64

## 0) Prerequisites on the Windows machine
- Windows 10 1809+ / Windows 11, x64
- RTX 5060 Ti (~16GB VRAM) + current NVIDIA driver (CUDA/Vulkan path per official Hardware docs)
- ~32GB system RAM recommended for larger models that spill to RAM/SSD
- Free disk for installer (~243MiB) + models (often many GiB)
- Account path example: C:\\Users\\youyoungyu\\

## 1A) Preferred: pin at install (PowerShell) — desktop + CLI
& ([scriptblock]::Create((irm https://magnitude.dev/install.ps1))) -Desktop -Version $MAGNITUDE_VERSION
# Then immediately pin (also done by -Version, but confirm):
magnitude update status
magnitude update pin
# Or: magnitude update install $MAGNITUDE_VERSION

## 1B) Or download the formal Release .exe and verify SHA-256 first
\$url = "https://github.com/magnitudedev/magnitude/releases/download/%40magnitudedev/cli%40$MAGNITUDE_VERSION/magnitude-desktop-windows-x64-$MAGNITUDE_VERSION.exe"
\$out = "\$env:USERPROFILE\\Downloads\\magnitude-desktop-windows-x64-$MAGNITUDE_VERSION.exe"
Invoke-WebRequest -Uri \$url -OutFile \$out
Get-FileHash \$out -Algorithm SHA256
# expect: $MAGNITUDE_SHA256_DESKTOP_WINDOWS_X64
# Run the installer; it installs under %LOCALAPPDATA%\\Programs\\Magnitude

## 1C) CLI-only (no desktop UI) — still pin the version
& ([scriptblock]::Create((irm https://magnitude.dev/install.ps1))) -Version $MAGNITUDE_VERSION
# Installs to %USERPROFILE%\\.magnitude\\cli and exposes magnitude under %LOCALAPPDATA%\\Programs\\Magnitude CLI

## 2) Serve / open
magnitude serve
# Browser app on same machine: http://127.0.0.1:10100
# Default is local-only. Network access needs a key (Settings → Network). Do not commit the key.

## 3) Stop auto-updates from floating away from the pin
# While magnitude serve runs it can self-update unless pinned / autoDownloadUpdates is false.
magnitude update pin
# Optional belt-and-suspenders in %USERPROFILE%\\.magnitude\\config.json:
#   "pinnedVersion": "$MAGNITUDE_VERSION"
#   "autoDownloadUpdates": false

## 4) User-machine verification checklist (author box could NOT do these)
- [ ] installer / CLI-only archive SHA-256 matches pin
- [ ] magnitude --version prints $MAGNITUDE_VERSION
- [ ] magnitude update status shows pinned
- [ ] nvidia-smi sees RTX 5060 Ti
- [ ] download a recommended model; load it; one short chat
- [ ] still on 127.0.0.1:10100 unless network key intentionally enabled
- [ ] optional Docker Desktop path: see print-docker-path.sh (digest pin + --gpus all)

## Do NOT
- npm install -g @magnitudedev/cli   # npm latest is still 0.0.15 (2026-09-17); GitHub formal is $MAGNITUDE_VERSION
- irm … | iex / curl|sh without -Version / --version $MAGNITUDE_VERSION
- treat macin.top (and similar) "Windows only via WSL" + npm advice as official — native Windows x64 installer exists
- follow Docker tag :latest without digest
- commit network keys / MAGNITUDE_NETWORK_KEY / local/.env
TXT

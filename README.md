# cn-deploy-magnitude

Chinese, follow-along **deployment companion** for [magnitudedev/magnitude](https://github.com/magnitudedev/magnitude) (open-source inference engine that spreads models across GPU, RAM, and SSD) — not an official fork, and not a verbatim copy of upstream docs or third-party Chinese write-ups.

**Start here (ZH):** [README.zh-CN.md](./README.zh-CN.md)

Choosing between local inference engines? [local-engine-picker](https://github.com/fisheeplife-beep/local-engine-picker) compares Basalt, Magnitude, TensorFold, and Strata for your OS and GPU, with pinned releases and stale-command warnings. Series index: [cn-deploy](https://github.com/fisheeplife-beep/cn-deploy).

Official docs at [docs.magnitude.dev](https://docs.magnitude.dev) are English-only. This companion pins formal GitHub Release **`@magnitudedev/cli@0.3.20`** (`0.3.20`), verifies SHA-256 for key Windows/Linux assets, pins the official Docker **digest**, and treats **Windows x64 + RTX 5060 Ti** (native installer or Docker Desktop + NVIDIA) as the primary path for the author's target machine.

### What you get

- Preflight + network / Release digest / Docker Hub registry probes
- A pinned CLI-only installer that downloads a formal Release archive, verifies SHA-256, and extracts `magnitude`
- Print-only Windows and Docker paths with version pin / `magnitude update pin` / digest form
- Notes on the **stale npm** `@magnitudedev/cli` (`latest` still `0.0.15`), unpinned `curl|sh` / `irm|iex`, auto-update while `serve` runs, port `10100`, loopback vs Docker network key
- An honest verification boundary (author box: Linux x86_64, **no Docker Engine**, **no NVIDIA GPU**)

### Verification snapshot (author box, 2026-12-08, Asia/Shanghai, Linux x86_64)

| Path | Status |
|------|--------|
| Upstream Apache-2.0 identity + pin `@magnitudedev/cli@0.3.20` (`85dcc5a86705…`); formal release | **Confirmed** |
| Network probes (`README.zh-CN.md` / docs `/zh*` are HTTP 404; npm latest `0.0.15`) | **Verified** |
| Release asset digests for CLI-only linux/windows + Windows desktop `.exe` + `magnitude-release.json` | **Verified** |
| Docker Hub / registry digests for `magnitudedev/magnitude:0.3.20` | **Verified** (HTTP; no `docker pull`) |
| Shallow clone pin | **Verified** |
| Extract linux CLI-only; `--version` / `--help`; `serve` on `127.0.0.1:10100`; `/` + `/inference/v1/models` | **Verified** |
| Windows installer execution / Docker pull+compose / GPU load / real chat | **Not verified** (no Docker, no NVIDIA on author box) |

Pinned baseline: **`0.3.20`** / tag **`@magnitudedev/cli@0.3.20`** (`85dcc5a8670583b4e03d831deba66f7184b13335`), published **2026-12-08 08:19:53 Asia/Shanghai**. Docker index digest **`sha256:7854f7d4312450f4d57689d663ee1f20e1eedbe2f887ce0a077526e613c72560`**. Details in `examples/`.

### Quick start (author-box probes)

```bash
./scripts/preflight.sh
./scripts/probe-network.sh
./scripts/probe-release.sh
./scripts/probe-images.sh
./scripts/clone-upstream.sh
./scripts/install-cli.sh          # downloads linux-x64 CLI-only on this Linux box
./scripts/verify-checksums.sh
./scripts/smoke.sh
./scripts/print-windows-path.sh   # print-only steps for Windows + 5060 Ti
./scripts/print-docker-path.sh    # print-only digest-pinned Docker path
```

### License

Companion scripts/docs: **MIT** (Copyright (c) 2026 fisheeplife-beep). Upstream Magnitude: **Apache License 2.0** (LICENSE appendix: **Copyright 2026 Magnitude AI Inc.**). This companion does not re-license upstream source or release binaries.

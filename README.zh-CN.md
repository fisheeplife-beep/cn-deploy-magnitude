# Magnitude 国内可跟做部署配套

> 上游仓库：[magnitudedev/magnitude](https://github.com/magnitudedev/magnitude)（**Apache License 2.0**，LICENSE 附录写明 **Copyright 2026 Magnitude AI Inc.**；约 11822 星，2026-12-08 实测）
> 站点 / 文档：[magnitude.dev](https://magnitude.dev) · [docs.magnitude.dev](https://docs.magnitude.dev)（Windows / CLI only / Docker / Network access；均为英文）
> 发行页：[Release @magnitudedev/cli@0.3.20](https://github.com/magnitudedev/magnitude/releases/tag/@magnitudedev/cli@0.3.20)（2026-12-08T00:19:53Z，即 **2026-12-08 08:19:53 Asia/Shanghai**，正式版，非 draft / 非 pre-release）
> 源码钉：`@magnitudedev/cli@0.3.20`（commit `85dcc5a8670583b4e03d831deba66f7184b13335`）
> 关键发行资产（GitHub Release `digest`，本仓已本地下载 `sha256sum` 复核）：
> - `magnitude-release.json` — **sha256:a47e55063eecbc264f9dceb3b6bf8b333a2de4bb514db2a1f76163ec63305b2d**
> - `magnitude-cli-only-linux-x64-gnu.tar.gz` — **sha256:b3313edc3384e7a6e7da19328d11fea65e205d0877fce23231a46462b5dc5dea**
> - `magnitude-cli-only-windows-x64-msvc.tar.gz` — **sha256:7b56cfeeb275e13af3a59727aa309c5200a3eab763d36716bb33a2d389567ace**
> - `magnitude-desktop-windows-x64-0.3.20.exe` — **sha256:ce820dc9ae492c526b2b28bc992ce71df41456ab37c466bdbdcb9ba7297370f8**
> 官方容器（Docker Hub `magnitudedev/magnitude:0.3.20`，registry manifest list 复核）：
> - index / list digest — **sha256:7854f7d4312450f4d57689d663ee1f20e1eedbe2f887ce0a077526e613c72560**
> - linux/amd64 — **sha256:23baee6a0ada17e8dc1026bea5265c41164f3835775885f8cbbe504c558574e1**
> - linux/arm64 — **sha256:39ace16082b97650cd557bd19a31aecfde3f51c9093731d57157ddf83298c6ed**
> 本仓性质：**独立中文部署配套**（预检 / 钉 tag 浅克隆 / Release 校验 / 镜像 digest 探针 / 国内网络与踩坑），**不是**官方镜像或 fork，也**不会**整页搬运上游 README 或他人中文文。上游是 Apache-2.0，本配套仓自身是 MIT，并不重新授权上游代码或发行包。

Magnitude 是开源本地推理引擎：把模型分摊到 **GPU / 内存 / SSD**，支持 Apple Silicon、NVIDIA、AMD、Intel 或纯 CPU；有桌面端、CLI、官方 Docker 镜像。默认服务端口 **10100**；OpenAI / Anthropic 兼容 API 在 `/inference/v1` 与 `/inference/anthropic`。

官方没有完整中文 README；`docs.magnitude.dev` 的 `/zh`、`/zh-CN`、`/cn` 在 2026-12-08 探针为 **404**。网上中文文（如 [macin.top](https://macin.top/posts/9b2d869d/)）仍主推 `npm i -g @magnitudedev/cli`，并称 Windows 只能 WSL——但 npm `latest` 停在 **0.0.15**（约 2026-09-17），与 GitHub 正式版 **0.3.20** 不是同一条线；官方现有**原生 Windows x64** 安装包。

本仓主推：**钉正式版 `0.3.20`**，在用户 Windows + RTX 5060 Ti 上走原生安装（或 Docker Desktop + NVIDIA + **digest**）。不要把 npm、未钉版本的 `curl|sh` / `irm|iex`、浮动 `latest`、云登录当成部署。

系列索引：[cn-deploy](https://github.com/fisheeplife-beep/cn-deploy)。

本地推理选型：[local-engine-picker](https://github.com/fisheeplife-beep/local-engine-picker) 会按操作系统和显卡比较 Basalt、Magnitude、TensorFold、Strata 这几个引擎，给出推荐钉版和过时安装命令提示。

---

## 验证边界（请先看）

| 路径 | 本仓作者环境验证状态（2026-12-08，Asia/Shanghai，Linux x86_64） |
|------|----------------------------------------------------------------|
| **上游身份 / 许可证** | ✅ **已确认** — `magnitudedev/magnitude` 为 **Apache-2.0**（Copyright 2026 Magnitude AI Inc.）；钉 **`@magnitudedev/cli@0.3.20`**（`85dcc5a86705…`） |
| **文档 / 中文缺口 / npm** | ✅ **已验证** — 见 [`examples/network-probe.txt`](./examples/network-probe.txt)。官方中文 README / docs `/zh*` 均为 **HTTP 404**；npm `@magnitudedev/cli` `latest=0.0.15`，无 `0.3.20` |
| **GitHub Release 元数据与资产 digest** | ✅ **已验证** — 正式版；关键资产 digest 与本地下载 `sha256sum` 一致。见 [`examples/release-probe.txt`](./examples/release-probe.txt)、[`examples/checksums.txt`](./examples/checksums.txt) |
| **Docker Hub / registry digest** | ✅ **已验证（HTTP）** — `0.3.20` index/amd64/arm64 与 pin 一致；**未**在作者机 `docker pull`。见 [`examples/image-probe.txt`](./examples/image-probe.txt) |
| **浅克隆钉 tag** | ✅ **已验证** — 见 [`examples/clone-upstream.txt`](./examples/clone-upstream.txt) |
| **Linux CLI-only 解压 + `--version` / `serve` 回环** | ✅ **已验证** — `magnitude --version` → `0.3.20`；`serve` 默认 `bind: 127.0.0.1`；`GET /` 与 `/inference/v1/models` 返回 200（无模型时列表为空）。见 [`examples/smoke.txt`](./examples/smoke.txt) |
| **Windows 安装包在 Windows 本机执行 / RTX 5060 Ti GPU 冒烟 / 真实对话** | ❌ **未验证** — 作者机是 Linux；已下载并校验 Windows `.exe` / CLI-only 资产 sha256，但**没有**在用户 Windows 本机执行。请按下文「本机补验」勾选 |
| **Docker pull / Compose 起栈 / `--gpus all`** | ❌ **未验证** — 作者机无 Docker Engine；digest 仅 HTTP 复核 |

作者机快照见 [`examples/host-snapshot.txt`](./examples/host-snapshot.txt)。

---

## 主推路径 A：Windows x64 + RTX 5060 Ti（用户本机）

面向：Windows 10 1809+ / 11 x64，RTX 5060 Ti（约 16GB VRAM），系统内存约 32GB。账号路径示例：`C:\Users\youyoungyu\`。

> 官方说明：原生 Windows 支持 CPU 与兼容的 NVIDIA CUDA / Vulkan；详见 [Windows](https://docs.magnitude.dev/installation/windows) 与 [Hardware](https://docs.magnitude.dev/hardware)。

### A1 桌面端（推荐给本机交互）

1. **钉版本安装（PowerShell）**  
   ```powershell
   & ([scriptblock]::Create((irm https://magnitude.dev/install.ps1))) -Desktop -Version 0.3.20
   magnitude update pin
   magnitude --version
   ```
   期望版本：`0.3.20`。

2. **或先下正式版 `.exe` 再校验**  
   资产：`magnitude-desktop-windows-x64-0.3.20.exe`  
   期望 SHA-256：`ce820dc9ae492c526b2b28bc992ce71df41456ab37c466bdbdcb9ba7297370f8`  
   完整命令见 `./scripts/print-windows-path.sh`。

3. **打开应用 / 本机服务**  
   默认本机访问：`http://127.0.0.1:10100`。按 Quick start 选模型下载。  
   **网络访问**默认关闭；开启后需要 network key（密钥，勿提交）。

4. **防止 `serve` 自更新漂走**  
   `magnitude serve` 运行中会检查并可能自动安装更新。钉住：  
   `magnitude update pin`  
   或在 `%USERPROFILE%\.magnitude\config.json` 写 `"pinnedVersion": "0.3.20"` / `"autoDownloadUpdates": false`。

### A2 CLI-only（本机当推理服务、不要桌面壳）

```powershell
& ([scriptblock]::Create((irm https://magnitude.dev/install.ps1))) -Version 0.3.20
magnitude update pin
magnitude serve
```

安装目录：`%USERPROFILE%\.magnitude\cli`；命令入口在 `%LOCALAPPDATA%\Programs\Magnitude CLI`。

### 本机补验清单（作者机做不到，请你勾）

- [ ] 安装包 / 归档 SHA-256 与 pin 一致  
- [ ] `magnitude --version` 为 `0.3.20`；`magnitude update status` 显示已 pin  
- [ ] `nvidia-smi` 看到 RTX 5060 Ti  
- [ ] 下载并加载推荐模型；浏览器或 API 打通一句短对话  
- [ ] 仍绑在 `127.0.0.1:10100`（或已有意开启网络访问并保管 network key）

---

## 备选路径

| 路径 | 适用 | 说明 |
|------|------|------|
| **B Docker Desktop + NVIDIA** | Windows + Docker Desktop（WSL2）+ NVIDIA | `docker pull magnitudedev/magnitude@sha256:7854f7d4312450f4d57689d663ee1f20e1eedbe2f887ce0a077526e613c72560`；见 `compose/docker-compose.pinned.yml` 与 `./scripts/print-docker-path.sh`。容器经发布端口访问**需要 network key**；作者机未 pull |
| **C Linux CLI-only 钉版本** | Linux x64 | 本仓 `./scripts/install-cli.sh` + `smoke.sh` 已在作者机跑通非 GPU 冒烟 |
| **D 官方安装脚本钉版本** | macOS / Linux | `curl -fsSL https://magnitude.dev/install.sh \| sh -s -- --version 0.3.20` 后 `magnitude update pin` |
| **E 桌面端其它平台** | macOS / Linux deb/rpm | 使用同一 Release 上的 desktop 资产；本仓未在作者机安装桌面包 |

---

## 安装陷阱（务必读）

1. **不要 `npm i -g @magnitudedev/cli`**：npm `latest` 仍是 **0.0.15**，没有 0.3.20。  
2. **不要无版本管道安装**：`curl|sh` / `irm|iex` 必须带 `--version 0.3.20` / `-Version 0.3.20`。  
3. **`magnitude serve` 会自更新**：不 pin 就会离开本仓钉死的版本。  
4. **不要跟 Docker `latest`**：钉 digest；`latest` 以后会变。  
5. **第三方中文文过时**：macin.top 等仍推 npm +「Windows 只能 WSL」；官方已有原生 Windows。  
6. **端口 10100**：本机默认回环；Docker 发布端口后需要 network key。  
7. **密钥不要进 Git**：network key / `MAGNITUDE_NETWORK_KEY` / `local/.env` 已在 gitignore 思路里，勿提交。  
8. **模型授权与引擎授权分开**：引擎 Apache-2.0；具体权重还要看模型卡协议。

---

## 脚本一览

| 脚本 | 作用 |
|------|------|
| `scripts/preflight.sh` | 检查 curl / tar / 平台 / 磁盘 / Docker / GPU |
| `scripts/probe-network.sh` | 文档、GitHub、官方中文路径（应为 404）、npm、第三方中文 |
| `scripts/probe-release.sh` | 核对正式版元数据与关键资产 digest |
| `scripts/probe-images.sh` | Docker Hub + registry digest |
| `scripts/clone-upstream.sh` | 浅克隆钉死的 tag 并核对 commit |
| `scripts/install-cli.sh` | 下载并校验当前平台 CLI-only 后解压 |
| `scripts/verify-checksums.sh` | 复核 `data/downloads/` 里已有的钉死资产 |
| `scripts/smoke.sh` | 非 GPU 冒烟：`--version` / `serve` 回环 / HTTP |
| `scripts/print-windows-path.sh` | **只打印** Windows + 5060 Ti 主推步骤 |
| `scripts/print-docker-path.sh` | **只打印** digest 钉死的 Docker 步骤 |

密钥只允许出现在 gitignore 的 `local/.env`。实例值不要提交。

国内网络、代理和「不要用 npm / 浮动 tag」见 [`docs/china-network.md`](./docs/china-network.md)。

---

## 中文缺口证据（2026-12-08）

| URL | HTTP |
|-----|------|
| `…/main/README.zh-CN.md` / `README.zh.md` / `README_CN.md` | 404 |
| `https://docs.magnitude.dev/zh` / `/zh-CN` / `/cn` / `/zh/get-started` | 404 |
| `https://magnitude.dev/zh` | 404 |
| 官方英文文档 Windows / CLI only / Docker / Network access | 200 |
| npm `@magnitudedev/cli` `dist-tags.latest` | **0.0.15**（无 0.3.20） |
| 第三方中文：macin.top「详细部署教程」 | 200，但主推 npm + WSL，与当前官方原生 Windows / GitHub 0.3.20 不符 |

因此：官方仍无完整中文 README；本仓补的是**可跟做的钉版本部署配套**，不是上游文档翻译件，也不整页搬运第三方文。

---

## 许可

本配套仓的脚本与文档：**MIT License**（Copyright (c) 2026 fisheeplife-beep）。

上游 Magnitude：**Apache License 2.0**（Copyright 2026 Magnitude AI Inc.）。本仓不重新授权上游源码或发行包，也不是官方产品、镜像或 fork。

# 国内网络说明

本页只写这份配套会碰到的网络点，不是通用翻墙教程。作者机在 **2026-12-08 Asia/Shanghai** 从一台已能访问 GitHub / Docker Hub 的 Linux 机器上探针；你的网络路径可能不同。

## 主推路径会访问什么

路径 A（Windows 原生安装）通常访问：

- `https://magnitude.dev/install.ps1`（若用官方脚本；务必带 `-Version 0.3.20`）
- 或 GitHub Releases 上的 `magnitude-desktop-windows-x64-0.3.20.exe`（约 243 MiB）
- 模型下载：Hugging Face（体积远大于引擎；弱网请用你已有的 HF 镜像 / 代理）

路径 B（Docker）访问 Docker Hub 上的 `magnitudedev/magnitude`。本仓钉死 **digest**：

- index：`sha256:7854f7d4312450f4d57689d663ee1f20e1eedbe2f887ce0a077526e613c72560`
- linux/amd64：`sha256:23baee6a0ada17e8dc1026bea5265c41164f3835775885f8cbbe504c558574e1`
- linux/arm64：`sha256:39ace16082b97650cd557bd19a31aecfde3f51c9093731d57157ddf83298c6ed`

校验和以 GitHub Release 的 `digest` / `magnitude-release.json` 为准，本仓写死在 `scripts/common.sh`。`./scripts/install-cli.sh` / `./scripts/verify-checksums.sh` 先校验再解压。校验失败就停。

## 不要用过期的 npm 线，也不要跟浮动通道

- npm 上 `@magnitudedev/cli` 的 **`latest` 仍是 `0.0.15`**（发布时间约 2026-09-17 Asia/Shanghai），**没有** `0.3.20`。不要把 `npm i -g @magnitudedev/cli` 当主推。
- 不要无版本地跑 `curl -fsSL https://magnitude.dev/install.sh | sh` 或 `irm https://magnitude.dev/install.ps1 | iex`；要用 `--version 0.3.20` / `-Version 0.3.20`，装完再 `magnitude update pin`。
- 不要跟 Docker 浮动 tag `latest`；即使探针时 `latest` 与 `0.3.20` 指向同一 digest，之后也会分开。
- `magnitude serve` 运行时会检查并可能自动安装更新，除非 pin / 关闭 `autoDownloadUpdates`。

## 中文缺口与第三方文

官方文档站与仓库仍是英文；`README.zh-CN.md`、`docs.magnitude.dev/zh*` 等在 2026-12-08 探针为 **HTTP 404**。

网上能搜到的中文文（例如 [macin.top 一篇「详细部署教程」](https://macin.top/posts/9b2d869d/)）主推 `npm install -g @magnitudedev/cli`，并称 Windows 只能走 WSL。这与当前官方路径不符：官方已有 **原生 Windows x64** 安装包 / `install.ps1 -Desktop`，正式版在 GitHub Releases，不在 npm `latest`。可以把第三方文当背景，**不要**整页照做。

## 镜像与代理

- 发行包：可在能访问 GitHub 的机器上下好，设 `MAGNITUDE_ARCHIVE=/path/to/…` 给 `install-cli.sh` 做离线校验。
- Docker：若 Hub 拉不动，用你已有的镜像加速器 / 代理；**仍要核对 digest**，不要换成来路不明的同名镜像。
- 若你已有 HTTP/HTTPS 代理，给 `curl` / `git` / Docker 设 `https_proxy` 即可。本仓脚本不会代你写死某个代理地址。

## 密钥

Docker 与开启网络访问后会出现 **network key**。它是密钥：只放在本机配置 / 容器 volume / `local/.env`（已 gitignore），不要提交到 Git，也不要贴进 Issue。

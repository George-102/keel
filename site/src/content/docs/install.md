---
title: 安装
description: keel 在 macOS、Linux、Windows 上的安装、验证、升级与卸载。
---

keel 以单个二进制分发，通过 GitHub Release 发布。安装脚本会识别平台并抓取对应产物。

## macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Flow-Locus/keel/main/scripts/install.sh | sh
```

脚本把二进制放到 PATH 可写目录（默认 `~/.local/bin`），结束后会提示是否需要把该目录加入 shell 配置。

## Windows

PowerShell：

```powershell
irm https://raw.githubusercontent.com/Flow-Locus/keel/main/scripts/install.ps1 | iex
```

安装到 `%LOCALAPPDATA%\keel\bin`，并把它加入当前用户的 PATH。

:::caution[执行远程脚本前]
安装脚本是公开可审阅的纯文本：`scripts/install.sh` 与 `scripts/install.ps1`。如果不放心管道执行，可以先用 `curl -fsSL ... -o install.sh` 下载、阅读，再本地运行。
:::

## 手动安装

1. 打开 [Releases](https://github.com/Flow-Locus/keel/releases) 页面。
2. 下载对应平台的归档（`keel-<os>-<arch>`）。
3. 解压后把 `keel` 放进任意 PATH 目录。

## 验证

```bash
keel --version
```

## 第一次运行

```bash
cd your-project
keel
```

首次启动会检查环境并引导写入用户配置 `~/.keel/config.toml`。模型 key 只以环境变量名引用，明文不落盘。

## 升级

重新执行对应平台的安装命令即可覆盖旧版本。用户配置与会话数据不会被覆盖。

## 卸载

```bash
# macOS / Linux
rm -f ~/.local/bin/keel
rm -rf ~/.keel
```

```powershell
# Windows
Remove-Item "$env:LOCALAPPDATA\keel" -Recurse -Force
Remove-Item "$env:USERPROFILE\.keel" -Recurse -Force
```

`~/.keel` 保存会话、trace 与内置数据库。删除前建议先 `keel export --all -o backup/` 导出。

## 环境要求

| 项 | 要求 |
| --- | --- |
| 平台 | Windows 10+、macOS 12+、主流 Linux 发行版 |
| 终端 | Windows Terminal / PowerShell 7 / bash / zsh |
| 数据 | 本机 PostgreSQL（未配置 `DATABASE_URL` 时使用内置库） |
| 网络 | 仅模型 API 调用需要外网 |

## 只想看看公开契约

公开 SDK 只依赖 Rust 标准库，可以独立编译运行，不需要发行版二进制：

```bash
cargo run -p keel-sdk --example demo
```

这会用 mock 模型跑一轮事件流，展示 `keel-api` 的契约形态。详见 [SDK 与公开 API](/sdk)。

# keel

终端优先的编码 agent CLI —— 在本地终端里理解代码库、回答问题、调用工具并留下可审计的 trace。

> 本仓库是 keel 的**公开入口**：用户文档、安装脚本、公开 SDK 与插件示例。  
> 发行版二进制由官方构建并通过 GitHub Release 发布，不需要（也不建议）从本仓库源码构建完整 CLI。

## 安装

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/Flow-Locus/keel/main/scripts/install.sh | sh
```

### Windows

```powershell
irm https://raw.githubusercontent.com/Flow-Locus/keel/main/scripts/install.ps1 | iex
```

安装后：

```bash
keel --version
keel                      # 启动交互会话
keel run -p "读 Cargo.toml 的 package 段"  # 非交互单轮
keel export --all -o backup/               # 导出脱敏 JSONL trace
```

## 能力概览

- 终端 REPL：流式回答、中断、会话恢复、多行输入
- 工具：`read` / `glob` / `grep` 等只读工具，MCP 形状接口
- 安全：工作模式 × 读取安全档，逐次审批，隐私硬保护
- 审计：全量 trace（事件带 `seq`）、权限裁决留痕、JSONL 导出
- 模型：OpenAI 兼容 / Anthropic 原生 / 本地模型 / 代理
- 扩展：公开 SDK 与插件入口（见 [`sdk/`](sdk/) 与 [`plugins/`](plugins/)）

## 文档

在线文档站：<https://flow-locus.github.io/keel/>

| 文档 | 内容 |
|---|---|
| [用户指南](docs/user-guide.md) | 安装、命令、模式、配置 |
| [公开架构](docs/public-architecture.md) | 公开边界与扩展模型 |
| [trace 说明](docs/trace.md) | 事件类型、脱敏、导出 |
| [API 契约](docs/api/README.md) | 公开 schema 与事件样例 |
| [FAQ](docs/faq.md) | 常见问题 |

文档站源码在 [`site/`](site/)，Astro + Starlight，push 到 `main` 后由 GitHub Actions 自动构建发布。

## 从源码运行公开 Demo

公开 SDK 只依赖 Rust 标准库，可独立编译运行：

```bash
cargo run -p keel-sdk --example demo
```

这会用一个 mock 模型跑一轮事件流，展示 `keel-api` 的公开契约形态。

## License

本仓库内容受版权保护，未授予开源许可证。详见 [LICENSE.md](LICENSE.md)。  
公开 SDK 的许可证如后续单独开放，会在对应目录内另行声明。

---
title: SDK 与公开 API
description: keel-api 的稳定契约、keel-sdk 的 mock 实现，以及一个可独立运行的 demo。
---

公开契约由 `keel-api` crate 表达：事件信封、工具名、权限动作与裁决、端口 trait。`keel-sdk` 提供 mock 实现与 demo runner。

| crate | 用途 |
| --- | --- |
| `keel-api` | 稳定公开契约：事件、权限类型、端口 trait |
| `keel-sdk` | mock 实现与 demo runner，可独立编译运行 |

两者只依赖 Rust 标准库，不需要发行版二进制。

## 设计原则

- 事件 schema 版本化：`schema_version = 1`；
- 枚举值使用 `snake_case`，与 JSONL 导出一致；
- payload 必须脱敏后才能进入 trace / 导出；
- 公开 API 不依赖任何内部实现 crate。

## 裁决类型

```rust
use keel_api::{Action, Verdict};

fn verdict_label(v: Verdict) -> &'static str {
    match v {
        Verdict::Allowed => "allowed",
        Verdict::NeedApproval => "need_approval",
        Verdict::PrivacyNeedAsk => "privacy_need_ask",
        Verdict::ReviewAgent => "review_agent",
        Verdict::Denied => "denied",
    }
}

let _ = (Action::Read, verdict_label(Verdict::Allowed));
```

| 裁决 | 含义 |
| --- | --- |
| `Allowed` | 直接执行 |
| `NeedApproval` | 需要人工批准 |
| `PrivacyNeedAsk` | 命中隐私基线，需要单独同意 |
| `ReviewAgent` | 交给审查 agent 判定，可疑升级人工 |
| `Denied` | 拒绝，原因回传模型 |

## 跑 demo

```bash
cargo run -p keel-sdk --example demo
```

demo 用一个 mock 模型跑一轮事件流，把 `keel-api` 的契约形态打出来：

```text
[session_start] seq=1
[user_message]  seq=2  "读 Cargo.toml 的 package 段"
[tool_call]     seq=3  read { target: "Cargo.toml" }
[permission_decision] seq=4  auto_approved  rule=root-internal-free-read
[tool_result]   seq=5  摘要 312 bytes
[model_response] seq=6
[session_end]   seq=7
```

## 典型用途

| 场景 | 用到的部分 |
| --- | --- |
| 写插件 | 事件类型 + 权限裁决类型 |
| 做 trace 分析工具 | 事件信封 + JSONL schema |
| 接入自研工具 | 工具注册表与端口 trait |
| 在 CI 里验证契约 | `keel-sdk` 的 mock runner |

## 单向依赖

- 发行版运行时可以依赖 `keel-api`；
- `keel-api` 不依赖任何运行时内部模块；
- 公开 SDK 不反向调用私有实现。

这条规则保证公开仓库可以持续演进，同时不暴露核心实现细节。

## 相关页面

- [公开架构](/architecture)
- [插件](/plugins)
- [事件参考](/events)

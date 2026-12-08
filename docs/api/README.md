# 公开 API 契约

公开契约由 [`keel-api`](../../sdk/keel-api/) crate 表达：事件信封、工具名、权限动作与裁决、端口 trait。

## 设计原则

- 事件 schema 版本化：`schema_version = 1`；
- 枚举值使用 `snake_case`，与 JSONL 导出一致；
- payload 必须脱敏后才能进入 trace/导出；
- 公开 API 不依赖任何内部实现 crate。

## 事件样例

见 [events.jsonl](events.jsonl)。

## Rust 使用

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

---
title: 事件参考
description: trace 事件信封与 payload 字段，schema_version = 1。
---

trace 与导出使用同一套事件 schema。版本化字段是 `schema_version`，当前为 `1`。

## 信封

```json
{
  "schema_version": 1,
  "session_id": "a3f2c1d0-0000-4000-8000-000000000001",
  "seq": 2,
  "ts": "2026-12-01T10:00:01Z",
  "event_type": "user_message",
  "payload": { "role": "user", "summary": "读 Cargo.toml 的 package 段" }
}
```

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `schema_version` | int | 当前为 `1`，破坏性变更时递增 |
| `session_id` | string (UUID) | 会话标识 |
| `seq` | int | 会话内递增，从 1 开始 |
| `ts` | string (RFC 3339) | 事件发生时间，UTC |
| `event_type` | string | 事件类型，`snake_case` |
| `payload` | object | 与类型相关的字段，已脱敏 |

## 事件类型与 payload

### `session_start` / `session_end`

```json
{"event_type":"session_start","payload":{}}
{"event_type":"session_end","payload":{"status":"completed"}}
```

`status` 取值：`completed`、`interrupted`、`failed`。

### `user_message`

```json
{"event_type":"user_message","payload":{"role":"user","summary":"读 Cargo.toml 的 package 段"}}
```

只存摘要，不存完整输入。

### `model_response`

```json
{"event_type":"model_response","payload":{"summary":"package 段包含 name、version、edition 三个字段"}}
```

### `tool_call` / `tool_result`

```json
{"event_type":"tool_call","payload":{"name":"read","target":"Cargo.toml"}}
{"event_type":"tool_result","payload":{"summary":"[package] 段共 6 行","truncated":false}}
```

`truncated` 表示输出是否被截断——看到 `true` 就知道模型拿到的不是全文。

### `permission_decision`

```json
{
  "event_type": "permission_decision",
  "payload": {
    "action": "read",
    "classifier": "safe",
    "decision": "auto_approved",
    "rule_name": "root-internal-free-read"
  }
}
```

| 字段 | 说明 |
| --- | --- |
| `action` | 动作类别：`read` / `write` / `exec` / `net` |
| `classifier` | 分级结果：`safe` / `dangerous` / `privacy` |
| `decision` | 裁决结果 |
| `rule_name` | 命中的规则名，便于核对为什么这么判 |

隐私相关事件只记文件名与规则名，不记内容。

### `error`

```json
{"event_type":"error","payload":{"kind":"tool_failed","summary":"grep: no such directory"}}
```

### `turn_state` / `todo_update`

```json
{"event_type":"turn_state","payload":{"phase":"tool_running"}}
{"event_type":"todo_update","payload":{"items":[{"text":"定位入口","done":true}]}}
```

### `context_truncated` / `compaction`

```json
{"event_type":"compaction","payload":{"dropped_turns":4,"kept_turns":6}}
```

### `plan_update`

```json
{"event_type":"plan_update","payload":{"status":"active","steps":3}}
```

## 排序与合并

多个会话的 JSONL 合并后，用 `(session_id, seq)` 排序还原真实顺序。不要依赖 `ts`——同一毫秒内可能有多条事件。

## 稳定性

- 新增事件类型属于兼容变更；
- 新增 payload 字段属于兼容变更；
- 删除或重命名字段会递增 `schema_version`。

消费者应当忽略不认识的字段与类型。

## 相关页面

- [trace 审计](/trace)
- [SDK 与公开 API](/sdk)

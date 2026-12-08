---
title: trace 审计
description: 事件类型、seq 排序、脱敏规则与 JSONL 导出。
---

trace 是 keel 在本机记录的会话事件流：每次工具调用、权限裁决、错误与关键状态变化都有对应事件，并在会话内按递增 `seq` 排序。

## 主要事件类型

| event_type | 说明 |
| --- | --- |
| `session_start` / `session_end` | 会话起止 |
| `user_message` | 用户输入 |
| `model_response` | 模型回复 |
| `tool_call` / `tool_result` | 工具调用与结果摘要 |
| `permission_decision` | 权限裁决（规则来源、裁决、目标摘要） |
| `error` | 错误现场 |
| `turn_state` / `todo_update` | 回合状态与子任务清单变更 |
| `context_truncated` / `compaction` | 上下文截断 / 压缩 |
| `plan_update` | 计划模式状态 |

## 事件信封

导出后每行一个事件，字段固定：

```json
{
  "schema_version": 1,
  "session_id": "...",
  "seq": 1,
  "ts": "...",
  "event_type": "permission_decision",
  "payload": {}
}
```

- `schema_version` 当前恒为 `1`；
- `seq` 在会话内递增，用来还原顺序——即使导出后被乱序合并，也能重排；
- `ts` 是发生时间，不是写入时间。

## 查看与导出

```bash
keel export <会话> -o out.jsonl
keel export --all -o backup/
```

## 用 jq 做审计

看所有审批：

```bash
jq 'select(.event_type == "permission_decision")' keel-trace/*.jsonl
```

看被拒的动作：

```bash
jq 'select(.event_type == "permission_decision") | {seq, action: .payload.action, decision: .payload.decision}' keel-trace/*.jsonl
```

看上下文压缩发生在第几轮：

```bash
jq 'select(.event_type == "compaction") | {session_id, seq}' keel-trace/*.jsonl
```

## 脱敏规则

- 密钥值永不进 trace；
- 文件正文只保留截断摘要；
- 隐私拒绝事件只记文件名 + 规则名 + 裁决；
- 导出同样经过脱敏。

## 保留与空间

trace 与会话同源存储，随会话增长。想控制体积：

- 定期 `keel export --all` 归档后清理旧会话；
- 长任务结束后导出一份 JSONL 附在工单里，而不是长期堆在本地。

trace 只存本机，不上传。

## 相关页面

- [事件参考](/events)
- [隐私保护](/privacy)
- [会话与上下文](/sessions)

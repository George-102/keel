# trace 审计

trace 是 keel 在本机记录的会话事件流：每次工具调用、权限裁决、错误与关键状态变化都有对应事件，并在会话内按递增 `seq` 排序。

## 主要事件类型

| event_type | 说明 |
|---|---|
| `session_start` / `session_end` | 会话起止 |
| `user_message` | 用户输入 |
| `model_response` | 模型回复 |
| `tool_call` / `tool_result` | 工具调用与结果摘要 |
| `permission_decision` | 权限裁决（规则来源、裁决、目标摘要） |
| `error` | 错误现场 |
| `turn_state` / `todo_update` | 回合状态与子任务清单变更 |
| `context_truncated` / `compaction` | 上下文截断/压缩 |
| `plan_update` | 计划模式状态 |

## 查看与导出

```bash
keel export <会话> -o out.jsonl
keel export --all -o backup/
```

导出的 JSONL 每行一个事件，字段包含：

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

## 脱敏

- 密钥值永不进 trace；
- 文件正文只保留截断摘要；
- 隐私拒绝事件只记文件名 + 规则名 + 裁决；
- 导出同样经过脱敏，避免“导出即泄露”。

trace 只存本机，不上传。

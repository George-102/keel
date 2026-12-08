---
title: 配置参考
description: config.toml 字段、取值与环境变量一览。
---

## 顶层

| 字段 | 类型 | 默认 | 说明 |
| --- | --- | --- | --- |
| `default_profile` | string | 无 | 启动时使用的模型 profile 名 |
| `language` | string | `zh-CN` | UI 语言 |
| `reply_style` | string | `concise` | 回复风格 |

## `[agent]`

| 字段 | 类型 | 默认 | 说明 |
| --- | --- | --- | --- |
| `approval_mode` | `ask` \| `auto` \| `full` | `ask` | 工作模式 |
| `context_keep_turns` | int | `6` | 压缩时至少保留的回合数 |
| `max_eval_loops` | int | `3` | 检查评估失败后的重试上限 |
| `command_timeout_secs` | int | `60` | 单条命令超时 |

## `[model.<profile>]`

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `provider` | `openai_compat` \| `anthropic` | 是 | 协议 |
| `base_url` | string | 本地/兼容端点必填 | API 根地址 |
| `model` | string | 是 | 模型名 |
| `key_env` | string | 是（本地可空） | 存放密钥的环境变量名 |
| `context_window` | int | 是 | 上下文窗口大小（token） |
| `thinking` | `on` \| `off` | 否 | 是否启用显式推理 |
| `proxy` | string | 否 | 该 profile 的代理地址 |

## `[security]`

| 字段 | 类型 | 默认 | 说明 |
| --- | --- | --- | --- |
| `read_mode` | `normal` \| `secure` | `normal` | 读取安全档 |
| `ignore_file` | string | `.keelignore` | 项目忽略清单文件名 |

## 环境变量

| 变量 | 作用 |
| --- | --- |
| `DATABASE_URL` | 外部 PostgreSQL 连接串 |
| `KEEL_HOME` | 数据根目录（默认 `~/.keel`） |
| `NO_COLOR` | 关闭 ANSI 颜色 |
| `KEEL_KEY_<PROFILE>` | 密钥值，变量名由 `key_env` 指定 |
| `HTTP_PROXY` / `HTTPS_PROXY` | 全局代理 |

## 完整示例

```toml
default_profile = "deepseek"
language = "zh-CN"

[agent]
approval_mode = "ask"
context_keep_turns = 6
max_eval_loops = 3
command_timeout_secs = 60

[security]
read_mode = "normal"
ignore_file = ".keelignore"

[model.deepseek]
provider = "openai_compat"
base_url = "https://api.deepseek.com/v1"
model = "deepseek-chat"
key_env = "KEEL_KEY_DEEPSEEK"
context_window = 65536

[model.claude]
provider = "anthropic"
model = "claude-sonnet-4-5"
key_env = "KEEL_KEY_ANTHROPIC"
context_window = 200000
thinking = "on"
```

## 校验

`keel doctor` 会检查配置能否解析、`key_env` 是否已导出、模型端点是否可达、数据库是否可连接。

## 相关页面

- [配置](/configuration)
- [模型接入](/models)
- [CLI 参考](/cli)

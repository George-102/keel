---
title: 模型接入
description: OpenAI 兼容端点、Anthropic 原生协议、本地模型与代理。
---

keel 不带模型。你用哪个端点、哪个 key，完全自己决定。

## 支持的 provider

| `provider` | 协议 | 典型端点 |
| --- | --- | --- |
| `openai_compat` | OpenAI Chat Completions 兼容 | DeepSeek、Moonshot、vLLM、LM Studio |
| `anthropic` | Anthropic Messages 原生 | Claude API |
| 本地（OpenAI 兼容） | 同上，指向本机端口 | Ollama、vLLM、LM Studio |

## 多 profile

每个 profile 是一组「端点 + 模型 + 上下文窗口」：

```toml
default_profile = "deepseek"

[model.deepseek]
provider = "openai_compat"
base_url = "https://api.deepseek.com/v1"
model = "deepseek-chat"
key_env = "KEEL_KEY_DEEPSEEK"
context_window = 65536
thinking = "off"

[model.claude]
provider = "anthropic"
model = "claude-sonnet-4-5"
key_env = "KEEL_KEY_ANTHROPIC"
context_window = 200000
thinking = "on"

[model.local]
provider = "openai_compat"
base_url = "http://127.0.0.1:11434/v1"
model = "qwen2.5-coder:14b"
context_window = 32768
```

会话内 `/model` 切换，立即影响后续请求；已经发生的回合不受影响。

## 上下文窗口

`context_window` 不是装饰字段：keel 用它算压缩阈值与状态栏的用量显示。填小了会过早压缩，填大了会撞上服务端的 400。

不确定时按端点文档给的下限填。

## thinking / reasoning

`thinking = "on"` 表示该模型支持显式推理，keel 会把推理内容与最终回复分开呈现。端点不支持时这项会被忽略。

## 本地模型

任何 OpenAI 兼容的本地端点都可以：

```toml
[model.local]
provider = "openai_compat"
base_url = "http://127.0.0.1:11434/v1"
model = "qwen2.5-coder:14b"
context_window = 32768
```

本地端点的 key 可以留空。启动时会做能力探测：如果模型不支持工具调用，keel 会明确降级提示，而不是假装能用。

:::tip[数据不出本机]
本地模型 + 本地数据库是唯一能让会话数据完全不离开这台机器的组合。企业场景优先考虑这条路径。
:::

## 代理

需要走代理时，在 profile 上配代理地址；HTTP(S)_PROXY 环境变量同样生效。keel 的网络流量只来自模型 API 调用，没有别的上报通道。

## 用量

状态栏显示当前会话的 token 用量（`3.2k/64k`）。每轮结束后的用量统计也会作为事件写进 trace，事后可以核对成本。

## 常见问题

| 现象 | 原因 |
| --- | --- |
| 401 | `key_env` 指向的变量没导出，或变量名拼写不一致 |
| 400 context length | `context_window` 填得比模型实际支持的大 |
| 工具调用不生效 | 端点是纯文本模型，未实现 function calling |
| 首字很慢 | 端点排队；换 profile 或改用本地模型排查 |

## 相关页面

- [配置](/configuration)
- [配置参考](/config-reference)

---
title: 插件
description: 通过声明式 manifest 注册命令、hooks 与 MCP 工具。
---

插件是 keel 的公开扩展点。它只通过公开的事件与权限类型与运行时交互，不接触内部实现。

## 最小插件

```text
hello/
├── manifest.toml
└── README.md
```

`manifest.toml`：

```toml
name = "hello"
version = "0.1.0"
description = "示例插件：演示命令注册与事件输出"

[capabilities]
tools = []
commands = ["hello"]

[commands.hello]
description = "输出一条 greeting 事件"
```

运行 `keel` 之后，`/hello` 即可用。

## manifest 字段

| 字段 | 说明 |
| --- | --- |
| `name` | 插件标识，建议与目录同名 |
| `version` | 语义化版本，跟插件自身生命周期走 |
| `description` | 一句话说明，会出现在插件列表里 |
| `capabilities.tools` | 声明的工具名，必须与实现注册的名字一致 |
| `capabilities.commands` | 注册的斜杠命令 |
| `commands.<name>` | 单个命令的元数据 |

## 能力声明为什么重要

插件能做什么，必须在 manifest 里写清楚。运行时只看声明，不看代码——这样审批提示才能给出准确的影响范围，trace 里也才能说清"这个动作是谁发起的"。

## 与 hooks 的关系

插件可以在工具与会话生命周期上挂 hooks（如 `PreToolUse`、`PostToolUse`、`Stop`）。hooks 属于同一个权限体系：hook 里发起的动作照样要过裁决。

## 插件不能做什么

- 不能绕过审批或修改裁决结果；
- 不能读取被隐私基线保护的文件；
- 不能依赖内部实现 crate——只面向 `keel-api`。

## 示例

见公开仓库 [`examples/plugin/hello`](https://github.com/Flow-Locus/keel/tree/main/examples/plugin/hello)。

## 相关页面

- [SDK 与公开 API](/sdk)
- [工具与权限](/tools)
- [公开架构](/architecture)

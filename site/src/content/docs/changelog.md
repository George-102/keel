---
title: 更新日志
description: 公开仓库可见的文档、SDK 与插件契约变更。
---

本页记录公开仓库可见的变更。发行版二进制的完整版本说明见 [Releases](https://github.com/Flow-Locus/keel/releases) 页面。

## Unreleased

- 初始化公开仓库骨架：用户文档、公开架构、trace 说明、API 样例。
- 新增 `keel-api`：公开事件类型、权限裁决类型与端口 trait。
- 新增 `keel-sdk`：可独立编译运行的 mock demo。
- 新增插件示例与用户配置示例。
- 新增本站（Astro + Starlight）作为公开文档与展示入口。

## v0.1.0

- 首个公开预览：终端 REPL、只读工具、三档审批、隐私基线、trace 导出。

## 变更类型约定

| 类型 | 含义 |
| --- | --- |
| 新增 | 新能力、新事件类型、新字段 |
| 变更 | 行为或默认值调整 |
| 修复 | 缺陷修正 |
| 契约 | `keel-api` 或事件 schema 的变化 |

## 相关页面

- [路线图](/roadmap)
- [事件参考](/events)

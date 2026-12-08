# 公开架构

## 公开边界

keel 的公开仓库提供：

1. 用户文档、安装脚本、FAQ；
2. 公开接口契约（`keel-api`）：事件类型、权限裁决类型、工具名、端口 trait；
3. 公开 SDK（`keel-sdk`）：mock 实现与 demo，便于理解扩展模型；
4. 插件示例与配置示例；
5. TUI 组件说明与截图。

完整发行版 CLI 不要求从本仓库构建；官方通过私有构建链产出二进制并发布。

## 扩展模型

```text
插件 / 外部工具
    │
    ▼
公开 API（keel-api）：Event / Action / Verdict / ToolCall / Port traits
    │
    ▼
发行版运行时（由官方构建与发布）
```

扩展作者只需面向 `keel-api` 编程：

- 不依赖内部实现 crate；
- 通过稳定的事件和权限类型交互；
- 使用插件 manifest 声明 capabilities。

## 单向依赖原则

- 发行版运行时可以依赖 `keel-api`；
- `keel-api` 不依赖任何运行时内部模块；
- 公开 SDK 不反向调用私有实现。

这种结构使公开仓库可以持续演进，同时不暴露核心实现细节。

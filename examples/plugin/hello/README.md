# hello 插件示例

一个最小插件 manifest 示例，展示如何声明能力与命令。

```text
hello/
├── manifest.toml
└── README.md
```

插件只通过公开 `keel-api` 的事件与权限类型与运行时交互，不接触内部实现。

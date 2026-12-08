# 公开 SDK

| crate | 用途 |
|---|---|
| [`keel-api`](keel-api/) | 稳定公开契约：事件、权限类型、端口 trait |
| [`keel-sdk`](keel-sdk/) | mock 实现与 demo runner，可独立编译运行 |

公开 SDK 不依赖内部实现；运行时实现可以依赖 `keel-api`，但反向依赖禁止。

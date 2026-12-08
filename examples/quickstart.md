# Quickstart

## 1. 安装

按 [README](../../README.md#安装) 安装。

## 2. 启动会话

```bash
cd your-project
keel
```

## 3. 试几个问题

```text
❯ 这个项目用什么语言？
❯ 帮我找到所有 TODO 注释
❯ 解释 src/main.rs 做了什么
```

## 4. 查看 trace

```bash
keel export --all -o keel-trace/
```

每行一个事件，可用 `jq` 过滤：

```bash
jq 'select(.event_type == "permission_decision")' keel-trace/*.jsonl
```

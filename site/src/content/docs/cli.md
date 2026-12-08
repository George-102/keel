---
title: CLI 参考
description: keel 命令行参数、子命令与退出行为。
---

## 用法

```text
keel [options] [command]
```

不带子命令时等价于 `keel chat`，进入交互会话。

## 子命令

| 命令 | 说明 |
| --- | --- |
| `keel` / `keel chat` | 启动交互会话 |
| `keel run -p "<prompt>"` | 非交互单轮执行 |
| `keel export <session> -o <path>` | 导出单个会话的 JSONL |
| `keel export --all -o <dir>` | 导出全部会话 |
| `keel doctor` | 检查环境：数据库、配置、模型连通性 |

## 全局选项

| 选项 | 说明 |
| --- | --- |
| `--version` | 打印版本 |
| `--resume` | 从最近检查点恢复会话 |
| `--help` | 帮助 |

## 退出与中断

| 操作 | 结果 |
| --- | --- |
| `Esc` / `Ctrl+C`（回答中） | 中断当前流，检查点已保存 |
| `Ctrl+C`（空闲） | 退出；未裁决的修改按默认处置（未拒绝即接受） |
| `Ctrl+D` | 退出会话 |

## 退出码

| 码 | 含义 |
| --- | --- |
| `0` | 正常结束 |
| `1` | 任务失败或被拒绝，且没有可交付结果 |
| `2` | 参数或配置错误 |

## 示例

```bash
# 交互
cd your-project && keel

# 单轮，适合脚本
keel run -p "列出 src 下最大的 5 个文件"

# 导出审计包
keel export --all -o backup/2026-12/
```

## 相关页面

- [交互与命令](/usage)
- [配置参考](/config-reference)
- [安装](/install)

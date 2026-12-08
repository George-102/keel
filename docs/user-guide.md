# 用户指南

## 安装

见根目录 [README.md](../README.md#安装)。

## 启动与常用命令

```bash
keel                       # 启动交互会话（chat 为兼容别名）
keel run -p "..."          # 非交互单轮，适合 CI/脚本
keel export <会话> -o out.jsonl
keel export --all -o backup/
keel --version
```

## 交互键位

- `Enter`：发送输入；多行输入时换行
- `Esc` / `Ctrl+C`：中断当前流式回答
- `Tab`：循环工作模式（请求批准 → 自动审批 → 完全访问）
- `/secure`、`/normal`：切换读取安全档
- 鼠标滚轮：滚动对话流；左键拖选复制

## 工作模式与读取安全档

| 模式 | 含义 |
|---|---|
| 请求批准（默认） | 目录外文件、联网、命令逐次询问 |
| 自动审批 | 审查 agent 判定，可疑升级人工 |
| 完全访问 | 目录外/联网/命令不询问，须显式开启并二次确认 |

读取安全档：

- `normal`：`.keelignore` 自定义条目不生效；内置隐私基线仍硬保护
- `secure`：`.keelignore` 命中路径读取需征询同意，仅本次有效

## 配置

用户配置：`~/.keel/config.toml`  
项目配置：`<project>/.keel/config.toml`

key 只存环境变量名，明文不进配置文件。

常用环境变量：

- `DATABASE_URL`：指向外部 PostgreSQL
- `KEEL_HOME`：覆盖数据根目录
- `NO_COLOR`：关闭颜色

## 数据

会话、消息、工具调用、trace 与权限裁决存在本机 PostgreSQL。未设置 `DATABASE_URL` 时使用内置库，数据目录默认 `~/.keel/pg/`。

keel 不上传会话或 trace；网络流量仅来自模型 API 调用。

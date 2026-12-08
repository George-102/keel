---
title: 配置
description: 用户级与项目级配置、key 的处理方式、环境变量。
---

keel 的配置分两层，项目级覆盖用户级。

## 两个位置

| 层级 | 路径 | 用途 |
| --- | --- | --- |
| 用户级 | `~/.keel/config.toml` | 个人偏好：默认 profile、审批档、语言 |
| 项目级 | `<project>/.keel/config.toml` | 仓库约定：项目专属 profile、模型、上下文预算 |

项目级配置通常进版本库，让团队用同一套模型与审批口径；用户级配置只影响你自己。

## 配置示例

```toml
# ~/.keel/config.toml
default_profile = "deepseek"

[agent]
approval_mode = "ask"        # ask | auto | full
context_keep_turns = 6

[model.deepseek]
provider = "openai_compat"
base_url = "https://api.deepseek.com/v1"
model = "deepseek-chat"
key_env = "KEEL_KEY_DEEPSEEK"
context_window = 65536
thinking = "off"
```

## key 怎么处理

配置文件里只出现**环境变量名**，不出现 key 明文：

```toml
key_env = "KEEL_KEY_DEEPSEEK"
```

真实值放在 shell 环境里。好处是配置文件可以放心提交、可以贴进工单，密钥留在系统的凭据管理里。

```bash
export KEEL_KEY_DEEPSEEK="sk-..."
```

## 会话内修改

`/settings` 打开设置面板，改动会回写到配置文件——配置文件始终是事实来源，不存在「只在内存里生效」的设置。

`/model` 只切换当前会话的 profile，不修改 `default_profile`。想让改动长期生效，用 `/settings`。

## 环境变量

| 变量 | 作用 |
| --- | --- |
| `DATABASE_URL` | 指向外部 PostgreSQL；未设置时用内置库 |
| `KEEL_HOME` | 覆盖数据根目录（默认 `~/.keel`） |
| `NO_COLOR` | 关闭颜色输出 |
| `KEEL_KEY_<PROFILE>` | 各 profile 的密钥值，名字由 `key_env` 指定 |

## 优先级

```text
项目级 .keel/config.toml
  └─ 覆盖 用户级 ~/.keel/config.toml
       └─ 覆盖 内置默认值
```

环境变量作用于运行期（密钥、数据库位置、数据根目录），不写回配置文件。

## 相关页面

- [配置参考](/config-reference)：全部字段
- [模型接入](/models)：provider 与 profile
- [工作模式与安全档](/modes)：`approval_mode` 的含义

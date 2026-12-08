# keel 文档站

公开文档与展示站，Astro + Starlight，视觉参考 Claude Code 文档（暗色、暖中性、clay 强调色）。

线上地址：<https://flow-locus.github.io/keel/>

## 本地开发

```bash
cd site
npm install      # 首次
npm run dev      # http://localhost:4321/keel/
```

```bash
npm run build    # 产物在 site/dist
npm run preview  # 预览构建产物
```

## 目录结构

```text
site/
├── astro.config.mjs        # 站点配置：base、侧边栏、主题组件、链接重写
├── package.json
├── public/
│   ├── favicon.svg
│   └── screenshots/        # TUI 截图（来自 keel-core/docs/ui）
└── src/
    ├── content.config.ts   # Starlight docs 集合
    ├── assets/logo.svg
    ├── components/
    │   ├── Hero.astro      # 首页 hero + 终端演示
    │   ├── SiteTitle.astro # 顶栏品牌
    │   ├── Footer.astro    # 默认页脚 + 站脚
    │   └── Shot.astro      # 截图组件（自动带 base 路径）
    ├── styles/custom.css   # 主题变量与落地页样式
    └── content/docs/       # 每页一个 md/mdx 文件
```

## 新增一页

1. 在 `src/content/docs/` 新建 `my-page.md`（需要 Starlight 组件时用 `.mdx` 并 import）。
2. 写入 frontmatter：

```yaml
---
title: 页面标题
description: 一句话摘要，用于 SEO 与搜索。
---
```

3. 在 `astro.config.mjs` 的 `sidebar` 里加一项 `{ label: '页面标题', slug: 'my-page' }`。

站内链接直接写 `/install` 这种根路径即可——`astro.config.mjs` 里的 `rehypeBaseLinks` 会自动补上 `/keel` 前缀。MDX 里的原生 JSX 锚点不受该插件影响，用页面里定义的 `L()` 辅助函数或 `import.meta.env.BASE_URL`。

## 部署

`.github/workflows/deploy-docs.yml`：push 到 `main` 且改动 `site/**` 时自动构建并发布到 GitHub Pages。

首次启用需要在仓库设置里做一步：**Settings → Pages → Build and deployment → Source 选 “GitHub Actions”**。之后推送即自动发布，无需手动操作。

## 换域名 / 换仓库名

`astro.config.mjs` 顶部三个常量：

| 常量 | 用途 |
| --- | --- |
| `SITE` | 站点源，用于 canonical、sitemap |
| `BASE` | 部署子路径；自定义域名时改成 `'/'` |
| `REPO` | GitHub 链接、编辑链接 |

改完 `BASE` 后无需改动任何页面内容——链接前缀由 `rehypeBaseLinks` 统一处理。

## 视觉约定

- 暗色为默认主题，浅色由 Starlight 主题切换支持；
- 颜色变量集中在 `src/styles/custom.css` 顶部（`--kk-*`），改一处即可换肤；
- 代码块使用 Starlight 默认的 Expressive Code，未额外配置；
- 落地页样式以 `.kk-` 前缀命名，避免污染文档页。

## 内容来源

页面内容基于 `keel-public/docs/` 与 `keel-core/docs/`（PRD、MVP、UI 说明）整理，按“面向外部读者”的视角重写，不包含内部实现细节。改动文档时建议两边同步：仓库内的 `docs/*.md` 给仓库读者，本站给外部访客。

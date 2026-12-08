// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

// GitHub Pages 项目站点：https://<user>.github.io/<repo>/
// 换成自定义域名时，把 site 改成域名、base 改成 '/'。
const SITE = 'https://flow-locus.github.io';
const BASE = '/keel';
const REPO = 'https://github.com/Flow-Locus/keel';

/**
 * 静态站点部署在 GitHub Pages 的子路径下（/keel）。
 * Astro 不会自动给 Markdown/MDX 里的绝对链接加 base，这里统一补上，
 * 这样内容里可以直接写 `/install` 这种站内路径。
 */
function rehypeBaseLinks() {
  return (tree) => {
    const walk = (node) => {
      if (node.type === 'element' && node.tagName === 'a') {
        const href = node.properties?.href;
        if (typeof href === 'string' && href.startsWith('/') && !href.startsWith('//')) {
          const already = href === BASE || href.startsWith(`${BASE}/`);
          if (!already) node.properties.href = `${BASE}${href}`;
        }
      }
      if (node.children) node.children.forEach(walk);
    };
    walk(tree);
  };
}

export default defineConfig({
  site: SITE,
  base: BASE,
  trailingSlash: 'ignore',
  markdown: {
    rehypePlugins: [rehypeBaseLinks],
  },
  integrations: [
    starlight({
      title: 'keel',
      description:
        'keel 是终端优先的编码 agent CLI：在本地终端理解代码库、回答问题、调用工具，并留下可审计的 trace。',
      logo: {
        src: './src/assets/logo.svg',
        alt: 'keel',
        replacesTitle: true,
      },
      favicon: '/favicon.svg',
      expressiveCode: {
        themes: ['vesper', 'github-light'],
        styleOverrides: {
          borderRadius: '10px',
          codeFontSize: '0.84rem',
        },
      },
      customCss: ['./src/styles/custom.css'],
      defaultLocale: 'root',
      locales: {
        root: { label: '简体中文', lang: 'zh-CN' },
      },
      social: [{ icon: 'github', label: 'GitHub', href: REPO }],
      editLink: {
        baseUrl: `${REPO}/edit/main/site/`,
      },
      lastUpdated: true,
      pagination: true,
      head: [
        { tag: 'meta', attrs: { property: 'og:type', content: 'website' } },
        { tag: 'meta', attrs: { name: 'theme-color', content: '#0e0d0b' } },
      ],
      components: {
        Hero: './src/components/Hero.astro',
        SiteTitle: './src/components/SiteTitle.astro',
        Footer: './src/components/Footer.astro',
      },
      sidebar: [
        {
          label: '开始使用',
          items: [
            { label: '概览', slug: 'overview' },
            { label: '快速开始', slug: 'quickstart' },
            { label: '安装', slug: 'install' },
          ],
        },
        {
          label: '核心概念',
          items: [
            { label: '工作原理', slug: 'how-it-works' },
            { label: '会话与上下文', slug: 'sessions' },
            { label: '工具与权限', slug: 'tools' },
          ],
        },
        {
          label: '使用指南',
          items: [
            { label: '交互与命令', slug: 'usage' },
            { label: '工作模式与安全档', slug: 'modes' },
            { label: '配置', slug: 'configuration' },
            { label: '模型接入', slug: 'models' },
          ],
        },
        {
          label: '安全与审计',
          items: [
            { label: '权限与审批', slug: 'security' },
            { label: '隐私保护', slug: 'privacy' },
            { label: 'trace 审计', slug: 'trace' },
          ],
        },
        {
          label: '扩展',
          items: [
            { label: '插件', slug: 'plugins' },
            { label: 'SDK 与公开 API', slug: 'sdk' },
            { label: '公开架构', slug: 'architecture' },
          ],
        },
        {
          label: '参考',
          items: [
            { label: 'CLI 参考', slug: 'cli' },
            { label: '配置参考', slug: 'config-reference' },
            { label: '事件参考', slug: 'events' },
          ],
        },
        {
          label: '更多',
          items: [
            { label: '路线图', slug: 'roadmap' },
            { label: '更新日志', slug: 'changelog' },
            { label: 'FAQ', slug: 'faq' },
          ],
        },
      ],
    }),
  ],
});

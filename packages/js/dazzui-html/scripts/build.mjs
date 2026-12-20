import {
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  writeFileSync,
} from 'node:fs'
import { resolve } from 'node:path'

import { compile, DRAWN_THEMES } from './compile.mjs'

const pkgRoot = resolve(import.meta.dirname, '..')
const distDir = resolve(pkgRoot, 'dist')
const examplesSrcDir = resolve(pkgRoot, 'examples')
const examplesDistDir = resolve(distDir, 'examples')
const skillRoot = resolve(pkgRoot, '..', '..', '..', 'skills', 'dazzui-html')
const skillAssetsDir = resolve(skillRoot, 'assets')
const skillRefsDir = resolve(skillRoot, 'references')

const CATEGORIES = [
  {
    id: 'cat-layout',
    title: '布局与排版（Layout & Prose）',
    slots: [
      'prose',
      'container',
      'stack',
      'row',
      'grid',
      'split-view',
      'surface',
      'separator',
    ],
  },
  {
    id: 'cat-controls',
    title: '表单与基础控件（Controls & Forms）',
    slots: [
      'button',
      'link',
      'button-group',
      'toggle-button',
      'segmented-control',
      'input',
      'textarea',
      'select',
      'checkbox',
      'checkbox-group',
      'radio-group',
      'switch',
      'slider',
      'search-field',
      'input-group',
      'form',
      'fieldset',
      'field',
      'label',
      'description',
      'field-error',
    ],
  },
  {
    id: 'cat-display',
    title: '数据展示（Data Display）',
    slots: [
      'card',
      'badge',
      'tag',
      'tag-group',
      'callout',
      'banner',
      'avatar',
      'avatar-group',
      'status-dot',
      'kbd',
      'code-block',
      'progress',
      'meter',
      'progress-circle',
      'spinner',
      'skeleton',
      'empty-state',
      'table',
      'table-content',
      'tree',
      'key-value',
      'check-list',
    ],
  },
  {
    id: 'cat-reports',
    title: '报告与文档（Reports & Documentation）',
    slots: [
      'cover',
      'page-header',
      'section',
      'section-header',
      'toc',
      'footnotes',
      'stat',
      'stat-group',
      'trend',
      'sparkline',
      'chart',
      'bar-chart',
      'line-chart',
      'donut-chart',
      'legend',
      'ranking',
      'comparison',
      'timeline',
      'steps',
    ],
  },
  {
    id: 'cat-desktop',
    title: '桌面应用壳与导航（Desktop Chrome & Navigation）',
    slots: [
      'window-frame',
      'titlebar',
      'traffic-lights',
      'app-shell',
      'activity-bar',
      'sidebar',
      'nav-group',
      'nav-item',
      'toolbar',
      'status-bar',
      'sticky-bar',
      'preferences',
      'preference-group',
      'preference-row',
      'breadcrumb',
      'pagination',
    ],
  },
  {
    id: 'cat-interactive',
    title: '零 JS 交互与浮层（Zero-JS Interactive & Overlays）',
    slots: [
      'tabs',
      'disclosure',
      'disclosure-group',
      'accordion',
      'popover',
      'dropdown',
      'modal',
      'alert-dialog',
      'drawer',
      'sheet',
      'toast',
      'tooltip',
      'close-button',
    ],
  },
]

const CAPABILITY_TINT = {
  static: 'neutral',
  native: 'success',
  partial: 'info',
  snapshot: 'warning',
}

function escapeHtml(text) {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

/**
 * Ensure every slot preview in showcase.html is self-contained, interactive,
 * and free of duplicate `id` / `name` collisions across the page.
 */
function renderSlotPreview(name, slot) {
  let html = slot.example

  // Prefix common IDs / radio group names so previews never collide.
  html = html
    .replace(
      /\b(id|for|commandfor|popovertarget|aria-describedby)="([^"]+)"/g,
      (_, attr, val) => `${attr}="sc-${name}-${val}"`
    )
    .replace(/\bname="([^"]+)"/g, (_, val) => `name="sc-${name}-${val}"`)

  // Dialogs and manual popovers without an inline trigger need a button to try them live.
  if (name === 'alert-dialog') {
    html =
      `<button type="button" data-variant="outlined" data-tint="danger" commandfor="sc-alert-dialog-alert-1" command="show-modal">Open Alert Dialog</button>` +
      html
  } else if (name === 'drawer') {
    html =
      `<button type="button" commandfor="sc-drawer-drw-1" command="show-modal">Open Drawer</button>` +
      html
  } else if (name === 'sheet') {
    html =
      `<button type="button" commandfor="sc-sheet-sheet-1" command="show-modal">Open Sheet</button>` +
      html
  } else if (name === 'toast') {
    html =
      `<button type="button" popovertarget="sc-toast-toast-1">Show Toast</button>` +
      html
  } else if (name === 'field-error') {
    html = `<div data-slot="field"><input type="text" value="invalid" aria-invalid="true" aria-label="Invalid sample" />${html}</div>`
  }

  return html
}

function buildShowcaseHtml(minCss, manifest, exampleFiles) {
  const allSlotNames = Object.keys(manifest.slots)
  const categorized = new Set(CATEGORIES.flatMap(cat => cat.slots))
  const uncategorized = allSlotNames.filter(name => !categorized.has(name))
  const groups =
    uncategorized.length > 0
      ? [
          ...CATEGORIES,
          { id: 'cat-other', title: '其他槽位', slots: uncategorized },
        ]
      : CATEGORIES

  const themeCards = DRAWN_THEMES.map(
    theme => `
      <section data-dazzui data-theme="${theme}" style="padding:1rem;border-radius:var(--radius-large);border:1px solid var(--color-border-strong)">
        <div data-slot="stack" data-gap="3">
          <div data-slot="row" data-justify="between">
            <strong>${theme}</strong>
            <span data-slot="badge" data-tint="primary">Theme</span>
          </div>
          <div data-slot="row" data-gap="2">
            <button type="button" data-variant="filled" data-tint="primary" data-size="small">Primary</button>
            <button type="button" data-variant="tinted" data-tint="success" data-size="small">Success</button>
            <button type="button" data-variant="outlined" data-size="small">Outlined</button>
            <input type="checkbox" data-slot="switch" role="switch" checked aria-label="${theme} switch" />
          </div>
          <aside data-slot="callout" data-tint="info" data-size="small">
            <div data-slot="callout-body">
              <strong data-slot="callout-title">Surface &amp; Contrast</strong>
              <p data-slot="callout-description">Compiled directly from ds + React CSS.</p>
            </div>
          </aside>
        </div>
      </section>`
  ).join('\n')

  const exampleLinks = exampleFiles
    .map(
      name =>
        `<a data-slot="button" data-variant="outlined" data-size="small" href="./examples/${name}">${name}</a>`
    )
    .join('\n                ')

  const categoryNav = groups
    .map(
      g =>
        `<a data-slot="button" data-variant="tinted" data-tint="primary" data-size="small" href="#${g.id}">${g.title.split('（')[0]} (${g.slots.length})</a>`
    )
    .join('\n              ')

  const catalogSections = groups
    .map(group => {
      const cards = group.slots
        .filter(name => manifest.slots[name])
        .map(name => {
          const slot = manifest.slots[name]
          const tint = CAPABILITY_TINT[slot.capability] ?? 'neutral'
          const preview = renderSlotPreview(name, slot)
          return `
            <article data-slot="card" id="slot-${name}" data-showcase-slot="${name}">
              <header data-slot="card-header">
                <div data-slot="row" data-justify="between" data-gap="2">
                  <h3 data-slot="card-title"><code>${name}</code></h3>
                  <span data-slot="badge" data-tint="${tint}" data-size="small">${slot.capability}</span>
                </div>
                <p data-slot="card-description">${escapeHtml(slot.behavior)}</p>
              </header>
              <div data-slot="card-content" style="padding:0.75rem;border-radius:var(--radius-medium);background:var(--color-surface-column);border:1px solid var(--color-border);overflow-x:auto">
                ${preview}
              </div>
              <details>
                <summary>查看 HTML</summary>
                <figure data-slot="code-block">
                  <pre tabindex="0"><code>${escapeHtml(slot.example)}</code></pre>
                </figure>
              </details>
            </article>`
        })
        .join('\n')

      return `
        <section id="${group.id}" data-slot="section">
          <header data-slot="section-header">
            <h2>${group.title}</h2>
            <p>${group.slots.length} 个组件槽位</p>
          </header>
          <div data-slot="grid" data-columns="2" data-gap="4">
            ${cards}
          </div>
        </section>`
    })
    .join('\n')

  return `<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>DazzUI HTML Showcase — 全部 ${allSlotNames.length} 个组件与六套主题</title>
    <style>${minCss}
      body { margin: 0; background: #ffffff; }
      .showcase-grid {
        max-width: 72rem;
        margin: 0 auto;
        padding: 0 1.5rem 2rem;
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(19rem, 1fr));
        gap: 1rem;
      }
    </style>
  </head>
  <body>
    <div data-dazzui data-theme="cobalt-light">
      <main data-slot="container" style="padding-bottom:1.5rem">
        <div data-slot="stack" data-gap="6">
          <header data-slot="cover">
            <div data-slot="cover-content">
              <span data-slot="badge" data-tint="primary">Zero JS · Offline Single File · ${allSlotNames.length} Slots</span>
              <h1>DazzUI HTML Showcase</h1>
              <p>
                完整展示六套 DazzUI 手绘主题（12 个明暗主题）与全部
                <strong>${allSlotNames.length}</strong> 个语义化 HTML 组件槽位，零 JavaScript 运行时依赖。
              </p>
              <div data-slot="row" data-gap="2">
                ${exampleLinks}
              </div>
            </div>
          </header>

          <header data-slot="section-header">
            <h2>1. 六套手绘主题矩阵（12 明暗主题并列隔离）</h2>
            <p>每个卡片都是独立的非嵌套 <code>[data-dazzui][data-theme]</code> 作用域</p>
          </header>
        </div>
      </main>
    </div>

    <div class="showcase-grid">
      ${themeCards}
    </div>

    <div data-dazzui data-theme="cobalt-light">
      <main data-slot="container" style="padding-top:1rem">
        <div data-slot="stack" data-gap="8">
          <section data-slot="section">
            <header data-slot="section-header">
              <h2>2. 控件配方与状态机（来自 ds control.css + React button.css）</h2>
              <p>5 种 variant × 6 种 tint × 3 种尺寸，原生 hover / active / disabled</p>
            </header>
            <div data-slot="card">
              <div data-slot="stack" data-gap="3">
                <div data-slot="row" data-gap="2">
                  <button type="button" data-variant="filled" data-tint="primary">Filled Primary</button>
                  <button type="button" data-variant="filled" data-tint="neutral">Filled Neutral</button>
                  <button type="button" data-variant="filled" data-tint="info">Filled Info</button>
                  <button type="button" data-variant="filled" data-tint="success">Filled Success</button>
                  <button type="button" data-variant="filled" data-tint="warning">Filled Warning</button>
                  <button type="button" data-variant="filled" data-tint="danger">Filled Danger</button>
                </div>
                <div data-slot="row" data-gap="2">
                  <button type="button" data-variant="tinted" data-tint="primary">Tinted Primary</button>
                  <button type="button" data-variant="tinted" data-tint="success">Tinted Success</button>
                  <button type="button" data-variant="tinted" data-tint="warning">Tinted Warning</button>
                  <button type="button" data-variant="tinted" data-tint="danger">Tinted Danger</button>
                  <button type="button" data-variant="outlined">Outlined Default</button>
                  <button type="button" data-variant="plain" data-tint="primary">Plain</button>
                  <button type="button" data-variant="normal">Normal</button>
                  <button type="button" disabled>Disabled</button>
                </div>
                <div data-slot="row" data-gap="2">
                  <button type="button" data-variant="filled" data-tint="primary" data-size="small">Small</button>
                  <button type="button" data-variant="filled" data-tint="primary">Medium</button>
                  <button type="button" data-variant="filled" data-tint="primary" data-size="large">Large</button>
                  <span data-slot="badge" data-tint="primary">Primary</span>
                  <span data-slot="badge" data-tint="success">Passing</span>
                  <span data-slot="badge" data-tint="warning">Warning</span>
                  <span data-slot="badge" data-tint="danger" data-variant="filled">Error</span>
                  <span data-slot="spinner" role="status" aria-label="Loading"></span>
                </div>
              </div>
            </div>
          </section>

          <section data-slot="section">
            <header data-slot="section-header">
              <h2>3. 全部组件目录（共 ${allSlotNames.length} 个槽位）</h2>
              <p>按分类快速跳转，每个组件均含实时可交互预览与 HTML 源码</p>
            </header>
            <nav data-slot="row" data-gap="2" aria-label="组件分类导航">
              ${categoryNav}
            </nav>
          </section>

          ${catalogSections}
        </div>
      </main>
    </div>
  </body>
</html>
`
}

const { css, min, manifest, components } = compile()

mkdirSync(examplesDistDir, { recursive: true })
writeFileSync(resolve(distDir, 'dazzui-html.css'), css)
writeFileSync(resolve(distDir, 'dazzui-html.min.css'), min)
writeFileSync(
  resolve(distDir, 'manifest.json'),
  JSON.stringify(manifest, null, 2) + '\n'
)
writeFileSync(
  resolve(distDir, 'components.json'),
  JSON.stringify(components, null, 2) + '\n'
)

const exampleFiles = existsSync(examplesSrcDir)
  ? readdirSync(examplesSrcDir)
      .filter(name => name.endsWith('.html'))
      .sort()
  : []

for (const name of exampleFiles) {
  const html = readFileSync(resolve(examplesSrcDir, name), 'utf8')
  writeFileSync(
    resolve(examplesDistDir, name),
    html.replace('href="../dist/dazzui-html.css"', 'href="../dazzui-html.css"')
  )
}

// Standalone offline single-file showcase displaying all themes & all slots.
writeFileSync(
  resolve(pkgRoot, 'showcase.html'),
  buildShowcaseHtml(min, manifest, exampleFiles)
)

// Keep the standalone skill bundle in sync with dist/.
mkdirSync(skillAssetsDir, { recursive: true })
mkdirSync(skillRefsDir, { recursive: true })
writeFileSync(resolve(skillAssetsDir, 'dazzui-html.css'), css)
writeFileSync(resolve(skillAssetsDir, 'dazzui-html.min.css'), min)
writeFileSync(
  resolve(skillRefsDir, 'manifest.json'),
  JSON.stringify(manifest, null, 2) + '\n'
)
writeFileSync(
  resolve(skillRefsDir, 'components.json'),
  JSON.stringify(components, null, 2) + '\n'
)
for (const name of exampleFiles) {
  const html = readFileSync(resolve(examplesSrcDir, name), 'utf8')
  writeFileSync(
    resolve(skillAssetsDir, name),
    html.replace('href="../dist/dazzui-html.css"', 'href="./dazzui-html.css"')
  )
}

const kb = n => `${(Buffer.byteLength(n, 'utf8') / 1024).toFixed(1)} KB`
console.log(
  `✔  dazzui-html built (${Object.keys(manifest.slots).length} slots, ${exampleFiles.length} examples + showcase.html)`
)
console.log(`   dazzui-html.css     ${kb(css)}`)
console.log(`   dazzui-html.min.css ${kb(min)}`)

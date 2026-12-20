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

function buildShowcaseHtml(minCss, exampleFiles) {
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
    .join('\n            ')

  return `<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>DazzUI HTML Showcase — Six Drawn Themes &amp; Components</title>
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
              <span data-slot="badge" data-tint="primary">Zero JS · Offline Single File</span>
              <h1>DazzUI HTML Showcase</h1>
              <p>
                六套 DazzUI 手绘主题（共 12 个明暗主题）与共有组件均直接由
                <code>ds</code> 与 React 组件 CSS 编译而成，零 JavaScript 运行时依赖。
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
            <h2>3. 桌面应用窗口原型</h2>
            <p>零 JS Tabs、Segmented Control、Toolbar 与原生弹窗</p>
          </header>
          <section data-slot="window-frame">
            <header data-slot="titlebar">
              <span data-slot="traffic-lights" aria-hidden="true"><i></i><i></i><i></i></span>
              <strong>DazzUI Inspector</strong>
              <span style="margin-inline-start:auto" data-slot="row" data-gap="2">
                <button type="button" data-size="small" popovertarget="sc-menu" style="anchor-name:--sc-menu">菜单 ▾</button>
                <button type="button" data-size="small" data-variant="filled" data-tint="primary" commandfor="sc-dialog" command="show-modal">打开弹窗</button>
              </span>
            </header>
            <div data-slot="app-shell" style="min-height:18rem">
              <aside data-slot="sidebar">
                <div data-slot="nav-group">
                  <h3>工作区</h3>
                  <a data-slot="nav-item" href="#overview" aria-current="page">概览</a>
                  <a data-slot="nav-item" href="#tokens">主题变量</a>
                  <a data-slot="nav-item" href="#reports">视觉报告</a>
                </div>
              </aside>
              <main data-slot="stack" data-gap="4">
                <div data-slot="tabs">
                  <label><input type="radio" name="sc-tabs" checked />指标快照</label>
                  <section>
                    <div data-slot="stat-group">
                      <article data-slot="stat"><span>绘制主题</span><strong>12</strong><small data-slot="trend" data-direction="flat">6 族 × 明暗</small></article>
                      <article data-slot="stat"><span>运行时 JS</span><strong>0 KB</strong><small data-slot="trend" data-direction="down" data-tint="success">纯静态可离线</small></article>
                      <article data-slot="stat"><span>对比度校验</span><strong>100%</strong><small data-slot="trend" data-direction="up" data-tint="success">WCAG AA</small></article>
                    </div>
                  </section>
                  <label><input type="radio" name="sc-tabs" />原生表单</label>
                  <section>
                    <form data-slot="preferences">
                      <section data-slot="preference-group">
                        <h3>导出设置</h3>
                        <div data-slot="preference-row">
                          <div><strong>内联样式表</strong><small>生成可离线打开的单文件 HTML。</small></div>
                          <input type="checkbox" data-slot="switch" role="switch" checked aria-label="内联样式表" />
                        </div>
                        <div data-slot="preference-row">
                          <div><strong>默认主题</strong><small>选择文档初始外观。</small></div>
                          <select aria-label="默认主题"><option>cobalt-light</option><option>nocturne-dark</option><option>bright-light</option></select>
                        </div>
                      </section>
                    </form>
                  </section>
                </div>
              </main>
            </div>
            <footer data-slot="status-bar">
              <span><span data-slot="status-dot" data-tint="success" aria-hidden="true"></span>零 JS 就绪</span>
              <span>Cobalt Light · UTF-8</span>
            </footer>
          </section>
        </section>
      </div>
    </main>

    <nav id="sc-menu" popover data-slot="dropdown" data-anchored="true" style="position-anchor:--sc-menu">
      <a href="./examples/desktop-app.html">桌面原型示例</a>
      <a href="./examples/business.html">经营月报示例</a>
      <a href="./examples/retrospective.html">版本复盘示例</a>
      <a href="./examples/overlays.html">零 JS 浮层示例</a>
    </nav>

    <dialog id="sc-dialog" data-slot="modal" aria-labelledby="sc-dialog-title">
      <header>
        <h2 id="sc-dialog-title">原生零 JS 弹窗</h2>
        <button type="button" data-slot="close-button" commandfor="sc-dialog" command="close" aria-label="关闭">×</button>
      </header>
      <div data-slot="modal-body">
        <p>此弹窗完全由 HTML <code>commandfor</code> / <code>command</code> 驱动，禁用脚本依然正常开关。</p>
      </div>
      <footer>
        <button type="button" commandfor="sc-dialog" command="close">取消</button>
        <button type="button" data-variant="filled" data-tint="primary" commandfor="sc-dialog" command="close">知道了</button>
      </footer>
    </dialog>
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

// Standalone offline single-file showcase for quick visual inspection.
writeFileSync(
  resolve(pkgRoot, 'showcase.html'),
  buildShowcaseHtml(min, exampleFiles)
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

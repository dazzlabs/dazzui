import { readFileSync } from 'node:fs'

import { DRAWN_THEMES } from './compile.mjs'

const CATEGORIES = [
  {
    id: 'cat-controls',
    title: '表单与基础控件',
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
    title: '数据展示',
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
    title: '报告与文档',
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
    id: 'cat-layout',
    title: '布局与排版',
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
    id: 'cat-desktop',
    title: '桌面与导航',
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
    title: '交互与浮层',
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

function escapeHtml(text) {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

// Supply context for fragments that would otherwise point outside the page.
const samples = {
  form: '<form data-slot="form"><div data-slot="field"><label for="n">名称</label><input id="n" type="text" value="DazzUI" required><small data-slot="field-error">请填写名称</small></div><button type="submit" hidden disabled></button><button type="reset">重置</button></form>',
  link: '<a href="#themes">查看主题对比</a>',
  label:
    '<label data-slot="label" for="title">标题</label><input type="text" id="title">',
  tree: '<ul data-slot="tree"><li><details open><summary>表单控件</summary><ul><li><a href="#slot-button">Button</a></li><li><a href="#slot-input">Input</a></li></ul></details></li></ul>',
  toc: '<nav data-slot="toc" aria-label="目录"><h2>目录</h2><ol><li><a href="#overview">组件精选</a></li><li><a href="#themes">主题对比</a></li></ol></nav>',
  footnotes:
    '<section data-slot="footnotes"><ol><li>图表使用示例数据。<a href="#overview">返回图表 ↑</a></li></ol></section>',
  chart:
    '<figure data-slot="chart"><figcaption>示例分布</figcaption><svg viewBox="0 0 300 24" role="img" aria-label="完成 70%，未完成 30%"><rect width="300" height="24" fill="var(--color-surface-inset)"/><rect width="210" height="24" fill="var(--color-primary-500)"/></svg></figure>',
  'activity-bar':
    '<nav data-slot="activity-bar" aria-label="视图"><a href="#slot-form" aria-label="表单">F</a><a href="#slot-table" aria-label="表格">T</a></nav>',
  sidebar:
    '<aside data-slot="sidebar"><div data-slot="nav-group"><h3>组件</h3><a data-slot="nav-item" href="#slot-sidebar" aria-current="page">侧栏</a><a data-slot="nav-item" href="#slot-toolbar">工具栏</a></div></aside>',
  'nav-group':
    '<div data-slot="nav-group"><h3>布局</h3><a data-slot="nav-item" href="#slot-grid">网格</a></div>',
  'nav-item':
    '<a data-slot="nav-item" href="#slot-nav-item" aria-current="page">导航项</a>',
  breadcrumb:
    '<nav data-slot="breadcrumb" aria-label="位置"><ol><li><a href="#catalog">组件目录</a></li><li aria-current="page">面包屑</li></ol></nav>',
  pagination:
    '<nav data-slot="pagination" aria-label="分页"><ol><li><a href="#slot-pagination" aria-current="page">1</a></li><li><a href="#slot-tabs">2</a></li></ol></nav>',
  dropdown:
    '<button type="button" popovertarget="menu">菜单</button><nav id="menu" popover data-slot="dropdown"><a href="#overview">组件精选</a><a href="#themes">主题对比</a><hr><button type="button" popovertarget="menu" popovertargetaction="hide">关闭</button></nav>',
}

function buttonPreview(attributes) {
  const buttons = (attr, selected = '') => {
    const items = attributes[attr].map(
      value =>
        `<button type="button" ${attr}="${value}" ${selected}>${value}</button>`
    )
    return `<div data-slot="row" data-gap="2">${items.join('\n')}</div>`
  }
  return `<div data-slot="stack">
    ${buttons('data-variant', 'data-tint="primary"')}
    ${buttons('data-tint', 'data-variant="filled"')}
    ${buttons('data-size')}
    <button type="button" disabled>Disabled</button>
  </div>`
}

function renderSlotPreview(name, slot) {
  if (name === 'button') return buttonPreview(slot.attributes)
  let html = samples[name] ?? slot.example
  // The showcase already has a main landmark. Keep nested examples local.
  html = html.replace(/<(\/?)main\b/g, '<$1div')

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

const exampleNames = {
  article: '技术文档',
  business: '经营月报',
  'desktop-app': '桌面应用',
  embedded: '嵌入式组件',
  overlays: '浮层交互',
  preferences: '偏好设置',
  report: '设计报告',
  retrospective: '版本复盘',
}

const paths = {
  down: 'M5 8l5 5 5-5',
  arrow: 'M10 3v14m-6-6 6 6 6-6',
  code: 'M6 5l-5 5 5 5m8-10 5 5-5 5M12 3 8 17',
  star: 'M10 2l2.5 5.2 5.7.8-4.1 4 .9 5.7-5-2.7-5 2.7.9-5.7-4.1-4 5.7-.8Z',
  modal: 'M4 3h12q2 0 2 2v10q0 2-2 2H4q-2 0-2-2V5q0-2 2-2ZM2 7h16',
  drawer: 'M4 3h12q2 0 2 2v10q0 2-2 2H4q-2 0-2-2V5q0-2 2-2Zm8 0v14',
  toast: 'M4 14h12l-1.5-3V8a4.5 4.5 0 0 0-9 0v3ZM8 17q2 2 4 0',
  check: 'M3 10l5 5 9-10',
}

function icon(name) {
  return `<svg width="16" height="16" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${paths[name]}"/></svg>`
}

function featuredChart() {
  const visits = [980, 1580, 1290, 2240, 1830, 2190, 2730]
  const total = visits.reduce((sum, value) => sum + value, 0)
  const points = visits.map((value, i) => [18 + i * 48, (3000 - value) / 25])
  const bars = points
    .map(
      ([x, y], i) =>
        `<rect x="${x - 13}" y="${y}" width="26" height="${visits[i] / 25}" rx="4"><title>${visits[i]}</title></rect>`
    )
    .join('')
  return `<figure class="plot" data-slot="chart">
    <figcaption>数据图表</figcaption>
    <fieldset data-slot="segmented-control">
      <legend>图表类型</legend>
      <label><input type="radio" name="plot" checked>折线</label>
      <label><input type="radio" name="plot" id="bars">柱状</label>
    </fieldset>
    <div class="metric">
      <small>本周访问量 · 示例数据</small>
      <strong>${total.toLocaleString('en-US')}</strong>
    </div>
    <svg viewBox="0 0 324 146" role="img" aria-label="周一至周日访问量分别为 ${visits.join('、')}">
      <defs><linearGradient id="area" x2="0" y2="1">
        <stop stop-color="currentColor" stop-opacity=".26"/>
        <stop offset="1" stop-color="currentColor" stop-opacity=".02"/>
      </linearGradient></defs>
      <path d="M0 0h324M0 40h324M0 80h324M0 120h324" stroke="var(--color-border-strong)" stroke-dasharray="3 4"/>
      <g class="lines">
        <polygon points="18,120 ${points.join(' ')} 306,120" fill="url(#area)"/>
        <polyline points="${points.join(' ')}" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linejoin="round"/>
        ${points.map(([x, y], i) => `<circle cx="${x}" cy="${y}" r="3.6" fill="var(--color-surface)" stroke="currentColor" stroke-width="2"><title>${visits[i]}</title></circle>`).join('')}
      </g>
      <g class="bars" fill="currentColor">${bars}</g>
      ${points.map(([x], i) => `<text x="${x}" y="142" text-anchor="middle" fill="var(--color-content-muted)" font-size="11">周${'一二三四五六日'[i]}</text>`).join('')}
    </svg>
  </figure>`
}

function highlights() {
  return `<div class="showroom">
    <section class="actions">
      <h2>按钮与状态</h2>
      <div data-slot="row" data-gap="2">
        <button type="button" data-variant="filled" data-tint="primary" popovertarget="markup">${icon('code')}源码</button>
        <label data-slot="toggle-button"><input type="checkbox">${icon('star')}收藏</label>
        <button type="button" data-variant="plain" popovertarget="options">更多${icon('down')}</button>
        <div data-slot="popover" data-anchored="true" popover id="markup">
          <figure data-slot="code-block">
            <figcaption>主按钮</figcaption>
            <pre tabindex="0"><code>&lt;button type="button"
  data-variant="filled"
  data-tint="primary"&gt;
  确认
&lt;/button&gt;</code></pre>
          </figure>
        </div>
        <div data-slot="popover" data-anchored="true" popover id="options">
          <label data-slot="field"><input type="checkbox" id="icons" checked>显示图标</label>
          <label data-slot="field"><input type="checkbox" id="badges" checked>显示状态</label>
        </div>
      </div>
      <div data-slot="row" data-gap="2">
        <span data-slot="badge" data-tint="success">已完成</span>
        <span data-slot="badge" data-tint="primary">进行中</span>
        <span data-slot="badge" data-tint="warning">待确认</span>
        <span data-slot="badge" data-tint="danger">失败</span>
      </div>
    </section>
    <form class="inputs" data-slot="form">
      <button type="submit" disabled hidden></button>
      <div data-slot="row" data-justify="between">
        <h2>表单控件</h2>
        <button type="reset" data-size="small" data-variant="plain" data-tint="primary">重置</button>
      </div>
      <div data-slot="field">
        <label data-slot="label" for="display-name">显示名称</label>
        <input id="display-name" type="text" value="DazzUI" placeholder="输入名称">
      </div>
      <div data-slot="field">
        <label data-slot="label" for="density">布局密度</label>
        <select id="density"><option>舒适</option><option>紧凑</option><option>宽松</option></select>
      </div>
      <label class="pair">显示辅助说明<input type="checkbox" data-slot="switch" role="switch" checked></label>
      <small data-slot="description">点击重置可恢复表单默认值。</small>
    </form>
    ${featuredChart()}
    <section class="overlays">
      <h2>浮层与反馈</h2>
      <div data-slot="row" data-gap="2">
        <button type="button" data-variant="outlined" commandfor="modal" command="show-modal">${icon('modal')}对话框</button>
        <button type="button" data-variant="outlined" commandfor="drawer" command="show-modal">${icon('drawer')}抽屉</button>
        <button type="button" data-variant="outlined" popovertarget="toast">${icon('toast')}通知</button>
      </div>
      <dialog data-slot="modal" id="modal" aria-labelledby="modal-title">
        <header><h2 id="modal-title">键盘操作</h2></header>
        <div data-slot="modal-body">按 <kbd>Tab</kbd> 移动焦点，按 <kbd>Esc</kbd> 关闭对话框。</div>
        <footer>
          <button type="button" data-variant="filled" data-tint="primary" commandfor="modal" command="close">知道了</button>
        </footer>
      </dialog>
      <dialog data-slot="drawer" id="drawer" aria-labelledby="drawer-title">
        <header><h2 id="drawer-title">抽屉</h2><button type="button" data-slot="close-button" aria-label="关闭" commandfor="drawer" command="close">×</button></header>
        <div data-slot="modal-body">
          <p>按 Esc 或点击关闭按钮返回页面。</p>
          <details><summary>查看打开方式</summary><code>commandfor="drawer" command="show-modal"</code></details>
        </div>
      </dialog>
      <div id="toast" data-slot="toast" popover="manual" role="status">
        ${icon('check')}通知已送达
        <button type="button" data-slot="close-button" popovertarget="toast" popovertargetaction="hide" aria-label="关闭通知">×</button>
      </div>
    </section>
  </div>`
}

function themeComparison() {
  const families = [...new Set(DRAWN_THEMES.map(theme => theme.split('-')[0]))]
  return families
    .map(family => {
      const title = family[0].toUpperCase() + family.slice(1)
      const samples = ['light', 'dark']
        .map(mode => {
          const theme = family + '-' + mode
          const label = title + (mode === 'light' ? ' 浅色' : ' 深色')
          return `<div data-dazzui data-theme="${theme}" class="sample" role="group" aria-label="${label}">
        <strong aria-hidden="true">Aa</strong>
        <input type="checkbox" data-slot="switch" role="switch" checked aria-label="${label}开关">
        <button type="button" data-variant="filled" data-tint="primary" data-size="small" popovertarget="${theme}" aria-label="预览 ${label}">预览</button>
        <div id="${theme}" data-slot="popover" popover>
          <div data-slot="stack">
            <div data-slot="row" data-justify="between">
              <strong>${label}</strong>
              <button type="button" data-slot="close-button" popovertarget="${theme}" aria-label="关闭">×</button>
            </div>
            <code>data-theme="${theme}"</code>
            <input type="text" value="DazzUI HTML" aria-label="示例文本">
            <div data-slot="row">
              <span data-slot="badge" data-tint="primary">默认</span>
              <span data-slot="badge" data-tint="success">完成</span>
              <span data-slot="badge" data-tint="warning">提醒</span>
              <span data-slot="badge" data-tint="danger">错误</span>
            </div>
          </div>
        </div>
      </div>`
        })
        .join('')
      return `<div class="family"><h3 data-dazzui data-theme="cobalt-light">${title}</h3>${samples}</div>`
    })
    .join('\n')
}

function catalog(slots) {
  const categorized = new Set(CATEGORIES.flatMap(group => group.slots))
  const other = Object.keys(slots).filter(name => !categorized.has(name))
  const groups = [
    ...CATEGORIES,
    { id: 'cat-other', title: '其他', slots: other },
  ]
  return groups
    .map(group => {
      const names = group.slots.filter(name => slots[name])
      if (!names.length) return ''
      const items = names
        .map(name => {
          const slot = slots[name]
          const preview = renderSlotPreview(name, slot)
          return `<article data-showcase-slot="${name}" id="slot-${name}">
        <h3><a href="#slot-${name}">${name}</a></h3>
        <div class="preview">${preview}</div>
        <details class="source">
          <summary aria-label="查看 ${name} 的 HTML">HTML ${icon('down')}</summary>
          <p>${slot.capability} · ${escapeHtml(slot.behavior)}</p>
          <figure data-slot="code-block"><pre tabindex="0"><code>${escapeHtml(preview)}</code></pre></figure>
        </details>
      </article>`
        })
        .join('\n')
      return `<details class="category" id="${group.id}">
      <summary>${group.title} <small>${names.length}</small>${icon('down')}</summary>
      ${items}
    </details>`
    })
    .join('\n')
}

export function buildShowcaseHtml(minCss, manifest, exampleFiles) {
  const css = readFileSync(new URL('./showcase.css', import.meta.url), 'utf8')
  const count = Object.keys(manifest.slots).length
  const examples = exampleFiles
    .map(
      file =>
        `<a href="./examples/${file}">${exampleNames[file.slice(0, -5)] ?? escapeHtml(file)}</a>`
    )
    .join('\n')
  return `<!doctype html>
<!-- Generated by scripts/showcase.mjs and scripts/showcase.css. Run pnpm html:build to regenerate. -->
<html lang="zh-CN">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>DazzUI HTML · 组件与主题</title>
    <style>${minCss}</style>
    <style>${css}</style>
  </head>
  <body id="top">
    <header data-dazzui data-theme="cobalt-light" class="masthead">
      <nav class="wrap" aria-label="页面导航">
        <a class="brand" href="#top">
          <svg width="26" height="26" viewBox="0 0 26 26" fill="currentColor" aria-hidden="true">
            <path d="M2 2h10a11 11 0 1 1 0 22H2l5-7h5a4 4 0 1 0 0-8H7Z"/>
            <path d="M2 6v14l5-7Z"/>
          </svg>
          DazzUI <span>HTML</span>
        </a>
        <a href="#overview">精选</a>
        <a href="#themes">主题对比</a>
        <a href="#catalog">组件目录</a>
        <button type="button" data-variant="outlined" popovertarget="examples">示例页面${icon('down')}</button>
        <div id="examples" popover data-slot="dropdown" data-anchored="true">${examples}</div>
      </nav>
    </header>
    <main class="wrap">
      <section id="overview" data-dazzui data-theme="cobalt-light">
        <header class="intro">
          <div>
            <h1>组件精选</h1>
            <p>原生 HTML 与 CSS，无需 JavaScript 即可交互。</p>
          </div>
          <a href="#catalog">浏览全部 ${count} 个组件 ${icon('arrow')}</a>
        </header>
        ${highlights()}
      </section>
      <section id="themes" aria-labelledby="themes-title">
        <h2 data-dazzui data-theme="cobalt-light" id="themes-title" class="section-title">主题对比</h2>
        <div class="families">${themeComparison()}</div>
      </section>
      <section id="catalog" data-dazzui data-theme="cobalt-light">
        <h2 class="section-title">组件目录 <small>${count}</small></h2>
        ${catalog(manifest.slots)}
      </section>
    </main>
    <footer class="wrap" data-dazzui data-theme="cobalt-light">
      <code>@dazzlabs/dazzui-html</code>
      <a href="#top">返回顶部 ↑</a>
    </footer>
  </body>
</html>
`
}

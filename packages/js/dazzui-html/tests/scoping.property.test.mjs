import assert from 'node:assert/strict'
import { existsSync } from 'node:fs'
import { createRequire } from 'node:module'
import { resolve } from 'node:path'
import test from 'node:test'

import postcss from 'postcss'

import {
  compile,
  DRAWN_THEMES,
  IGNORE,
  ROOT,
  SCOPE,
} from '../scripts/compile.mjs'

const requireFromExample = createRequire(
  resolve(import.meta.dirname, '..', '..', 'dazzui', 'example', 'package.json')
)

function resolveChromiumExecutable() {
  if (process.env.DAZZUI_CHROMIUM_EXECUTABLE) {
    return process.env.DAZZUI_CHROMIUM_EXECUTABLE
  }
  const candidates = [
    'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
    'C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/usr/bin/chromium',
    '/usr/bin/chromium-browser',
    '/usr/bin/google-chrome',
  ]
  for (const candidate of candidates) {
    if (existsSync(candidate)) return candidate
  }
  return undefined
}

async function launchBrowser() {
  let playwright
  try {
    playwright = requireFromExample('playwright')
  } catch {
    return null
  }
  const defaultPath = playwright.chromium.executablePath()
  const executablePath =
    process.env.DAZZUI_CHROMIUM_EXECUTABLE ||
    (existsSync(defaultPath) ? undefined : resolveChromiumExecutable())
  if (!executablePath && !existsSync(defaultPath)) return null
  return playwright.chromium.launch({ executablePath })
}

function mulberry32(seed) {
  let a = seed >>> 0
  return () => {
    a = (a + 0x6d2b79f5) >>> 0
    let t = Math.imul(a ^ (a >>> 15), 1 | a)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

function insideAtRule(node, predicate) {
  let cur = node.parent
  while (cur) {
    if (cur.type === 'atrule' && predicate(cur)) return true
    cur = cur.parent
  }
  return false
}

test('BP3 AST invariant: every rule is host-scoped or inside @scope without :not() suffixes or dark leaks', () => {
  const { css, min } = compile()

  for (const [label, source] of [
    ['readable', css],
    ['minified', min],
  ]) {
    assert.equal(/:root\b/.test(source), false, `${label}: no :root`)
    assert.equal(/:host\b/.test(source), false, `${label}: no unexpanded :host`)
    assert.equal(/:slot\(/.test(source), false, `${label}: no unexpanded :slot`)
    assert.equal(
      /:content\b/.test(source),
      false,
      `${label}: no unexpanded :content`
    )
    assert.equal(
      source.includes(`:not(${IGNORE}, ${IGNORE} *)`),
      false,
      `${label}: no Bloom-filter-defeating :not(${IGNORE}, ${IGNORE} *) suffix`
    )

    const root = postcss.parse(source)
    let scopeRuleCount = 0
    let scopedNestedCount = 0

    root.walkAtRules('scope', atRule => {
      scopeRuleCount++
      assert.ok(
        atRule.params.includes(ROOT) && atRule.params.includes(IGNORE),
        `${label}: @scope must target ${ROOT} and limit at ${IGNORE}, got: ${atRule.params}`
      )
    })
    assert.ok(scopeRuleCount >= 1, `${label}: expected at least one @scope`)

    root.walkRules(rule => {
      if (insideAtRule(rule, ar => ar.name.endsWith('keyframes'))) return
      const inScope = insideAtRule(rule, ar => ar.name === 'scope')
      if (inScope) {
        scopedNestedCount++
        assert.equal(
          /\[data-theme\$=['"]-dark['"]\]/.test(rule.selector),
          false,
          `${label}: no D12 [data-theme$='-dark'] component leak selector inside @scope, got: ${rule.selector}`
        )
        return
      }
      for (const sel of rule.selectors) {
        assert.ok(
          sel.trim().startsWith(ROOT),
          `${label}: top-level selector outside @scope must start with ${ROOT}, got: ${sel}`
        )
        if (/\[data-theme\$=['"]-dark['"]\]/.test(sel)) {
          assert.ok(
            sel.includes('data-theme-variant'),
            `${label}: top-level [data-theme$='-dark'] selector must be scoped to a theme variant, got: ${sel}`
          )
          rule.walkDecls(decl => {
            assert.ok(
              decl.prop.startsWith('--') || decl.prop === 'color-scheme',
              `${label}: theme variant dark token rule must only declare custom properties or color-scheme, got: ${decl.prop}`
            )
          })
        }
      }
    })
    assert.ok(
      scopedNestedCount > 100,
      `${label}: expected component rules inside @scope (${SCOPE})`
    )
  }
})

test('BP3 var(--*) closure: every custom property reference without fallback is declared', () => {
  const { css } = compile()
  const root = postcss.parse(css)
  const declared = new Set()
  const missing = new Set()

  root.walkDecls(decl => {
    if (decl.prop.startsWith('--')) declared.add(decl.prop)
  })

  const varRef = /var\(\s*(--[a-z0-9-]+)\s*([,)])/gi
  root.walkDecls(decl => {
    varRef.lastIndex = 0
    let match
    while ((match = varRef.exec(decl.value)) !== null) {
      if (match[2] === ')' && !declared.has(match[1])) {
        missing.add(`${match[1]} (in ${decl.prop})`)
      }
    }
  })

  assert.deepEqual([...missing], [], 'Unresolved CSS custom properties')
})

test('BP3 browser isolation: nested light/dark themes, [data-dazzui-ignore], and D4 WCAG AA contrast', async t => {
  const browser = await launchBrowser()
  if (!browser) {
    t.skip('No Chromium executable available')
    return
  }
  t.after(() => browser.close())

  const { min } = compile()
  const page = await browser.newPage({ reducedMotion: 'reduce' })
  t.after(() => page.close())

  const lightThemes = DRAWN_THEMES.filter(name => name.endsWith('-light'))
  const darkThemes = DRAWN_THEMES.filter(name => name.endsWith('-dark'))
  const rand = mulberry32(0xd42201)

  const sampleMarkup = `
    <a data-slot="link" href="#x">Link</a>
    <label data-slot="toggle-button"><input type="checkbox" checked>Toggle</label>
    <label data-slot="toggle-button" data-tint="danger"><input type="checkbox" checked>Danger toggle</label>
    <p data-slot="field-error">Invalid value</p>
    <div data-slot="tabs"><label><input type="radio" checked>Tab</label><section>Body</section></div>
    <div data-slot="dropdown" popover="manual"><button data-tint="danger">Delete</button></div>
    <ul data-slot="tree"><li><a aria-current="page" href="#t">Node</a></li></ul>
    <nav data-slot="activity-bar"><a aria-current="page" href="#a">Act</a></nav>
    <a data-slot="nav-item" aria-current="page" href="#n">Nav</a>
    <span data-slot="trend" data-tint="success">+4.2%</span>
    <ol data-slot="steps"><li aria-current="step"><span>1</span>Step</li></ol>
  `

  await page.setContent(`<style>${min}
    *, *::before, *::after { transition: none !important; animation: none !important; }
    #standalone-host, #nested-outer { padding: 8px; }
  </style>
  <div id="mount"></div>
  <div id="outside"><button>Outside</button><a data-slot="link" href="#o">Outside Link</a></div>`)

  // Build deterministic randomized nested pairs covering all dark->light and light->dark combos.
  const pairs = [
    ['nocturne-dark', 'nocturne-light'],
    ['cobalt-dark', 'lime-light'],
    ['graphite-dark', 'frost-light'],
    ['ember-light', 'ember-dark'],
  ]
  for (let i = 0; i < 8; i++) {
    const outer =
      i % 2 === 0
        ? darkThemes[Math.floor(rand() * darkThemes.length)]
        : lightThemes[Math.floor(rand() * lightThemes.length)]
    const inner =
      i % 2 === 0
        ? lightThemes[Math.floor(rand() * lightThemes.length)]
        : darkThemes[Math.floor(rand() * darkThemes.length)]
    pairs.push([outer, inner])
  }

  const probeSelectors = [
    ['link', 'a[data-slot="link"]', ['color']],
    [
      'toggle-button',
      'label[data-slot="toggle-button"]:not([data-tint])',
      ['color'],
    ],
    [
      'toggle-button-danger',
      'label[data-slot="toggle-button"][data-tint="danger"]',
      ['color'],
    ],
    ['field-error', 'p[data-slot="field-error"]', ['color']],
    ['tabs', 'div[data-slot="tabs"] > label', ['color', 'borderBottomColor']],
    ['dropdown-danger', 'div[data-slot="dropdown"] > button', ['color']],
    ['tree-active', 'ul[data-slot="tree"] a[aria-current="page"]', ['color']],
    [
      'activity-bar-active',
      'nav[data-slot="activity-bar"] > a[aria-current="page"]',
      ['color'],
    ],
    ['nav-item-active', 'a[data-slot="nav-item"]', ['color']],
    [
      'trend-success',
      'span[data-slot="trend"][data-tint="success"]',
      ['color'],
    ],
    [
      'steps-active',
      'ol[data-slot="steps"] > li[aria-current="step"]',
      ['color'],
    ],
    [
      'steps-badge',
      'ol[data-slot="steps"] > li[aria-current="step"] > span',
      ['color', 'backgroundColor'],
    ],
  ]

  const result = await page.evaluate(
    ({ pairs, allThemes, sampleMarkup, probeSelectors }) => {
      const mount = document.getElementById('mount')
      const failures = []

      function parseRgba(str) {
        const m = str.match(/rgba?\(([^)]+)\)/i)
        if (!m) return null
        const parts = m[1]
          .replace(/\//g, ' ')
          .split(/[\s,]+/)
          .filter(Boolean)
          .map(Number)
        return {
          r: parts[0],
          g: parts[1],
          b: parts[2],
          a: parts.length >= 4 ? parts[3] : 1,
        }
      }

      function over(fg, bg) {
        const a = fg.a
        return {
          r: fg.r * a + bg.r * (1 - a),
          g: fg.g * a + bg.g * (1 - a),
          b: fg.b * a + bg.b * (1 - a),
          a: 1,
        }
      }

      function luminance({ r, g, b }) {
        const lin = c => {
          const s = c / 255
          return s <= 0.04045 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4
        }
        return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
      }

      function contrast(fgStr, bgStr) {
        const bg = parseRgba(bgStr)
        const fg = over(parseRgba(fgStr), bg)
        const l1 = luminance(fg)
        const l2 = luminance(bg)
        return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05)
      }

      function setThemeAttr(el, theme) {
        if (theme === 'lime-light') el.removeAttribute('data-theme')
        else el.setAttribute('data-theme', theme)
      }

      // 1. Nested dark/light isolation (D12).
      for (const [outer, inner] of pairs) {
        mount.innerHTML = `
          <section id="standalone-host" data-dazzui>${sampleMarkup}</section>
          <section id="nested-outer" data-dazzui>
            <section id="nested-inner" data-dazzui>${sampleMarkup}</section>
          </section>
        `
        const standalone = document.getElementById('standalone-host')
        const outerEl = document.getElementById('nested-outer')
        const innerEl = document.getElementById('nested-inner')
        setThemeAttr(standalone, inner)
        setThemeAttr(outerEl, outer)
        setThemeAttr(innerEl, inner)

        for (const [name, selector, props] of probeSelectors) {
          const expected = getComputedStyle(standalone.querySelector(selector))
          const actual = getComputedStyle(innerEl.querySelector(selector))
          for (const prop of props) {
            if (actual[prop] !== expected[prop]) {
              failures.push(
                `D12 leak (${outer} > ${inner}) ${name}.${prop}: got ${actual[prop]}, expected ${expected[prop]}`
              )
            }
          }
        }
      }

      // 2. WCAG AA 4.5:1 contrast across all 12 drawn themes (D4).
      for (const theme of allThemes) {
        mount.innerHTML = `<section id="contrast-host" data-dazzui>${sampleMarkup}</section>`
        const host = document.getElementById('contrast-host')
        setThemeAttr(host, theme)
        const surface = getComputedStyle(host).backgroundColor
        const overlay = getComputedStyle(
          host.querySelector('div[data-slot="dropdown"]')
        ).backgroundColor

        for (const [name, selector, bg] of [
          ['link', 'a[data-slot="link"]', surface],
          ['field-error', 'p[data-slot="field-error"]', surface],
          ['tabs-active', 'div[data-slot="tabs"] > label', surface],
          ['dropdown-danger', 'div[data-slot="dropdown"] > button', overlay],
        ]) {
          const el = host.querySelector(selector)
          const fg = getComputedStyle(el).color
          const ratio = contrast(fg, bg)
          if (ratio < 4.5) {
            failures.push(
              `D4 contrast (${theme}) ${name}: ${ratio.toFixed(2)}:1 < 4.5 (${fg} on ${bg})`
            )
          }
        }
      }

      // 3. [data-dazzui-ignore] exclusion and nested [data-dazzui] re-entry.
      mount.innerHTML = `
        <div id="scope-root" data-dazzui data-theme="cobalt-dark">
          <button id="in-scope">In</button>
          <div data-dazzui-ignore>
            <button id="ignored-btn">Ignored</button>
            <div data-dazzui data-theme="lime-light">
              <button id="reentered-btn">Re-entered</button>
            </div>
          </div>
        </div>
      `
      const outsideBtn = getComputedStyle(
        document.querySelector('#outside button')
      )
      const ignoredBtn = getComputedStyle(
        document.getElementById('ignored-btn')
      )
      const inScopeBtn = getComputedStyle(document.getElementById('in-scope'))
      const reenteredBtn = getComputedStyle(
        document.getElementById('reentered-btn')
      )
      if (ignoredBtn.height !== outsideBtn.height) {
        failures.push(
          `[data-dazzui-ignore] leaked button height: ${ignoredBtn.height} vs ${outsideBtn.height}`
        )
      }
      if (inScopeBtn.height === outsideBtn.height) {
        failures.push('Scoped button did not receive DazzUI control height')
      }
      if (reenteredBtn.color === inScopeBtn.color) {
        failures.push(
          'Re-entered lime-light scope inside cobalt-dark ignored subtree kept dark ink'
        )
      }

      return failures
    },
    { pairs, allThemes: DRAWN_THEMES, sampleMarkup, probeSelectors }
  )

  assert.deepEqual(result, [])
})

test('Prose headings and code keep their intended sizes across drawn themes', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())
  const page = await browser.newPage()
  const { min } = compile()
  await page.setContent(`<!doctype html><style>${min}</style>
    <body data-dazzui>
      <article data-slot="prose">
        <h5>Import</h5><p>Use <code>sync</code></p>
        <h6>Local files</h6><p>Notes</p>
        <pre><code>sync</code></pre>
        <figure data-slot="code-block" data-lines="true">
          <pre><code><span>sync</span></code></pre>
        </figure>
      </article>
      <article data-slot="prose"><h6>Files</h6><h5>Logs</h5></article>
      <figure data-slot="code-block"><pre><code>sync</code></pre></figure>
    </body>`)

  await t.test(
    'H5 and H6 use readable faces and group with their paragraphs',
    async () => {
      for (const theme of DRAWN_THEMES) {
        const { headings, gaps } = await page.evaluate(theme => {
          document.body.dataset.theme = theme
          const headings = [...document.querySelectorAll('h5, h6')].map(el => {
            const s = getComputedStyle(el)
            return [s.fontSize, s.lineHeight, s.fontWeight, s.marginBlockStart]
          })
          const gaps = [...document.querySelectorAll('article > p')].map(
            el => getComputedStyle(el).marginBlockStart
          )
          return { headings, gaps }
        }, theme)
        assert.deepEqual(
          headings,
          [
            ['13px', '20px', '600', '0px'],
            ['13px', '20px', '500', '16px'],
            ['13px', '20px', '500', '0px'],
            ['13px', '20px', '600', '16px'],
          ],
          theme
        )
        assert.deepEqual(gaps, ['6px', '6px'], theme)
      }
    }
  )

  await t.test(
    'Only inline code shrinks, including next to numbered blocks',
    async () => {
      for (const theme of DRAWN_THEMES) {
        const sizes = await page.evaluate(theme => {
          document.body.dataset.theme = theme
          return [...document.querySelectorAll('code, code > span')].map(el => {
            const s = getComputedStyle(el)
            return el.closest('pre') ? [s.fontSize, s.lineHeight] : [s.fontSize]
          })
        }, theme)
        assert.deepEqual(
          sizes,
          [
            ['11.96px'],
            ['12px', '18px'],
            ['12px', '18.6px'],
            ['12px', '18.6px'],
            ['12px', '18.6px'],
          ],
          theme
        )
      }
    }
  )
})

test('Reading prose follows the language and keeps compact components isolated', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())
  const page = await browser.newPage()
  const { min } = compile()
  const mixed = '已导出3个PNG文件'
  await page.setContent(`<!doctype html><html lang="zh-CN"><style>${min}</style>
    <body data-dazzui><main data-slot="container" data-width="reading">
      <article data-slot="prose" data-width="reading">
        <h2>标题</h2><h4>选项</h4><h5>本机</h5><h6>同步</h6>
        <p id="mixed">${mixed}</p>
        <p><code>${mixed}</code> <kbd>A</kbd> <button>导出3个</button> <input></p>
        <p lang="en">Random text</p>
        <ul><li>列表 <span lang="en">File3</span></li></ul><blockquote>引文</blockquote>
        <figure data-slot="code-block"><pre><code>export文件</code></pre></figure>
        <div data-slot="card"><p>Card</p></div>
        <p>${'a'.repeat(128)}</p>
      </article>
      <article data-slot="prose" data-width="reading" lang="en"><h2>Title</h2></article>
      <article data-slot="prose"><p>${mixed}</p></article>
      <div data-slot="table"><table><tbody><tr><td>文件</td><td>128 GB</td></tr></tbody></table></div>
    </main></body></html>`)

  await t.test(
    '40ic and 65ch scale with the selected font and fit narrow panes',
    async () => {
      for (const root of [16, 20]) {
        for (const width of [1280, 768, 390, 320]) {
          await page.setViewportSize({ width, height: 800 })
          const result = await page.evaluate(root => {
            document.documentElement.style.fontSize = root + 'px'
            const measures = [
              ...document.querySelectorAll('article[data-width]'),
            ].map((a, i) => {
              const ruler = document.createElement('div')
              ruler.style.width = i ? '65ch' : '40ic'
              ruler.style.position = 'fixed'
              a.append(ruler)
              const expected = Math.min(
                ruler.getBoundingClientRect().width,
                innerWidth - 3 * root
              )
              ruler.remove()
              return [
                getComputedStyle(a).fontSize,
                a.getBoundingClientRect().width - expected,
              ]
            })
            return [document.body.scrollWidth, ...measures]
          }, root)
          const expected = [(15 * root) / 16 + 'px', 0]
          assert.deepEqual(result, [width, expected, expected])
        }
      }
    }
  )

  await t.test(
    'Only reading text gets new line breaks and mixed-script spacing',
    async () => {
      await page.setViewportSize({ width: 1280, height: 800 })
      const layout = await page.evaluate(() => {
        const root = document.documentElement
        const width = selector =>
          document.querySelector(selector).getBoundingClientRect().width
        const wide = width('table') > width('article')
        root.style.zoom = '200%'
        const overflow = root.scrollWidth - innerWidth
        root.style.removeProperty('zoom')
        return { wide, overflow }
      })
      assert.deepEqual(layout, { wide: true, overflow: 0 })
      const values = await page.evaluate(themes => {
        document.documentElement.style.fontSize = '16px'
        const style = sel => getComputedStyle(document.querySelector(sel))
        const el = document.querySelector('#mixed')
        const range = document.createRange()
        range.selectNodeContents(el)
        const normal = range.getBoundingClientRect().width
        el.style.textAutospace = 'no-autospace'
        const compact = range.getBoundingClientRect().width
        el.style.removeProperty('text-autospace')
        return {
          text: el.textContent,
          spaced: normal > compact,
          wrap: [style('h2').textWrapStyle, style('#mixed').textWrapStyle],
          tracking: [
            style('h2').letterSpacing,
            style('article[lang=en] h2').letterSpacing,
          ],
          sizes: [
            'h4',
            'h5',
            'h6',
            'pre code',
            'button',
            'article:last-of-type p',
          ].map(s => style(s).fontSize),
          isolated: [
            'code',
            'kbd',
            'button',
            'input',
            'pre code',
            'p[lang=en]',
            'li span[lang=en]',
            '[data-slot=card] p',
            'article:last-of-type p',
          ].every(s => style(s).textAutospace === 'no-autospace'),
          themes: themes.map(theme => {
            document.body.dataset.theme = theme
            return ['#mixed', 'li', 'blockquote'].every(
              sel => style(sel).lineHeight === '24px'
            )
          }),
        }
      }, DRAWN_THEMES)
      assert.deepEqual(values, {
        text: mixed,
        spaced: true,
        wrap: ['balance', 'pretty'],
        tracking: ['normal', '-0.36px'],
        sizes: ['17px', '15px', '15px', '12px', '13px', '13px'],
        isolated: true,
        themes: DRAWN_THEMES.map(() => true),
      })
    }
  )
})

test('table figures stay aligned in Arial without disabling prose kerning', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())
  const page = await browser.newPage()
  const { min } = compile()
  await page.setContent(`<!doctype html><style>${min}</style>
    <body data-dazzui><p>AV</p>
      <table style="font-family:Arial"><tbody><tr><td>11:11</td><td>00:00</td>
      <td>1,111.11</td><td>2,408.00</td></tr></tbody></table></body>`)
  assert.notEqual(
    await page.locator('p').evaluate(p => getComputedStyle(p).fontKerning),
    'none'
  )
  const widths = await page.locator('td').evaluateAll(cells =>
    cells.map(cell => {
      const range = document.createRange()
      range.selectNodeContents(cell)
      return [
        getComputedStyle(cell).fontKerning,
        range.getBoundingClientRect().width,
      ]
    })
  )
  assert.ok(widths.every(([kern, width]) => kern === 'none' && width > 0))
  assert.deepEqual(widths[0], widths[1])
  assert.deepEqual(widths[2], widths[3])
})

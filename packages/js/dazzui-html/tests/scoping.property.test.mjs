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

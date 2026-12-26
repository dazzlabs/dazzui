import assert from 'node:assert/strict'
import { existsSync, readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { resolve } from 'node:path'
import test from 'node:test'

import { Dialog as BaseDialog } from '@base-ui/react/dialog'
import { createElement as h } from 'react'
import {
  computeTreeCheckCounts,
  DialogHeader,
  DRAWN_THEME_FAMILIES,
  Heading,
  PreferenceRow,
  PreferenceSection,
  Text,
} from '../dist/index.js'

const pkgRoot = resolve(import.meta.dirname, '..')
const requireFromExample = createRequire(
  resolve(pkgRoot, 'example', 'package.json')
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

function naiveLeafIds(node) {
  if (node.disabled || node.loading) return []
  return node.children?.length ? node.children.flatMap(naiveLeafIds) : [node.id]
}

test('Tree computeTreeCheckCounts matches naive leafIds oracle across randomized trees and scales to 10k nodes', () => {
  const rand = mulberry32(0x7ee3c0de)

  for (let trial = 0; trial < 50; trial++) {
    let seq = 0
    const allNodes = []
    function makeNode(depth) {
      const id = `n-${trial}-${seq++}`
      const disabled = rand() < 0.12
      const loading = !disabled && rand() < 0.08
      const isBranch = depth < 4 && rand() < 0.45
      const node = { id, label: id, disabled, loading }
      if (isBranch) {
        const count = Math.floor(rand() * 5) // includes empty folders (0)
        node.children = Array.from({ length: count }, () => makeNode(depth + 1))
      }
      allNodes.push(node)
      return node
    }

    const rootCount = 1 + Math.floor(rand() * 4)
    const items = Array.from({ length: rootCount }, () => makeNode(0))
    const marks = new Set(
      allNodes.filter(() => rand() < 0.5).map(node => node.id)
    )

    const counts = computeTreeCheckCounts(items, marks)
    assert.equal(counts.size, allNodes.length)
    for (const node of allNodes) {
      const expectedLeaves = naiveLeafIds(node)
      const expectedChecked = expectedLeaves.filter(id => marks.has(id)).length
      assert.deepEqual(
        counts.get(node.id),
        { leaves: expectedLeaves.length, checked: expectedChecked },
        `mismatch on node ${node.id}`
      )
    }
  }

  // 10,000-node scale check.
  const large = Array.from({ length: 100 }, (_, folder) => ({
    id: `f-${folder}`,
    label: `Folder ${folder}`,
    children: Array.from({ length: 99 }, (_, leaf) => ({
      id: `f-${folder}-l-${leaf}`,
      label: `Leaf ${leaf}`,
      disabled: leaf === 0,
    })),
  }))
  const marks = new Set(
    large.flatMap(f =>
      f.children.filter((_, idx) => idx % 2 === 1).map(c => c.id)
    )
  )
  const start = performance.now()
  const counts = computeTreeCheckCounts(large, marks)
  const elapsed = performance.now() - start
  assert.equal(counts.size, 10_000)
  assert.deepEqual(counts.get('f-0'), { leaves: 98, checked: 49 })
  assert.ok(
    elapsed < 250,
    `computeTreeCheckCounts on 10k nodes took ${elapsed.toFixed(1)}ms`
  )
})

test('CSS regression checks for D4, D6, and D14 in shipping component stylesheets', () => {
  const menuCss = readFileSync(
    resolve(pkgRoot, 'src', 'components', 'menu.css'),
    'utf8'
  )
  const typographyCss = readFileSync(
    resolve(pkgRoot, 'src', 'components', 'typography.css'),
    'utf8'
  )
  const optionCardCss = readFileSync(
    resolve(pkgRoot, 'src', 'components', 'option-card.css'),
    'utf8'
  )
  const shortcutCss = readFileSync(
    resolve(pkgRoot, 'src', 'components', 'shortcut-recorder.css'),
    'utf8'
  )

  assert.equal(menuCss.includes('--color-danger-600'), false)
  assert.equal(menuCss.includes(':not([data-highlighted])'), false)
  assert.ok(menuCss.includes('--dz-danger-plain-content-normal'))
  assert.ok(menuCss.includes('--dz-danger-plain-content-hovered'))

  assert.equal(typographyCss.includes('--color-danger-600'), false)
  assert.ok(typographyCss.includes('--dz-danger-plain-content-normal'))

  assert.ok(
    optionCardCss.includes(
      ".dz-option-card[aria-checked='true']:not(:disabled)"
    )
  )
  assert.ok(
    optionCardCss.includes('.dz-option-card:disabled .dz-option-card__title')
  )
  assert.ok(
    optionCardCss.includes(
      '.dz-option-card:disabled .dz-option-card__description'
    )
  )

  const disabledBlock = shortcutCss.slice(
    shortcutCss.indexOf('.dz-shortcut-recorder__button:disabled')
  )
  const endIdx = disabledBlock.indexOf('}')
  const disabledRule = disabledBlock.slice(0, endIdx)
  assert.equal(disabledRule.includes('opacity'), false)
  assert.ok(disabledRule.includes('--control-color-normal-surface-disabled'))
  assert.ok(disabledRule.includes('--control-color-normal-border-disabled'))
  assert.ok(disabledRule.includes('--control-color-normal-content-disabled'))
})

test('Chromium regression tests for D3 (checked submenu), D4 (danger contrast), D6 (OptionCard disabled), D13 (Sidebar collapsed & Cmd+B), and D14 (ShortcutRecorder disabled)', async t => {
  const browser = await launchBrowser()
  if (!browser) {
    t.skip('No Chromium executable available')
    return
  }
  t.after(() => browser.close())

  const { createServer } = requireFromExample('vite')
  const server = await createServer({
    root: resolve(pkgRoot, 'example'),
    cacheDir: 'node_modules/.vite-test-components-regressions',
    logLevel: 'silent',
    server: { host: '127.0.0.1', port: 0 },
    plugins: [
      {
        name: 'components-regression-fixture',
        resolveId: id =>
          id === '/regression-fixture.js' ? '\0regression-fixture' : undefined,
        load: id =>
          id === '\0regression-fixture'
            ? `
          import { createElement as h, useState } from 'react'
          import { createRoot } from 'react-dom/client'
          import { flushSync } from 'react-dom'
          import {
            Button,
            Menu,
            OptionCard,
            ShortcutRecorder,
            Sidebar,
            SidebarMenu,
            SidebarMenuButton,
            SidebarMenuItem,
            SidebarProvider,
            Text,
          } from '@dazzlabs/dazzui'

          const host = document.createElement('div')
          host.id = 'regression-fixture'
          host.style.cssText = 'position:fixed;inset:16px;display:flex;flex-direction:column;gap:12px'
          document.body.append(host)
          const root = createRoot(host)

          export function mountMenu() {
            flushSync(() =>
              root.render(
                h(Menu, {
                  defaultOpen: true,
                  trigger: h(Button, null, 'Actions'),
                  items: [
                    {
                      label: 'Export',
                      checked: true,
                      items: [{ label: 'PDF' }],
                    },
                    { label: 'Delete', tone: 'danger' },
                  ],
                })
              )
            )
          }

          export function mountOptionCardsAndShortcut() {
            flushSync(() =>
              root.render(
                h('div', null,
                  h(OptionCard, {
                    id: 'card-disabled',
                    title: 'Disabled',
                    description: 'Cannot select',
                    disabled: true,
                  }),
                  h(OptionCard, {
                    id: 'card-selected-disabled',
                    title: 'Selected Disabled',
                    description: 'Locked choice',
                    selected: true,
                    disabled: true,
                  }),
                  h(ShortcutRecorder, {
                    value: '⌘K',
                    disabled: true,
                    onValueChange() {},
                  }),
                  h(Text, { id: 'danger-text', tone: 'danger' }, 'Danger message')
                )
              )
            )
          }

          export const sidebarEvents = []
          export function mountSidebar({ providerOpen, localCollapsed }) {
            sidebarEvents.length = 0
            function Harness() {
              const [open, setOpen] = useState(providerOpen)
              return h(
                SidebarProvider,
                {
                  open,
                  onOpenChange(next) {
                    sidebarEvents.push(next)
                    setOpen(next)
                  },
                },
                h(
                  Sidebar,
                  { collapsible: 'icon', collapsed: localCollapsed },
                  h(
                    SidebarMenu,
                    null,
                    h(
                      SidebarMenuItem,
                      null,
                      h(
                        SidebarMenuButton,
                        { id: 'sb-btn', tooltip: 'Files' },
                        'Files'
                      )
                    )
                  )
                )
              )
            }
            flushSync(() => root.render(h(Harness)))
          }
        `
            : undefined,
      },
    ],
  })
  await server.listen()
  t.after(() => server.close())

  const page = await browser.newPage({ reducedMotion: 'reduce' })
  t.after(() => page.close())
  await page.goto(
    new URL('conformance.html', server.resolvedUrls.local[0]).href
  )
  await page.waitForFunction(() => window.conformance)
  await page.evaluate(async () => {
    window.regFixture = await import('/regression-fixture.js')
    document.getElementById('root').style.visibility = 'hidden'
  })

  // D3: Checked submenu trigger outputs data-checked and shows its checkmark.
  await page.evaluate(() => window.regFixture.mountMenu())
  await page.locator('.dz-menu').waitFor()
  const submenuState = await page.evaluate(() => {
    const items = [...document.querySelectorAll('.dz-menu .dz-popup__item')]
    const branch = items.find(el => el.textContent?.includes('Export'))
    const check = branch?.querySelector('.dz-popup__check')
    return {
      hasDataChecked: branch?.hasAttribute('data-checked') ?? false,
      visibility: check ? getComputedStyle(check).visibility : null,
    }
  })
  assert.equal(submenuState.hasDataChecked, true)
  assert.equal(submenuState.visibility, 'visible')

  // D4: Danger menu item (normal + highlighted) and danger Text pass WCAG AA 4.5:1 across all 12 drawn themes.
  const themes = DRAWN_THEME_FAMILIES.flatMap(f => [`${f}-light`, `${f}-dark`])
  const d4Failures = await page.evaluate(themes => {
    const errors = []
    function parseRgba(str) {
      const m = str.match(/rgba?\(([^)]+)\)/i)
      const [r, g, b, a = 1] = m[1]
        .replace(/\//g, ' ')
        .split(/[\s,]+/)
        .filter(Boolean)
        .map(Number)
      return { r, g, b, a }
    }
    function over(fg, bg) {
      return {
        r: fg.r * fg.a + bg.r * (1 - fg.a),
        g: fg.g * fg.a + bg.g * (1 - fg.a),
        b: fg.b * fg.a + bg.b * (1 - fg.a),
        a: 1,
      }
    }
    function lum({ r, g, b }) {
      const lin = c => {
        const s = c / 255
        return s <= 0.04045 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4
      }
      return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
    }
    function contrast(fgStr, bgStr) {
      const bg = parseRgba(bgStr)
      const fg = over(parseRgba(fgStr), bg)
      const l1 = lum(fg)
      const l2 = lum(bg)
      return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05)
    }

    const popup = document.querySelector('.dz-menu')
    const dangerItem = document.querySelector(
      '.dz-menu .dz-popup__item[data-tone="danger"]'
    )
    const probe = document.body.appendChild(document.createElement('i'))
    for (const theme of themes) {
      if (theme === 'lime-light')
        document.documentElement.removeAttribute('data-theme')
      else document.documentElement.dataset.theme = theme
      const overlay = getComputedStyle(popup).backgroundColor
      probe.style.color = 'var(--color-content)'
      const plainInk = getComputedStyle(probe).color

      dangerItem.removeAttribute('data-highlighted')
      const restColor = getComputedStyle(dangerItem).color
      const restRatio = contrast(restColor, overlay)
      if (restRatio < 4.5) {
        errors.push(`D4 ${theme} menu danger rest: ${restRatio.toFixed(2)}:1`)
      }

      dangerItem.setAttribute('data-highlighted', '')
      const hiColor = getComputedStyle(dangerItem).color
      const hiBg = getComputedStyle(dangerItem).backgroundColor
      const mergedBg = over(parseRgba(hiBg), parseRgba(overlay))
      const hiRatio = contrast(
        hiColor,
        `rgb(${mergedBg.r}, ${mergedBg.g}, ${mergedBg.b})`
      )
      if (hiColor === plainInk) {
        errors.push(`D4 ${theme} highlighted danger reverted to plain ink`)
      }
      if (hiRatio < 4.5) {
        errors.push(
          `D4 ${theme} menu danger highlighted: ${hiRatio.toFixed(2)}:1`
        )
      }
      dangerItem.removeAttribute('data-highlighted')
    }
    probe.remove()
    document.documentElement.removeAttribute('data-theme')
    return errors
  }, themes)
  assert.deepEqual(d4Failures, [])

  // D6 (OptionCard disabled) + D14 (ShortcutRecorder disabled) + D4 (Typography danger).
  await page.evaluate(() => window.regFixture.mountOptionCardsAndShortcut())
  const d6d14 = await page.evaluate(themes => {
    const errors = []
    const probe = document.body.appendChild(document.createElement('i'))
    const disabledCard = document.getElementById('card-disabled')
    const selectedDisabledCard = document.getElementById(
      'card-selected-disabled'
    )
    const shortcutBtn = document.querySelector('.dz-shortcut-recorder__button')
    const dangerText = document.getElementById('danger-text')

    for (const theme of themes) {
      if (theme === 'lime-light')
        document.documentElement.removeAttribute('data-theme')
      else document.documentElement.dataset.theme = theme

      probe.style.color = 'var(--color-content-faint)'
      const expectedDisabledInk = getComputedStyle(probe).color
      probe.style.color = 'var(--color-surface-sunken)'
      const expectedDisabledBg = getComputedStyle(probe).color
      probe.style.color = 'var(--dz-danger-plain-content-normal)'
      const expectedDangerInk = getComputedStyle(probe).color

      for (const card of [disabledCard, selectedDisabledCard]) {
        const cardStyle = getComputedStyle(card)
        const titleColor = getComputedStyle(
          card.querySelector('.dz-option-card__title')
        ).color
        const descColor = getComputedStyle(
          card.querySelector('.dz-option-card__description')
        ).color
        const afterContent = getComputedStyle(card, '::after').content
        if (cardStyle.backgroundColor !== expectedDisabledBg) {
          errors.push(`D6 ${theme} ${card.id} bg mismatch`)
        }
        if (titleColor !== expectedDisabledInk) {
          errors.push(`D6 ${theme} ${card.id} title ink mismatch`)
        }
        if (descColor !== expectedDisabledInk) {
          errors.push(`D6 ${theme} ${card.id} desc ink mismatch`)
        }
        if (afterContent !== 'none') {
          errors.push(
            `D6 ${theme} ${card.id} kept live ::after border (${afterContent})`
          )
        }
      }

      const srStyle = getComputedStyle(shortcutBtn)
      if (srStyle.opacity !== '1') {
        errors.push(`D14 ${theme} shortcut opacity=${srStyle.opacity}`)
      }
      if (srStyle.backgroundColor !== expectedDisabledBg) {
        errors.push(`D14 ${theme} shortcut bg mismatch`)
      }
      if (srStyle.color !== expectedDisabledInk) {
        errors.push(`D14 ${theme} shortcut color mismatch`)
      }
      if (srStyle.borderTopColor !== 'rgba(0, 0, 0, 0)') {
        errors.push(`D14 ${theme} shortcut border=${srStyle.borderTopColor}`)
      }

      if (getComputedStyle(dangerText).color !== expectedDangerInk) {
        errors.push(`D4 ${theme} danger Text ink mismatch`)
      }
    }
    probe.remove()
    document.documentElement.removeAttribute('data-theme')
    return errors
  }, themes)
  assert.deepEqual(d6d14, [])

  // D13: Sidebar local collapsed prop shadows SidebarContext for tooltip, and Cmd+B guards.
  const hint = page.locator('.dz-tooltip')
  await page.evaluate(() =>
    window.regFixture.mountSidebar({ providerOpen: true, localCollapsed: true })
  )
  await page.locator('#sb-btn').hover()
  await hint.waitFor({ state: 'visible', timeout: 2000 })
  assert.equal(await hint.textContent(), 'Files')

  // Move pointer away, then invert: provider collapsed, local expanded -> tooltip disabled.
  await page.mouse.move(0, 0)
  await hint.waitFor({ state: 'detached' })
  await page.evaluate(() =>
    window.regFixture.mountSidebar({
      providerOpen: false,
      localCollapsed: false,
    })
  )
  await page.locator('#sb-btn').hover()
  await page.waitForTimeout(150)
  assert.equal(await hint.count(), 0)

  // Cmd+B keydown guards: Alt+Cmd+b ignored, defaultPrevented ignored, CapsLock Cmd+B toggles.
  const keyEvents = await page.evaluate(() => {
    window.regFixture.mountSidebar({
      providerOpen: true,
      localCollapsed: undefined,
    })
    window.dispatchEvent(
      new KeyboardEvent('keydown', {
        key: 'b',
        metaKey: true,
        altKey: true,
        cancelable: true,
      })
    )
    const prevented = new KeyboardEvent('keydown', {
      key: 'b',
      metaKey: true,
      cancelable: true,
    })
    prevented.preventDefault()
    window.dispatchEvent(prevented)
    window.dispatchEvent(
      new KeyboardEvent('keydown', {
        key: 'B',
        metaKey: true,
        cancelable: true,
      })
    )
    return [...window.regFixture.sidebarEvents]
  })
  assert.deepEqual(keyEvents, [false])
})

test('Ellipsized dialog and preference titles keep accents and descenders', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())

  const { renderToStaticMarkup } = requireFromExample('react-dom/server')
  const props = {
    title: 'Agypqj  Café ÉÅç ŷ  Đặng Ứng dụng  导出PNG',
    subtitle: 'Subtitle',
  }
  const icon = h('i', { style: { width: 20, height: 20 } })
  const dialog = side =>
    h(BaseDialog.Root, null, h(DialogHeader, { ...props, [side]: icon }))
  const markup = renderToStaticMarkup(
    h(
      'main',
      null,
      dialog('leading'),
      dialog('trailing'),
      h(PreferenceRow, { title: 'Café ÉÅç ŷ', subtitle: 'Files' }),
      h(PreferenceSection, { variant: 'grouped' }, h(PreferenceRow, props))
    )
  )

  for (const deviceScaleFactor of [1, 2]) {
    const page = await browser.newPage({
      viewport: { width: 540, height: 260 },
      deviceScaleFactor,
    })
    await page.setContent(`<!doctype html><html lang="zh-CN" data-theme="cobalt-light">
      <body style="margin:0">${markup}</body></html>`)
    for (const file of ['src/generated/style.css', 'dist/components.css']) {
      await page.addStyleTag({ path: resolve(pkgRoot, file) })
    }
    // Remove just the clip on the same page. This compares the actual glyphs
    // without depending on a golden image or a particular system font.
    const titles = page.locator('.dz-dialog__title, .dz-preference-row__title')
    // A leading capital can extend past its advance, even when the system
    // font on the current runner has no overhang.
    for (const font of ['inherit', 'Arial, sans-serif']) {
      const face =
        font === 'inherit'
          ? null
          : await page.addStyleTag({
              content: `.dz-dialog__title, .dz-preference-row__title { font-family: ${font} !important }`,
            })
      await page.evaluate(() => document.fonts.ready)
      const clipped = await page.screenshot()
      const override = await page.addStyleTag({
        content:
          '.dz-dialog__title, .dz-preference-row__title { overflow: visible !important }',
      })
      const visible = await page.screenshot()
      assert.ok(
        clipped.equals(visible),
        `missing title ink for ${font} at ${deviceScaleFactor}x`
      )
      await override.evaluate(el => el.remove())
      if (face) await face.evaluate(el => el.remove())
    }

    const metrics = await titles.evaluateAll(nodes =>
      nodes.map(node => [
        getComputedStyle(node).lineHeight,
        node.closest('.dz-dialog__header, .dz-preference-row').offsetHeight,
      ])
    )
    assert.deepEqual(metrics.slice(0, 3), [
      ['18px', 56],
      ['18px', 56],
      ['18px', 43],
    ])
    assert.equal(metrics[3][0], '20px')

    await titles.evaluateAll(nodes => {
      for (const el of nodes) el.textContent = 'Long project name '.repeat(8)
    })
    await page.setViewportSize({ width: 180, height: 260 })
    const truncated = await titles.evaluateAll(nodes =>
      nodes.every(el => {
        const s = getComputedStyle(el)
        return (
          el.scrollWidth > el.clientWidth &&
          s.overflow === 'hidden' &&
          s.textOverflow === 'ellipsis' &&
          s.whiteSpace === 'nowrap'
        )
      })
    )
    assert.ok(truncated, 'narrow titles should still ellipsize')
    await page.close()
  }
})

test('Markdown reading columns leave code, tables and compact Markdown unchanged', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())
  const { Markdown } = await import('../dist/extras.js')
  const { renderToStaticMarkup } = requireFromExample('react-dom/server')
  const source = [
    '# Title',
    '已导出3个PNG文件',
    '> Quote',
    '- [ ] Task',
    '|Key|Value|',
    '|A|B|',
    '```',
    'sync文件',
    '```',
  ].join('\n')
  const page = await browser.newPage()
  const render = props =>
    renderToStaticMarkup(h(Markdown, { source, ...props }))
  await page.setContent(`<!doctype html><html lang="zh-CN"><body>
    ${render({})}${render({ reading: true })}${render({ reading: true, lang: 'en' })}</body></html>`)
  for (const file of [
    'src/generated/style.css',
    'dist/components.css',
    'src/extras.css',
  ]) {
    await page.addStyleTag({ path: resolve(pkgRoot, file) })
  }
  const [normal, zh, en] = await page
    .locator('.dz-markdown')
    .evaluateAll(articles =>
      articles.map(el => {
        const style = sel => getComputedStyle(el.querySelector(sel))
        const ruler = document.createElement('span')
        ruler.style.position = 'absolute'
        ruler.style.width = el.matches(':lang(zh)') ? '40ic' : '65ch'
        el.append(ruler)
        const expectedWidth = getComputedStyle(ruler).width
        ruler.remove()
        return {
          expectedWidth,
          width: style('p').width,
          size: style('p').fontSize,
          spacing: style('p').textAutospace,
          wrap: style('h2').textWrapStyle,
          code: style('code').fontSize,
          wide: ['table', '.dz-code-block'].every(
            sel => el.querySelector(sel).offsetWidth === el.offsetWidth
          ),
          leading: ['p', 'blockquote', 'label'].map(
            sel => style(sel).lineHeight
          ),
        }
      })
    )
  assert.equal(normal.size, '13px')
  assert.equal(normal.spacing, 'no-autospace')
  assert.equal(zh.spacing, 'normal')
  assert.equal(en.spacing, 'no-autospace')
  for (const reading of [zh, en]) {
    assert.equal(reading.width, reading.expectedWidth)
    assert.equal(reading.size, '15px')
    assert.deepEqual(reading.leading, ['24px', '24px', '24px'])
    assert.equal(reading.wrap, 'balance')
    assert.equal(reading.code, normal.code)
    assert.ok(reading.wide)
  }
  await page.setViewportSize({ width: 320, height: 800 })
  assert.ok(await page.evaluate(() => document.body.scrollWidth <= innerWidth))
})

test('tabular text, headings and date values keep Arial pair advances', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())
  const page = await browser.newPage()
  const { renderToStaticMarkup } = requireFromExample('react-dom/server')
  const style = { fontFamily: 'Arial' }
  const markup = renderToStaticMarkup(
    h(
      'main',
      null,
      h(Text, { style }, 'AV'),
      h(Text, { style, tabularNums: true }, '11:11'),
      h(Heading, { style, tabularNums: true }, '11:11'),
      h(
        'button',
        { className: 'dz-date-range-picker__trigger' },
        h('span', { className: 'dz-select__value', style }, '11:11')
      ),
      h('span', { className: 'dz-pill-tabs__count', style }, '1111')
    )
  )
  await page.setContent('<!doctype html>' + markup)
  for (const file of ['src/generated/style.css', 'dist/components.css'])
    await page.addStyleTag({ path: resolve(pkgRoot, file) })
  const [plain, ...numeric] = await page
    .locator('main span, main h2')
    .evaluateAll(nodes =>
      nodes.map(node => {
        const width = text => {
          node.textContent = text
          const range = document.createRange()
          range.selectNodeContents(node)
          return range.getBoundingClientRect().width
        }
        const css = getComputedStyle(node)
        return [
          css.fontKerning,
          css.fontVariantNumeric,
          width('11:11'),
          width('00:00'),
          width('1,111.11'),
          width('2,408.00'),
        ]
      })
    )
  assert.notEqual(plain[0], 'none')
  assert.equal(numeric.length, 4)
  for (const [kern, figures, ones, zeros, amount, other] of numeric) {
    assert.equal(kern, 'none')
    assert.equal(figures, 'tabular-nums')
    assert.ok(ones > 0)
    assert.equal(ones, zeros)
    assert.equal(amount, other)
  }
})

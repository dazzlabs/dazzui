import assert from 'node:assert/strict'
import { existsSync } from 'node:fs'
import { createRequire } from 'node:module'
import { resolve } from 'node:path'
import test from 'node:test'

import { createElement as h } from 'react'

import { Accordion, AccordionItem, Breadcrumb } from '../dist/index.js'

const pkgRoot = resolve(import.meta.dirname, '..')
const requireFromExample = createRequire(
  resolve(pkgRoot, 'example', 'package.json')
)
const { renderToStaticMarkup } = requireFromExample('react-dom/server')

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

test('BreadcrumbItem.href renders SSR-safe native anchors or custom renderLink without duplicating ruler links', () => {
  const html = renderToStaticMarkup(
    h(Breadcrumb, {
      items: [
        { id: 'home', label: 'Home', href: '/' },
        { id: 'docs', label: 'Docs', href: '/docs', target: '_blank' },
        { id: 'current', label: 'Breadcrumb' },
      ],
    })
  )

  const anchors = [...html.matchAll(/<a\b[^>]*href="([^"]+)"[^>]*>/g)].map(
    match => match[1]
  )
  assert.deepEqual(anchors, ['/', '/docs'])
  assert.match(html, /href="\/docs"[^>]*target="_blank"/)
  assert.match(html, /<button[^>]*aria-current="page"/)

  const customHtml = renderToStaticMarkup(
    h(Breadcrumb, {
      items: [
        { id: 'home', label: 'Home', href: '/' },
        { id: 'guide', label: 'Guide', href: '/guide' },
      ],
      renderLink: item =>
        h('a', { href: item.href, 'data-router-link': item.id }),
    })
  )
  assert.match(customHtml, /data-router-link="home"/)
  assert.match(customHtml, /data-router-link="guide"/)
})

test('Accordion exposes small, medium, and large size attributes', () => {
  for (const size of ['small', 'medium', 'large']) {
    const html = renderToStaticMarkup(
      h(
        Accordion,
        { size },
        h(AccordionItem, { value: 'a', title: 'Question' }, 'Answer')
      )
    )
    assert.match(html, new RegExp(`data-size="${size}"`))
  }
})

test('Reorderable PreferenceSection/ListView, Accordion sizes, Sidebar plain & collapseBelow, and markdown.css Shiki/anchors work in Chromium', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())

  const { createServer } = requireFromExample('vite')
  const server = await createServer({
    root: resolve(pkgRoot, 'example'),
    cacheDir: 'node_modules/.vite-test-navigation-layout',
    logLevel: 'silent',
    server: { host: '127.0.0.1', port: 0 },
    plugins: [
      {
        name: 'navigation-layout-fixture',
        resolveId: id =>
          id === '/navigation-layout-fixture.js'
            ? '\0navigation-layout-fixture'
            : undefined,
        load: id =>
          id === '\0navigation-layout-fixture'
            ? `
          import { createElement as h, useState } from 'react'
          import { createRoot } from 'react-dom/client'
          import { flushSync } from 'react-dom'
          import {
            Accordion,
            AccordionItem,
            ListView,
            PreferenceRow,
            PreferenceSection,
            Sidebar,
            SidebarContent,
            SidebarInset,
            SidebarProvider,
          } from '@dazzlabs/dazzui'

          function reorder(list, sourceId, targetId) {
            const from = list.findIndex(item => item.id === sourceId)
            const to = list.findIndex(item => item.id === targetId)
            if (from < 0 || to < 0 || from === to) return list
            const next = [...list]
            const [moved] = next.splice(from, 1)
            next.splice(to, 0, moved)
            return next
          }

          export let prefOrder = []
          export let listOrder = []

          const host = document.createElement('div')
          host.id = 'nav-fixture'
          host.style.cssText = 'padding:16px;display:flex;flex-direction:column;gap:24px'
          document.body.append(host)
          const root = createRoot(host)

          function Harness() {
            const [prefs, setPrefs] = useState([
              { id: 'alpha', title: 'Alpha Engine' },
              { id: 'beta', title: 'Beta Engine' },
              { id: 'gamma', title: 'Gamma Engine' },
            ])
            const [rows, setRows] = useState([
              { id: 'one', label: 'First' },
              { id: 'two', label: 'Second' },
              { id: 'three', label: 'Third' },
            ])
            prefOrder = prefs.map(p => p.id)
            listOrder = rows.map(r => r.id)

            return h(
              'div',
              null,
              h(
                PreferenceSection,
                {
                  id: 'sortable-prefs',
                  label: 'Engines',
                  onReorder: (src, dst) => setPrefs(prev => reorder(prev, src, dst)),
                },
                h(PreferenceRow, {
                  key: 'pinned',
                  reorderId: 'pinned',
                  reorderDisabled: true,
                  title: 'Built-in',
                }),
                ...prefs.map(item =>
                  h(PreferenceRow, {
                    key: item.id,
                    reorderId: item.id,
                    title: item.title,
                    onOpen: () => {},
                  })
                )
              ),
              h(
                'div',
                { id: 'sortable-list-wrap' },
                h(ListView, {
                  'aria-label': 'Sortable items',
                  items: rows,
                  itemId: item => item.id,
                  renderItem: item => item.label,
                  height: 120,
                  onReorder: (src, dst) => setRows(prev => reorder(prev, src, dst)),
                })
              ),
              h(
                'div',
                { id: 'accordions' },
                ...['small', 'medium', 'large'].map(size =>
                  h(
                    Accordion,
                    { key: size, id: 'acc-' + size, size, defaultValue: ['q'] },
                    h(AccordionItem, { value: 'q', title: 'Title ' + size }, 'Body ' + size)
                  )
                )
              ),
              h(
                SidebarProvider,
                { id: 'sb-provider', collapseBelow: 768 },
                h(
                  Sidebar,
                  { id: 'sb-plain', variant: 'plain', collapsible: 'offcanvas' },
                  h(SidebarContent, null, 'Nav')
                ),
                h(SidebarInset, null, 'Main')
              )
            )
          }

          export function mount() {
            flushSync(() => root.render(h(Harness)))
          }
        `
            : undefined,
      },
    ],
  })
  t.after(() => server.close())

  await server.listen()
  const { port } = server.httpServer.address()
  const page = await browser.newPage({ viewport: { width: 960, height: 900 } })
  await page.goto(`http://127.0.0.1:${port}/conformance.html`)
  await page.evaluate(async () => {
    document.getElementById('root').style.display = 'none'
    window.navFixture = await import('/navigation-layout-fixture.js')
    window.navFixture.mount()
  })

  // 1. PreferenceSection keyboard ArrowDown / ArrowUp reorder + ARIA live region + zero nested buttons
  const nestedButtons = await page.evaluate(
    () => document.querySelectorAll('#sortable-prefs button button').length
  )
  assert.equal(nestedButtons, 0)

  const alphaHandle = page.locator('[data-reorder-handle="alpha"]')
  await alphaHandle.focus()
  await page.keyboard.press('ArrowDown')
  assert.deepEqual(await page.evaluate(() => window.navFixture.prefOrder), [
    'beta',
    'alpha',
    'gamma',
  ])
  const announcementAfterDown = await page
    .locator('#sortable-prefs [role="status"]')
    .textContent()
  assert.equal(announcementAfterDown, 'Alpha Engine moved to position 2 of 3')

  await page.keyboard.press('ArrowUp')
  assert.deepEqual(await page.evaluate(() => window.navFixture.prefOrder), [
    'alpha',
    'beta',
    'gamma',
  ])

  // Drag and drop gamma onto alpha
  await page.evaluate(() => {
    const src = document
      .querySelector('[data-reorder-handle="gamma"]')
      .closest('.dz-preference-row')
    const dst = document
      .querySelector('[data-reorder-handle="alpha"]')
      .closest('.dz-preference-row')
    const dt = new DataTransfer()
    src.dispatchEvent(
      new DragEvent('dragstart', { bubbles: true, dataTransfer: dt })
    )
    dst.dispatchEvent(
      new DragEvent('dragover', {
        bubbles: true,
        cancelable: true,
        dataTransfer: dt,
      })
    )
    dst.dispatchEvent(
      new DragEvent('drop', {
        bubbles: true,
        cancelable: true,
        dataTransfer: dt,
      })
    )
    src.dispatchEvent(
      new DragEvent('dragend', { bubbles: true, dataTransfer: dt })
    )
  })
  assert.deepEqual(await page.evaluate(() => window.navFixture.prefOrder), [
    'gamma',
    'alpha',
    'beta',
  ])

  // 2. ListView Alt+ArrowDown reorder + live region
  const list = page.locator('#sortable-list-wrap .dz-list-view')
  await list.focus()
  await page.keyboard.press('Alt+ArrowDown')
  assert.deepEqual(await page.evaluate(() => window.navFixture.listOrder), [
    'two',
    'one',
    'three',
  ])
  const listStatus = await page
    .locator('#sortable-list-wrap .dz-list-view [role="status"]')
    .textContent()
  assert.equal(listStatus, 'one moved to position 2 of 3')

  // 3. Accordion sizes scale monotonically
  const accMetrics = await page.evaluate(() =>
    ['small', 'medium', 'large'].map(size => {
      const trigger = document.querySelector(
        `#acc-${size} .dz-disclosure__trigger`
      )
      const content = document.querySelector(
        `#acc-${size} .dz-disclosure__content`
      )
      const ts = getComputedStyle(trigger)
      const cs = getComputedStyle(content)
      return {
        size,
        triggerFont: parseFloat(ts.fontSize),
        triggerPadTop: parseFloat(ts.paddingTop),
        contentFont: parseFloat(cs.fontSize),
      }
    })
  )
  assert.ok(accMetrics[0].triggerFont < accMetrics[1].triggerFont)
  assert.ok(accMetrics[1].triggerFont < accMetrics[2].triggerFont)
  assert.ok(accMetrics[0].triggerPadTop < accMetrics[1].triggerPadTop)
  assert.ok(accMetrics[1].triggerPadTop < accMetrics[2].triggerPadTop)
  assert.ok(accMetrics[1].contentFont < accMetrics[2].contentFont)

  // 4. Sidebar variant="plain" styling & collapseBelow={768} responsive behavior
  const plainStyle = await page.evaluate(() => {
    const sidebar = document.querySelector('#sb-provider .dz-sidebar')
    const inner = sidebar.querySelector('.dz-sidebar__inner')
    const container = sidebar.querySelector('.dz-sidebar__container')
    return {
      state: sidebar.getAttribute('data-state'),
      innerBg: getComputedStyle(inner).backgroundColor,
      borderRightWidth: getComputedStyle(container).borderRightWidth,
    }
  })
  assert.equal(plainStyle.state, 'expanded')
  assert.equal(plainStyle.innerBg, 'rgba(0, 0, 0, 0)')
  assert.equal(plainStyle.borderRightWidth, '0px')

  await page.setViewportSize({ width: 640, height: 900 })
  await page.waitForFunction(
    () =>
      document
        .querySelector('#sb-provider .dz-sidebar')
        ?.getAttribute('data-state') === 'collapsed'
  )

  await page.setViewportSize({ width: 960, height: 900 })
  await page.waitForFunction(
    () =>
      document
        .querySelector('#sb-provider .dz-sidebar')
        ?.getAttribute('data-state') === 'expanded'
  )

  // 5. markdown.css Shiki dual-theme highlighting & heading scroll-margin-top
  await page.evaluate(() => {
    const article = document.createElement('article')
    article.id = 'md-probe'
    article.className = 'dz-markdown'
    article.innerHTML = `
      <h2 id="intro">Intro</h2>
      <pre class="shiki" style="--shiki-light:#112233;--shiki-dark:#aabbcc;--shiki-light-bg:#f8f9fa;--shiki-dark-bg:#141820"><code><span style="--shiki-light:#223344;--shiki-dark:#ddeeff;background-color:#f8f9fa">const x = 1</span></code></pre>
    `
    document.body.append(article)
  })

  const mdLight = await page.evaluate(() => {
    const h2 = document.getElementById('intro')
    const pre = document.querySelector('#md-probe pre.shiki')
    const span = pre.querySelector('span')
    const defaultMargin = getComputedStyle(h2).scrollMarginTop
    document.documentElement.style.setProperty('--header-height', '56px')
    const withHeader = getComputedStyle(h2).scrollMarginTop
    document.documentElement.style.setProperty(
      '--dz-markdown-scroll-margin-top',
      '96px'
    )
    const withOverride = getComputedStyle(h2).scrollMarginTop
    return {
      defaultMargin,
      withHeader,
      withOverride,
      preBg: getComputedStyle(pre).backgroundColor,
      spanColor: getComputedStyle(span).color,
    }
  })
  assert.equal(mdLight.defaultMargin, '24px')
  assert.equal(mdLight.withHeader, '80px')
  assert.equal(mdLight.withOverride, '96px')
  assert.equal(mdLight.preBg, 'rgb(248, 249, 250)')
  assert.equal(mdLight.spanColor, 'rgb(34, 51, 68)')

  const mdDark = await page.evaluate(() => {
    document.documentElement.setAttribute('data-theme', 'cobalt-dark')
    const pre = document.querySelector('#md-probe pre.shiki')
    const span = pre.querySelector('span')
    return {
      preBg: getComputedStyle(pre).backgroundColor,
      spanColor: getComputedStyle(span).color,
      spanBg: getComputedStyle(span).backgroundColor,
    }
  })
  assert.equal(mdDark.preBg, 'rgb(20, 24, 32)')
  assert.equal(mdDark.spanColor, 'rgb(221, 238, 255)')
  assert.equal(mdDark.spanBg, 'rgba(0, 0, 0, 0)')
})

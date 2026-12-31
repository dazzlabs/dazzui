import assert from 'node:assert/strict'
import { existsSync } from 'node:fs'
import { createRequire } from 'node:module'
import { resolve } from 'node:path'
import test from 'node:test'

import { createElement as h } from 'react'

import {
  CopyButton,
  IconButton,
  Pagination,
  PreferenceRow,
  PreferenceSection,
  SegmentedControl,
  Select,
  Switch,
  SystemIcon,
  TextField,
} from '../dist/index.js'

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

test('Pagination supports localized labels while keeping English defaults', () => {
  const english = renderToStaticMarkup(
    h(Pagination, { pageCount: 5, page: 2, total: 42 })
  )
  assert.match(english, /aria-label="Pagination"/)
  assert.match(english, /aria-label="Previous page"/)
  assert.match(english, /aria-label="Next page"/)
  assert.match(english, /aria-label="Page 2"/)
  assert.match(english, /42 results/)

  const localized = renderToStaticMarkup(
    h(Pagination, {
      pageCount: 5,
      page: 2,
      total: 42,
      labels: {
        navigation: '分页导航',
        previousPage: '上一页',
        nextPage: '下一页',
        page: n => `第 ${n} 页`,
        total: n => `共 ${n} 条`,
      },
    })
  )
  assert.match(localized, /aria-label="分页导航"/)
  assert.match(localized, /aria-label="上一页"/)
  assert.match(localized, /aria-label="下一页"/)
  assert.match(localized, /aria-label="第 2 页"/)
  assert.match(localized, /共 42 条/)

  const compactLocalized = renderToStaticMarkup(
    h(Pagination, {
      pageCount: 5,
      page: 2,
      compact: true,
      labels: {
        compact: (page, count) => `第 ${page} / ${count} 页`,
      },
    })
  )
  assert.match(compactLocalized, /第 2 \/ 5 页/)

  const explicitAria = renderToStaticMarkup(
    h(Pagination, {
      pageCount: 3,
      'aria-label': 'Custom landmark',
      labels: { navigation: 'Ignored when aria-label passed' },
    })
  )
  assert.match(explicitAria, /aria-label="Custom landmark"/)
})

test('CopyButton supports label, copiedLabel, and labels while keeping English defaults', () => {
  const englishIcon = renderToStaticMarkup(h(CopyButton, { value: 'hello' }))
  assert.match(englishIcon, /aria-label="Copy"/)

  const englishButton = renderToStaticMarkup(
    h(CopyButton, { value: 'hello', showLabel: true })
  )
  assert.match(englishButton, />Copy</)

  const customProps = renderToStaticMarkup(
    h(CopyButton, {
      value: 'hello',
      showLabel: true,
      label: '复制',
      copiedLabel: '已复制',
    })
  )
  assert.match(customProps, />复制</)

  const customLabels = renderToStaticMarkup(
    h(CopyButton, {
      value: 'hello',
      labels: { copy: '复制链接', copied: '已复制链接' },
    })
  )
  assert.match(customLabels, /aria-label="复制链接"/)
})

test('PreferenceRow renders zero nested interactive elements when onOpen or href coexists with trailing controls', () => {
  const withOnOpen = renderToStaticMarkup(
    h(
      PreferenceRow,
      { title: 'OpenAI', subtitle: 'GPT-4o', onOpen() {} },
      h(Switch, { 'aria-label': 'Enable OpenAI' }),
      h(
        IconButton,
        { label: 'Remove OpenAI', onClick() {} },
        h(SystemIcon, { name: 'close' })
      )
    )
  )
  assert.match(withOnOpen, /^<div\b[^>]*data-interactive="true"/)
  assert.match(withOnOpen, /<button[^>]*class="dz-preference-row__action"/)
  // Action button closes before trailing controls begin — zero nested <button>.
  const actionCloseIdx = withOnOpen.indexOf('</button>')
  const trailingIdx = withOnOpen.indexOf('dz-preference-row__trailing')
  assert.ok(actionCloseIdx > 0 && actionCloseIdx < trailingIdx)

  const withHref = renderToStaticMarkup(
    h(
      PreferenceRow,
      { title: 'Documentation', href: 'https://example.com' },
      h(
        IconButton,
        { label: 'Copy URL', onClick() {} },
        h(SystemIcon, { name: 'copy' })
      )
    )
  )
  assert.match(withHref, /^<div\b[^>]*data-interactive="true"/)
  const anchorCloseIdx = withHref.indexOf('</a>')
  const hrefTrailingIdx = withHref.indexOf('dz-preference-row__trailing')
  assert.ok(anchorCloseIdx > 0 && anchorCloseIdx < hrefTrailingIdx)
})

test('CopyButton feedback, PreferenceRow wrapTitle, safe onOpen + controls, and narrow responsive stacking work in Chromium', async t => {
  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())

  const { createServer } = requireFromExample('vite')
  const server = await createServer({
    root: resolve(pkgRoot, 'example'),
    cacheDir: 'node_modules/.vite-test-i18n-preferences',
    logLevel: 'silent',
    server: { host: '127.0.0.1', port: 0 },
    plugins: [
      {
        name: 'i18n-preferences-fixture',
        resolveId: id =>
          id === '/i18n-preferences-fixture.js'
            ? '\0i18n-preferences-fixture'
            : undefined,
        load: id =>
          id === '\0i18n-preferences-fixture'
            ? `
          import { createElement as h, useState } from 'react'
          import { createRoot } from 'react-dom/client'
          import { flushSync } from 'react-dom'
          import {
            CopyButton,
            IconButton,
            PreferenceRow,
            PreferenceSection,
            SegmentedControl,
            Select,
            Switch,
            SystemIcon,
            TextField,
          } from '@dazzlabs/dazzui'

          export const events = []
          const host = document.createElement('div')
          host.id = 'fixture-host'
          host.style.cssText = 'position:fixed;left:16px;top:16px;width:520px'
          document.body.append(host)
          const root = createRoot(host)

          function Harness() {
            const [enabled, setEnabled] = useState(false)
            return h(
              'div',
              null,
              h(CopyButton, {
                value: 'sk-123',
                showLabel: true,
                label: '复制密钥',
                copiedLabel: '已复制密钥',
                writeText: async text => {
                  events.push('copy:' + text)
                },
              }),
              h(
                PreferenceSection,
                { variant: 'grouped', label: 'Services' },
                h(
                  PreferenceRow,
                  {
                    id: 'row-coexist',
                    title: 'OpenAI Provider',
                    subtitle: 'GPT-4o',
                    onOpen: () => events.push('open-row'),
                  },
                  h(Switch, {
                    id: 'row-switch',
                    'aria-label': 'Enable OpenAI',
                    checked: enabled,
                    onCheckedChange: next => {
                      setEnabled(next)
                      events.push('switch:' + next)
                    },
                  }),
                  h(
                    IconButton,
                    {
                      id: 'row-delete',
                      label: 'Remove OpenAI',
                      onClick: () => events.push('delete-row'),
                    },
                    h(SystemIcon, { name: 'close' })
                  )
                ),
                h(
                  PreferenceRow,
                  {
                    id: 'row-plain-trailing',
                    title: 'Language',
                    onOpen: () => events.push('open-lang'),
                  },
                  h('span', { id: 'plain-trailing-text' }, '中文')
                ),
                h(PreferenceRow, {
                  id: 'row-wrapped',
                  wrapTitle: true,
                  title: '这是一个非常长的本地化设置项标题用于验证在窄容器下能够自动换行而不是被截断',
                  subtitle: 'Detailed helper text',
                }),
                h(PreferenceRow, {
                  id: 'row-truncated',
                  title: '这是一个非常长的本地化设置项标题用于验证默认保持单行省略',
                }),
                h(
                  PreferenceRow,
                  { id: 'row-textfield', title: 'API Endpoint' },
                  h(TextField, { defaultValue: 'https://api.example.com' })
                ),
                h(
                  PreferenceRow,
                  { id: 'row-select', title: 'Model' },
                  h(Select, {
                    options: [{ value: 'a', label: 'Model A' }],
                    defaultValue: 'a',
                    'aria-label': 'Model',
                  })
                ),
                h(
                  PreferenceRow,
                  { id: 'row-segmented', title: 'Density' },
                  h(SegmentedControl, {
                    items: [
                      { value: 'compact', label: 'Compact' },
                      { value: 'regular', label: 'Regular' },
                    ],
                    defaultValue: 'compact',
                  })
                ),
                h(
                  PreferenceRow,
                  { id: 'row-switch-only', title: 'Auto start' },
                  h(Switch, { 'aria-label': 'Auto start' })
                ),
                h(
                  PreferenceRow,
                  { id: 'row-force-row', title: 'Forced inline', layout: 'row' },
                  h(TextField, { defaultValue: 'inline' })
                ),
                h(
                  PreferenceRow,
                  { id: 'row-force-stack', title: 'Forced stack', layout: 'stack' },
                  h(Switch, { 'aria-label': 'Forced stack' })
                )
              )
            )
          }

          export function mount() {
            events.length = 0
            flushSync(() => root.render(h(Harness)))
          }

          export function setWidth(px) {
            host.style.width = px + 'px'
          }
        `
            : undefined,
      },
    ],
  })
  t.after(() => server.close())

  await server.listen()
  const { port } = server.httpServer.address()
  const page = await browser.newPage({ viewport: { width: 800, height: 1000 } })
  await page.goto(`http://127.0.0.1:${port}/conformance.html`)
  await page.evaluate(async () => {
    document.getElementById('root').style.display = 'none'
    window.prefFixture = await import('/i18n-preferences-fixture.js')
    window.prefFixture.mount()
  })

  // 1. CopyButton localized label + copied feedback
  const copyBtn = page.locator('#fixture-host button', { hasText: '复制密钥' })
  assert.equal(await copyBtn.count(), 1)
  await copyBtn.click()
  await page.waitForFunction(() =>
    document
      .querySelector('#fixture-host button')
      ?.textContent?.includes('已复制密钥')
  )

  // 2. PreferenceRow safe coexistence of onOpen + Switch + IconButton
  const nestedButtons = await page.evaluate(
    () =>
      document.querySelectorAll(
        '#row-coexist button button, #row-coexist button [role="switch"]'
      ).length
  )
  assert.equal(
    nestedButtons,
    0,
    'no interactive control may be nested inside a button'
  )

  await page.getByRole('switch', { name: 'Enable OpenAI' }).click()
  await page.click('#row-delete')
  await page.click('#row-coexist .dz-preference-row__title')
  const trailingBox = await page.locator('#plain-trailing-text').boundingBox()
  await page.mouse.click(
    trailingBox.x + trailingBox.width / 2,
    trailingBox.y + trailingBox.height / 2
  )

  const recordedEvents = await page.evaluate(() => [
    ...window.prefFixture.events,
  ])
  assert.deepEqual(recordedEvents, [
    'copy:sk-123',
    'switch:true',
    'delete-row',
    'open-row',
    'open-lang',
  ])

  // 3. Wide layout (520px): form controls sit horizontally; explicit layout="stack" stacks
  const readRowLayout = id =>
    page.evaluate(rowId => {
      const row = document.getElementById(rowId)
      const text = row
        .querySelector('.dz-preference-row__text')
        .getBoundingClientRect()
      const trailing = row
        .querySelector('.dz-preference-row__trailing')
        .getBoundingClientRect()
      return {
        stacked: trailing.top >= text.bottom - 1,
        trailingWidth: trailing.width,
        rowWidth: row.getBoundingClientRect().width,
      }
    }, id)

  assert.equal((await readRowLayout('row-textfield')).stacked, false)
  assert.equal((await readRowLayout('row-select')).stacked, false)
  assert.equal((await readRowLayout('row-segmented')).stacked, false)
  assert.equal((await readRowLayout('row-switch-only')).stacked, false)
  assert.equal((await readRowLayout('row-force-stack')).stacked, true)

  // 4. Narrow layout (320px): form controls auto-stack below text; Switch and layout="row" stay inline; wrapTitle wraps
  await page.evaluate(() => window.prefFixture.setWidth(320))

  assert.equal((await readRowLayout('row-textfield')).stacked, true)
  assert.equal((await readRowLayout('row-select')).stacked, true)
  assert.equal((await readRowLayout('row-segmented')).stacked, true)
  assert.equal((await readRowLayout('row-switch-only')).stacked, false)
  assert.equal((await readRowLayout('row-force-row')).stacked, false)

  const titleWrapping = await page.evaluate(() => {
    const wrapped = document.querySelector(
      '#row-wrapped .dz-preference-row__title'
    )
    const truncated = document.querySelector(
      '#row-truncated .dz-preference-row__title'
    )
    const wrappedStyle = getComputedStyle(wrapped)
    const truncatedStyle = getComputedStyle(truncated)
    return {
      wrappedWhiteSpace: wrappedStyle.whiteSpace,
      wrappedHeight: wrapped.getBoundingClientRect().height,
      truncatedWhiteSpace: truncatedStyle.whiteSpace,
      truncatedHeight: truncated.getBoundingClientRect().height,
    }
  })
  assert.equal(titleWrapping.wrappedWhiteSpace, 'normal')
  assert.ok(
    titleWrapping.wrappedHeight > titleWrapping.truncatedHeight,
    `expected wrapTitle to span multiple lines (${titleWrapping.wrappedHeight} <= ${titleWrapping.truncatedHeight})`
  )
  assert.equal(titleWrapping.truncatedWhiteSpace, 'nowrap')
})

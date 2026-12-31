import assert from 'node:assert/strict'
import { existsSync, readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, resolve } from 'node:path'
import test from 'node:test'

import { createElement as h } from 'react'

import {
  Button,
  Card,
  CardHeader,
  IconProvider,
  SystemIcon,
  themeInitScript,
  ThemeProvider,
  ThemeToggle,
} from '../dist/index.js'

const pkgRoot = resolve(import.meta.dirname, '..')
const repoRoot = resolve(pkgRoot, '..', '..', '..')
const requireFromExample = createRequire(
  resolve(pkgRoot, 'example', 'package.json')
)
const { renderToStaticMarkup, renderToString } =
  requireFromExample('react-dom/server')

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

test('@dazzlabs/dazzui/tailwind.css is exported and stays aligned with style.css tokens', () => {
  const pkg = JSON.parse(readFileSync(resolve(pkgRoot, 'package.json'), 'utf8'))
  assert.equal(pkg.exports['./tailwind.css'], './src/tailwind.css')
  assert.ok(pkg.files.includes('src/tailwind.css'))

  const styleCss = readFileSync(
    resolve(pkgRoot, 'src', 'generated', 'style.css'),
    'utf8'
  )
  const rootStyle = styleCss.slice(0, styleCss.indexOf('}'))
  const styleVars = new Set(
    [...rootStyle.matchAll(/(--[a-z0-9-]+):/g)].map(match => match[1])
  )

  const tailwindCss = readFileSync(
    resolve(pkgRoot, 'src', 'tailwind.css'),
    'utf8'
  )
  assert.match(
    tailwindCss,
    /@custom-variant\s+dark\s+\(&:where\(\[data-theme\$='-dark'\],\s*\[data-theme\$='-dark'\]\s*\*\)\);/
  )
  assert.match(tailwindCss, /@theme\s+inline\s+reference\s*\{/)

  const mappedTargets = new Set()
  for (const match of tailwindCss.matchAll(
    /(--[a-z0-9-]+):\s*var\((--[a-z0-9-]+)\);/g
  )) {
    const [, twVar, dsVar] = match
    assert.ok(
      styleVars.has(dsVar),
      `tailwind.css maps ${twVar} to unknown token ${dsVar}`
    )
    mappedTargets.add(dsVar)
  }

  for (const dsVar of styleVars) {
    if (
      dsVar.startsWith('--color-') ||
      dsVar.startsWith('--radius-') ||
      dsVar.startsWith('--shadow-')
    ) {
      assert.ok(
        mappedTargets.has(dsVar),
        `tailwind.css is missing canonical token ${dsVar}`
      )
    }
  }
})

test('@dazzlabs/dazzui/tailwind.css compiles with Tailwind v4 and updates live on data-theme changes', async t => {
  let tw
  let requireFromWebsite
  try {
    requireFromWebsite = createRequire(
      resolve(repoRoot, 'website', 'package.json')
    )
    tw = requireFromWebsite('tailwindcss')
  } catch {
    t.skip('tailwindcss not installed in website workspace')
    return
  }

  const tailwindBridge = readFileSync(
    resolve(pkgRoot, 'src', 'tailwind.css'),
    'utf8'
  )
  const compiled = await tw.compile(
    `@import 'tailwindcss' source(none);\n@import '@dazzlabs/dazzui/tailwind.css';\n`,
    {
      loadStylesheet: async id => {
        if (id === 'tailwindcss') {
          const entry = requireFromWebsite.resolve('tailwindcss/index.css')
          return {
            content: readFileSync(entry, 'utf8'),
            base: dirname(entry),
          }
        }
        if (id === '@dazzlabs/dazzui/tailwind.css') {
          return {
            content: tailwindBridge,
            base: resolve(pkgRoot, 'src'),
          }
        }
        throw new Error(`Unexpected stylesheet import: ${id}`)
      },
    }
  )

  const utilities = [
    'bg-surface',
    'bg-surface/80',
    'text-content',
    'border-border',
    'bg-primary-600',
    'rounded-large',
    'shadow-md',
    'font-sans',
    'font-mono',
    'w-sidebar',
    'dark:bg-surface-raised',
  ]
  const compiledCss = compiled.build(utilities)

  // `@theme inline reference` must not emit self-referential `--color-*: var(--color-*)` declarations.
  assert.doesNotMatch(compiledCss, /--color-surface:\s*var\(--color-surface\)/)
  assert.doesNotMatch(compiledCss, /--radius-large:\s*var\(--radius-large\)/)
  assert.doesNotMatch(compiledCss, /--shadow-md:\s*var\(--shadow-md\)/)
  assert.match(compiledCss, /\.bg-surface\s*\{[^}]*var\(--color-surface\)/)
  assert.match(compiledCss, /\.rounded-large\s*\{[^}]*var\(--radius-large\)/)
  assert.match(compiledCss, /\.shadow-md\s*\{[^}]*var\(--shadow-md\)/)
  assert.match(compiledCss, /data-theme\$=['"]-dark['"]/)

  const browser = await launchBrowser()
  if (!browser) return
  t.after(() => browser.close())

  const page = await browser.newPage()
  await page.setContent(`<!doctype html><html><body>
    <div id="box" class="bg-surface text-content rounded-large shadow-md w-sidebar dark:bg-surface-raised">Probe</div>
  </body></html>`)
  await page.addStyleTag({
    path: resolve(pkgRoot, 'src', 'generated', 'style.css'),
  })
  await page.addStyleTag({ content: compiledCss })

  const light = await page.evaluate(() => {
    const el = document.getElementById('box')
    const cs = getComputedStyle(el)
    return {
      bg: cs.backgroundColor,
      color: cs.color,
      radius: cs.borderRadius,
      width: cs.width,
      shadow: cs.boxShadow,
    }
  })
  assert.equal(light.bg, 'rgb(251, 250, 248)')
  assert.equal(light.color, 'rgb(17, 28, 46)')
  assert.equal(light.radius, '12px')
  assert.equal(light.width, '172px')
  assert.notEqual(light.shadow, 'none')

  const dark = await page.evaluate(() => {
    document.documentElement.setAttribute('data-theme', 'cobalt-dark')
    const el = document.getElementById('box')
    const cs = getComputedStyle(el)
    return {
      bg: cs.backgroundColor,
      color: cs.color,
    }
  })
  // dark:bg-surface-raised resolves to cobalt-dark's --color-surface-raised (#3a4858)
  assert.equal(dark.bg, 'rgb(58, 72, 88)')
  assert.equal(dark.color, 'rgb(240, 246, 255)')
})

test('CardHeader renders optional icon and keeps long titles contained without flex overflow', async t => {
  const withoutIcon = renderToStaticMarkup(
    h(CardHeader, { title: 'Billing', description: 'Manage invoices' })
  )
  assert.doesNotMatch(withoutIcon, /dz-card__icon/)
  assert.match(withoutIcon, /dz-card__lead/)

  const withIcon = renderToStaticMarkup(
    h(CardHeader, {
      icon: h(SystemIcon, { name: 'info' }),
      title: 'Billing',
      description: 'Manage invoices',
    })
  )
  assert.match(withIcon, /dz-card__icon/)

  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())

  const markup = renderToStaticMarkup(
    h(
      'div',
      { style: { width: 220, display: 'grid', gridTemplateColumns: '1fr' } },
      h(
        Card,
        { id: 'narrow-card' },
        h(CardHeader, {
          icon: h(SystemIcon, { name: 'info' }),
          title: 'VeryLongUnbreakableProjectIdentifierWithoutSpaces1234567890',
          description:
            'https://example.com/extremely/long/unbreakable/url/path',
          actions: h(Button, { size: 'small' }, 'Edit'),
        })
      )
    )
  )

  const page = await browser.newPage({ viewport: { width: 320, height: 240 } })
  await page.setContent(
    `<!doctype html><html><body style="margin:0">${markup}</body></html>`
  )
  for (const file of ['src/generated/style.css', 'dist/components.css']) {
    await page.addStyleTag({ path: resolve(pkgRoot, file) })
  }

  const metrics = await page.evaluate(() => {
    const card = document.getElementById('narrow-card')
    const lead = card.querySelector('.dz-card__lead')
    const heading = card.querySelector('.dz-card__heading')
    const iconSvg = card.querySelector('.dz-card__icon > svg')
    const actions = card.querySelector('.dz-card__actions')
    const cardRect = card.getBoundingClientRect()
    const actionsRect = actions.getBoundingClientRect()
    const svgRect = iconSvg.getBoundingClientRect()
    return {
      cardScrollWidth: card.scrollWidth,
      cardClientWidth: card.clientWidth,
      cardRight: cardRect.right,
      actionsRight: actionsRect.right,
      leadMinWidth: getComputedStyle(lead).minWidth,
      headingMinWidth: getComputedStyle(heading).minWidth,
      iconWidth: svgRect.width,
      iconHeight: svgRect.height,
    }
  })

  assert.ok(
    metrics.cardScrollWidth <= metrics.cardClientWidth,
    `expected card not to overflow (${metrics.cardScrollWidth} > ${metrics.cardClientWidth})`
  )
  assert.ok(
    metrics.actionsRight <= metrics.cardRight,
    `expected actions to remain inside card (${metrics.actionsRight} > ${metrics.cardRight})`
  )
  assert.equal(metrics.leadMinWidth, '0px')
  assert.equal(metrics.headingMinWidth, '0px')
  assert.equal(metrics.iconWidth, 16)
  assert.equal(metrics.iconHeight, 16)
})

test('ThemeProvider variant persistence & ThemeToggle SSR hydration work with zero flicker or mismatch', async t => {
  // SSR output is deterministic and includes both icons with no data-appearance.
  const ssrHtml = renderToString(
    h(
      ThemeProvider,
      {
        defaultFamily: 'cobalt',
        defaultMode: 'system',
        defaultVariant: 'tinted',
      },
      h(ThemeToggle, { label: 'Switch appearance' })
    )
  )
  assert.match(ssrHtml, /dz-theme-toggle__icon--light/)
  assert.match(ssrHtml, /dz-theme-toggle__icon--dark/)
  assert.doesNotMatch(ssrHtml, /data-appearance=/)

  // Custom icons and IconProvider overrides both render cleanly.
  function CustomSun(props) {
    return h('svg', { ...props, 'data-custom': 'sun', viewBox: '0 0 24 24' })
  }
  function CustomMoon(props) {
    return h('svg', { ...props, 'data-custom': 'moon', viewBox: '0 0 24 24' })
  }
  const overriddenHtml = renderToStaticMarkup(
    h(
      IconProvider,
      { icons: { sun: CustomSun, moon: CustomMoon } },
      h(ThemeProvider, null, h(ThemeToggle))
    )
  )
  assert.match(overriddenHtml, /data-custom="sun"/)
  assert.match(overriddenHtml, /data-custom="moon"/)

  const propIconHtml = renderToStaticMarkup(
    h(
      ThemeProvider,
      null,
      h(ThemeToggle, {
        lightIcon: h('span', { 'data-prop-icon': 'light' }, 'L'),
        darkIcon: h('span', { 'data-prop-icon': 'dark' }, 'D'),
      })
    )
  )
  assert.match(propIconHtml, /data-prop-icon="light"/)
  assert.match(propIconHtml, /data-prop-icon="dark"/)

  const browser = await launchBrowser()
  if (!browser) return t.skip('No Chromium executable available')
  t.after(() => browser.close())

  const { createServer } = requireFromExample('vite')
  const server = await createServer({
    root: resolve(pkgRoot, 'example'),
    cacheDir: 'node_modules/.vite-test-theme-ssr',
    logLevel: 'silent',
    server: { host: '127.0.0.1', port: 0 },
    plugins: [
      {
        name: 'theme-ssr-fixture',
        resolveId: id =>
          id === '/theme-ssr-fixture.js' ? '\0theme-ssr-fixture' : undefined,
        load: id =>
          id === '\0theme-ssr-fixture'
            ? `
          import { createElement as h } from 'react'
          import { hydrateRoot } from 'react-dom/client'
          import { ThemeProvider, ThemeToggle, useTheme } from '@dazzlabs/dazzui'

          export let latestTheme = null
          export const hydrationErrors = []

          function Probe() {
            const ctx = useTheme()
            latestTheme = ctx
            return h(ThemeToggle, { label: 'Switch appearance' })
          }

          export function hydrate() {
            const container = document.getElementById('app')
            hydrateRoot(
              container,
              h(
                ThemeProvider,
                {
                  defaultFamily: 'lime',
                  defaultMode: 'system',
                  defaultVariant: 'tinted',
                  familyStorageKey: 'dz-test-family',
                  modeStorageKey: 'dz-test-mode',
                  variantStorageKey: 'dz-test-variant',
                },
                h(Probe)
              ),
              {
                onRecoverableError(err) {
                  hydrationErrors.push(String(err))
                },
              }
            )
          }
        `
            : undefined,
      },
    ],
  })
  t.after(() => server.close())

  await server.listen()
  const { port } = server.httpServer.address()
  const baseUrl = `http://127.0.0.1:${port}`

  const page = await browser.newPage()
  const consoleErrors = []
  page.on('console', msg => {
    if (msg.type() === 'error') consoleErrors.push(msg.text())
  })
  page.on('pageerror', err => consoleErrors.push(String(err)))

  // Pre-seed localStorage before page load, simulating a returning dark + minimal user.
  await page.addInitScript(() => {
    window.localStorage.setItem('dz-test-family', 'cobalt')
    window.localStorage.setItem('dz-test-mode', 'dark')
    window.localStorage.setItem('dz-test-variant', 'minimal')
  })

  const initScript = themeInitScript({
    defaultFamily: 'lime',
    defaultMode: 'system',
    defaultVariant: 'tinted',
    familyStorageKey: 'dz-test-family',
    modeStorageKey: 'dz-test-mode',
    variantStorageKey: 'dz-test-variant',
  })

  const initialMarkup = renderToString(
    h(
      ThemeProvider,
      {
        defaultFamily: 'lime',
        defaultMode: 'system',
        defaultVariant: 'tinted',
        familyStorageKey: 'dz-test-family',
        modeStorageKey: 'dz-test-mode',
        variantStorageKey: 'dz-test-variant',
      },
      h(ThemeToggle, { label: 'Switch appearance' })
    )
  )

  await page.route(`${baseUrl}/ssr-test`, route =>
    route.fulfill({
      contentType: 'text/html; charset=utf-8',
      body: `<!doctype html><html><head><script>${initScript}</script></head><body><div id="app">${initialMarkup}</div></body></html>`,
    })
  )

  await page.goto(`${baseUrl}/ssr-test`, { waitUntil: 'domcontentloaded' })
  for (const file of ['src/generated/style.css', 'dist/components.css']) {
    await page.addStyleTag({ path: resolve(pkgRoot, file) })
  }

  // Before React hydrates, themeInitScript + CSS must already show the dark-mode (sun) icon.
  const beforeHydration = await page.evaluate(() => ({
    theme: document.documentElement.getAttribute('data-theme'),
    variant: document.documentElement.getAttribute('data-theme-variant'),
    lightDisplay: getComputedStyle(
      document.querySelector('.dz-theme-toggle__icon--light')
    ).display,
    darkDisplay: getComputedStyle(
      document.querySelector('.dz-theme-toggle__icon--dark')
    ).display,
  }))
  assert.equal(beforeHydration.theme, 'cobalt-dark')
  assert.equal(beforeHydration.variant, 'minimal')
  assert.equal(beforeHydration.lightDisplay, 'none')
  assert.notEqual(beforeHydration.darkDisplay, 'none')

  // Hydrate with React and verify zero hydration warnings and zero icon flip.
  await page.evaluate(async () => {
    window.themeFixture = await import('/theme-ssr-fixture.js')
    window.themeFixture.hydrate()
  })
  await page.waitForFunction(
    () =>
      document.querySelector('.dz-theme-toggle')?.dataset.appearance === 'dark'
  )

  const afterHydration = await page.evaluate(() => ({
    theme: document.documentElement.getAttribute('data-theme'),
    variant: document.documentElement.getAttribute('data-theme-variant'),
    ctx: {
      family: window.themeFixture.latestTheme.family,
      mode: window.themeFixture.latestTheme.mode,
      appearance: window.themeFixture.latestTheme.appearance,
      theme: window.themeFixture.latestTheme.theme,
      variant: window.themeFixture.latestTheme.variant,
    },
    hydrationErrors: [...window.themeFixture.hydrationErrors],
    lightDisplay: getComputedStyle(
      document.querySelector('.dz-theme-toggle__icon--light')
    ).display,
    darkDisplay: getComputedStyle(
      document.querySelector('.dz-theme-toggle__icon--dark')
    ).display,
  }))
  assert.deepEqual(afterHydration.hydrationErrors, [])
  assert.deepEqual(consoleErrors, [])
  assert.equal(afterHydration.theme, 'cobalt-dark')
  assert.equal(afterHydration.variant, 'minimal')
  assert.deepEqual(afterHydration.ctx, {
    family: 'cobalt',
    mode: 'dark',
    appearance: 'dark',
    theme: 'cobalt-dark',
    variant: 'minimal',
  })
  assert.equal(afterHydration.lightDisplay, 'none')
  assert.notEqual(afterHydration.darkDisplay, 'none')

  // Click ThemeToggle -> flips to light mode and persists to localStorage.
  await page.click('.dz-theme-toggle')
  await page.waitForFunction(
    () =>
      document.querySelector('.dz-theme-toggle')?.dataset.appearance === 'light'
  )
  const afterToggle = await page.evaluate(() => ({
    theme: document.documentElement.getAttribute('data-theme'),
    storedMode: window.localStorage.getItem('dz-test-mode'),
    lightDisplay: getComputedStyle(
      document.querySelector('.dz-theme-toggle__icon--light')
    ).display,
    darkDisplay: getComputedStyle(
      document.querySelector('.dz-theme-toggle__icon--dark')
    ).display,
  }))
  assert.equal(afterToggle.theme, 'cobalt-light')
  assert.equal(afterToggle.storedMode, 'light')
  assert.notEqual(afterToggle.lightDisplay, 'none')
  assert.equal(afterToggle.darkDisplay, 'none')

  // setVariant('tinted') removes data-theme-variant and persists 'tinted'.
  await page.evaluate(() => {
    window.themeFixture.latestTheme.setVariant('tinted')
  })
  await page.waitForFunction(
    () => !document.documentElement.hasAttribute('data-theme-variant')
  )
  const afterVariantTinted = await page.evaluate(() => ({
    variant: window.themeFixture.latestTheme.variant,
    storedVariant: window.localStorage.getItem('dz-test-variant'),
  }))
  assert.equal(afterVariantTinted.variant, 'tinted')
  assert.equal(afterVariantTinted.storedVariant, 'tinted')

  // Cross-tab storage event updates variant back to 'minimal'.
  await page.evaluate(() => {
    window.dispatchEvent(
      new StorageEvent('storage', {
        key: 'dz-test-variant',
        newValue: 'minimal',
      })
    )
  })
  await page.waitForFunction(
    () =>
      document.documentElement.getAttribute('data-theme-variant') === 'minimal'
  )
  const afterStorageSync = await page.evaluate(
    () => window.themeFixture.latestTheme.variant
  )
  assert.equal(afterStorageSync, 'minimal')
})

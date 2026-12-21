import assert from 'node:assert/strict'
import { test } from 'node:test'
import { fileURLToPath } from 'node:url'
import { chromium } from 'playwright'
import { createServer } from 'vite'
import { palettes } from '../../../../../ds/scripts/themes.mjs'

test('gallery lazily applies the selected Omarchy palette and local CSS', async t => {
  const server = await createServer({
    root: fileURLToPath(new URL('..', import.meta.url)),
    cacheDir: 'node_modules/.vite-test-omarchy',
    logLevel: 'silent',
    server: { host: '127.0.0.1', port: 0 },
  })
  t.after(() => server.close())
  await server.listen()
  const browser = await chromium.launch({
    executablePath: process.env.DAZZUI_CHROMIUM_EXECUTABLE || undefined,
  })
  t.after(() => browser.close())
  const page = await browser.newPage()
  const sheets = []
  page.on('request', request => {
    const path = new URL(request.url()).pathname
    if (path.includes('/omarchy/') && path.endsWith('.css'))
      sheets.push(path.split('/').pop())
  })
  await page.goto(server.resolvedUrls.local[0])
  const palette = palettes.find(item => item.name === 'omarchy-tokyo-night')
  const tokyo = page.locator('.gk-themes__tile[aria-label="Tokyo Night"]')
  await tokyo.waitFor()
  assert.deepEqual(sheets, [])
  await tokyo.click()
  const surface = value =>
    page.waitForFunction(
      expected =>
        getComputedStyle(document.documentElement)
          .getPropertyValue('--color-surface')
          .trim() === expected,
      value
    )
  await page.waitForFunction(
    expected =>
      getComputedStyle(document.documentElement)
        .getPropertyValue('--omarchy-accent')
        .trim() === expected,
    palette.accent
  )
  assert.deepEqual(sheets, ['tokyo-night.css'])
  await surface(palette.background)
  const input = page.locator('.gk-themes input[accept=".css"]')
  await input.setInputFiles({
    name: 'local.css',
    mimeType: 'text/css',
    buffer: Buffer.from(':root { --color-surface: #123456; }'),
  })
  await surface('#123456')
  await page.getByRole('button', { name: 'Remove CSS' }).click()
  await surface(palette.background)
  await page.locator('.gk-themes__tile[aria-label="Bright"]').click()
  await page.waitForFunction(
    () =>
      !getComputedStyle(document.documentElement).getPropertyValue(
        '--omarchy-accent'
      )
  )
})

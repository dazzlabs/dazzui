import { fileURLToPath } from 'node:url'
import { chromium } from 'playwright'
import { createServer } from 'vite'

/** Exercise the actual example in the collector, without the gallery shell. */
export async function desktopScene(t, story) {
  const server = await createServer({
    root: fileURLToPath(new URL('..', import.meta.url)),
    cacheDir: 'node_modules/.vite-test-' + story,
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
  await page.goto(
    new URL('conformance.html', server.resolvedUrls.local[0]).href
  )
  await page.waitForFunction(() => window.conformance)
  const show = (scene, theme = 'cobalt-light') =>
    page.evaluate(
      ([id, theme]) => window.conformance.show(id, theme),
      [story + '/' + scene, theme]
    )
  return { page, show }
}

import fs from 'node:fs'
import path from 'node:path'
import { createRequire } from 'node:module'
import { fileURLToPath, pathToFileURL } from 'node:url'

export const REPO = fileURLToPath(new URL('../../', import.meta.url))
export const EXAMPLE = path.join(REPO, 'packages/js/dazzui/example')

/** Shared browser-side CSS color string -> `#AARRGGBB` helper for reference fixtures. */
export const RGBA_SNIPPET = `const rgba = value => {
  const rgb = /^rgba?\\(([^)]+)\\)$/.exec(value), srgb = /^color\\(srgb ([^)]+)\\)$/.exec(value)
  if (!rgb && !srgb) throw new Error('Unsupported CSS color: ' + value)
  const parts = (rgb ?? srgb)[1].split(/[\\s,/]+/).filter(Boolean)
  const c = parts.slice(0, 3).map(n => Math.round(parseFloat(n) * (n.endsWith('%') ? 2.55 : srgb ? 255 : 1)))
  c.push(parts.length === 4 ? Math.round(parseFloat(parts[3]) * (parts[3].endsWith('%') ? 2.55 : 255)) : 255)
  return '#' + [c[3], ...c.slice(0, 3)].map(n => n.toString(16).padStart(2, '0')).join('').toUpperCase()
}`

const DEFAULT_HTML =
  '<!doctype html><html><head><meta charset="utf-8"></head><body><div id="root"></div><script type="module" src="./reference.mjs"></script></body></html>'

/**
 * Run a HarmonyOS-vs-React Playwright reference verification script against an
 * isolated Vite fixture in `packages/js/dazzui/example/.build/harmony-<name>`.
 */
export async function withReferenceBrowser(
  {
    name,
    defaultDir,
    argvDir = process.argv[2],
    fixtureScript,
    html = DEFAULT_HTML,
    useVite = true,
    ensureDir = false,
  },
  run
) {
  const require = createRequire(path.join(EXAMPLE, 'package.json'))
  const { chromium } = require('playwright')
  const directory = path.resolve(argvDir ?? defaultDir)
  if (ensureDir) fs.mkdirSync(directory, { recursive: true })

  let server
  let url
  if (useVite) {
    const fixture = path.join(EXAMPLE, '.build', `harmony-${name}`)
    fs.mkdirSync(fixture, { recursive: true })
    fs.writeFileSync(path.join(fixture, 'index.html'), html)
    fs.writeFileSync(path.join(fixture, 'reference.mjs'), fixtureScript)
    const { createServer } = await import(
      pathToFileURL(require.resolve('vite')).href
    )
    server = await createServer({
      root: EXAMPLE,
      logLevel: 'warn',
      server: { host: '127.0.0.1', port: 0 },
    })
    await server.listen()
    url = new URL(
      `.build/harmony-${name}/index.html`,
      server.resolvedUrls.local[0]
    ).href
  }

  let browser
  try {
    browser = await chromium.launch({
      executablePath: process.env.DAZZUI_CHROMIUM_EXECUTABLE || undefined,
    })
    const openPage = async (options = {}) => {
      const page = await browser.newPage(options)
      const errors = []
      page.on('pageerror', error => errors.push(error.message))
      if (url) await page.goto(url)
      return { page, errors }
    }
    const readJSON = filename =>
      JSON.parse(fs.readFileSync(path.join(directory, filename), 'utf8'))
    const writeJSON = (filename, data) =>
      fs.writeFileSync(
        path.join(directory, filename),
        JSON.stringify(data, null, 2)
      )
    return await run({
      directory,
      browser,
      url,
      openPage,
      readJSON,
      writeJSON,
    })
  } finally {
    await browser?.close()
    await server?.close()
  }
}

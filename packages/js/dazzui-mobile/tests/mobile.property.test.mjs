import assert from 'node:assert/strict'
import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { resolve } from 'node:path'
import test from 'node:test'

const pkgRoot = resolve(import.meta.dirname, '..')
const mobileCssPath = resolve(pkgRoot, 'src', 'generated', 'mobile.css')
const componentsCssPath = resolve(pkgRoot, 'dist', 'components.css')

const DRAWN_FAMILIES = [
  'lime',
  'cobalt',
  'frost',
  'graphite',
  'ember',
  'nocturne',
]
const APPEARANCES = ['light', 'dark']
const PLATFORMS = ['ios', 'android']

// Runtime-injected CSS custom properties owned by Base UI or JS layout hooks.
const RUNTIME_VARS = new Set([
  '--collapsible-panel-height',
  '--transform-origin',
  '--dzm-refresh-pull',
  '--active-tab-left',
  '--active-tab-width',
  '--available-height',
  '--available-width',
])

const requireFromExample = createRequire(
  resolve(pkgRoot, '..', 'dazzui', 'example', 'package.json')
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

function stripComments(css) {
  return css.replace(/\/\*[\s\S]*?\*\//g, '')
}

function collectSourceCssFiles() {
  const dirs = [
    resolve(pkgRoot, 'src', 'styles'),
    resolve(pkgRoot, 'src', 'components'),
  ]
  const files = []
  for (const dir of dirs) {
    for (const name of readdirSync(dir)) {
      if (name.endsWith('.css')) files.push(resolve(dir, name))
    }
  }
  return files
}

test('BP7 zero :root leaks across mobile.css, source styles, and built components.css', () => {
  const files = [mobileCssPath, ...collectSourceCssFiles()]
  if (existsSync(componentsCssPath)) files.push(componentsCssPath)

  for (const file of files) {
    const cleaned = stripComments(readFileSync(file, 'utf8'))
    assert.equal(
      /:root\b/.test(cleaned),
      false,
      `${file} must not declare any :root rule`
    )
  }
})

test('BP7 no transition on backdrop-filter in mobile stylesheets', () => {
  const files = [...collectSourceCssFiles()]
  if (existsSync(componentsCssPath)) files.push(componentsCssPath)

  for (const file of files) {
    const cleaned = stripComments(readFileSync(file, 'utf8'))
    const transitions = cleaned.match(/transition\s*:[^;}]+/gi) ?? []
    for (const decl of transitions) {
      assert.equal(
        /backdrop-filter/i.test(decl),
        false,
        `${file} must not transition backdrop-filter: ${decl}`
      )
    }
  }
})

test('BP7 var(--*) closure across mobile.css and components.css', () => {
  assert.ok(existsSync(mobileCssPath), 'src/generated/mobile.css must exist')
  assert.ok(
    existsSync(componentsCssPath),
    'dist/components.css must exist (run pnpm components first)'
  )

  const combined =
    stripComments(readFileSync(mobileCssPath, 'utf8')) +
    '\n' +
    stripComments(readFileSync(componentsCssPath, 'utf8'))

  const declared = new Set()
  for (const match of combined.matchAll(/(--[a-z0-9-]+)\s*:/gi)) {
    declared.add(match[1])
  }

  const missing = new Set()
  for (const match of combined.matchAll(/var\(\s*(--[a-z0-9-]+)\s*([,)])/gi)) {
    const [, name, delim] = match
    if (delim === ')' && !declared.has(name) && !RUNTIME_VARS.has(name)) {
      missing.add(name)
    }
  }

  assert.deepEqual([...missing], [], 'Unresolved mobile CSS custom properties')
})

test('BP7 all 6 drawn families x 2 appearances x 2 platforms compute valid colors with 0 :root leaks', async t => {
  const browser = await launchBrowser()
  if (!browser) {
    t.skip('No Chromium executable available')
    return
  }
  t.after(() => browser.close())

  assert.ok(
    existsSync(componentsCssPath),
    'dist/components.css must exist (run pnpm components first)'
  )
  const css =
    readFileSync(mobileCssPath, 'utf8') +
    '\n' +
    readFileSync(componentsCssPath, 'utf8')

  const page = await browser.newPage({ reducedMotion: 'reduce' })
  t.after(() => page.close())

  await page.setContent(`<style>${css}</style><div id="host"></div>`)

  const failures = await page.evaluate(
    ({ families, appearances, platforms }) => {
      const errors = []
      const rootStyle = getComputedStyle(document.documentElement)
      for (const prop of rootStyle) {
        if (/^--(color-|m3-|ios-|dzm-)/.test(prop)) {
          errors.push(`:root leaked custom property ${prop}`)
        }
      }

      const rgbRe = /^rgba?\(\s*\d+/i
      const parseLum = str => {
        const m = str.match(/rgba?\(([^)]+)\)/i)
        if (!m) return -1
        const [r, g, b] = m[1]
          .replace(/\//g, ' ')
          .split(/[\s,]+/)
          .filter(Boolean)
          .map(Number)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
      }

      const host = document.getElementById('host')
      const probe = document.createElement('i')

      for (const family of families) {
        const bgLum = { ios: {}, android: {} }
        for (const appearance of appearances) {
          for (const platform of platforms) {
            host.innerHTML = `<div class="dzm-theme" data-family="${family}" data-appearance="${appearance}" data-platform="${platform}"></div>`
            const theme = host.firstElementChild
            theme.appendChild(probe)
            const style = getComputedStyle(theme)
            const bg = style.backgroundColor
            const fg = style.color

            if (!rgbRe.test(bg)) {
              errors.push(
                `${family}/${appearance}/${platform}: invalid bg ${bg}`
              )
            }
            if (!rgbRe.test(fg)) {
              errors.push(
                `${family}/${appearance}/${platform}: invalid fg ${fg}`
              )
            }
            if (bg === fg) {
              errors.push(
                `${family}/${appearance}/${platform}: degenerate bg === fg (${bg})`
              )
            }
            bgLum[platform][appearance] = parseLum(bg)

            const requiredVars =
              platform === 'ios'
                ? [
                    '--dzm-background',
                    '--dzm-ink',
                    '--color-accent',
                    '--color-accent-danger',
                    '--ios-tint',
                    '--ios-label',
                    '--ios-destructive',
                    '--ios-grouped-cell',
                  ]
                : [
                    '--dzm-background',
                    '--dzm-ink',
                    '--color-accent',
                    '--color-accent-danger',
                    '--m3-primary',
                    '--m3-surface',
                    '--m3-on-surface',
                    '--m3-error',
                  ]

            for (const token of requiredVars) {
              probe.style.color = ''
              probe.style.color = `var(${token})`
              const resolved = getComputedStyle(probe).color
              const raw = style.getPropertyValue(token).trim()
              if (!raw || !rgbRe.test(resolved)) {
                errors.push(
                  `${family}/${appearance}/${platform}: ${token} unresolved (raw="${raw}", computed="${resolved}")`
                )
              }
            }
          }
        }

        for (const platform of platforms) {
          if (!(bgLum[platform].light > bgLum[platform].dark)) {
            errors.push(
              `${family}/${platform}: light bg (${bgLum[platform].light}) must be brighter than dark bg (${bgLum[platform].dark})`
            )
          }
        }
      }
      return errors
    },
    { families: DRAWN_FAMILIES, appearances: APPEARANCES, platforms: PLATFORMS }
  )

  assert.deepEqual(failures, [])
})

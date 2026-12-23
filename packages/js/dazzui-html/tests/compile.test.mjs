import assert from 'node:assert/strict'
import { existsSync, readFileSync } from 'node:fs'
import { resolve } from 'node:path'
import test from 'node:test'

import { compile, DRAWN_THEMES, ROOT } from '../scripts/compile.mjs'

const pkgRoot = resolve(import.meta.dirname, '..')
const skillRoot = resolve(pkgRoot, '..', '..', '..', 'skills', 'dazzui-html')

test('compiles valid CSS and minified CSS', () => {
  const { css, min, manifest, components } = compile()
  assert.ok(css.length > 10_000, 'css should be non-trivial')
  assert.ok(
    min.length > 5_000 && min.length < css.length,
    'min should shrink css'
  )
  assert.equal(manifest.root, ROOT)
  assert.ok(Object.keys(manifest.slots).length >= 70)
  assert.equal(
    Object.keys(components).length,
    Object.keys(manifest.slots).length
  )
})

test('does not leak rules onto :root', () => {
  const { css, min } = compile()
  assert.equal(/:root\b/.test(css), false, 'readable CSS must not target :root')
  assert.equal(/:root\b/.test(min), false, 'minified CSS must not target :root')
  assert.ok(css.includes('[data-dazzui]'), 'CSS must scope to [data-dazzui]')
  assert.ok(
    css.includes('[data-dazzui-ignore]'),
    'CSS must honor [data-dazzui-ignore]'
  )
})

test('includes only the 6 drawn theme families (12 light/dark themes)', () => {
  const { css, manifest } = compile()
  assert.deepEqual(manifest.context['data-theme'], DRAWN_THEMES)

  for (const theme of DRAWN_THEMES) {
    if (theme === 'lime-light') continue
    assert.ok(
      css.includes(`[data-dazzui][data-theme='${theme}']`),
      `expected selector for drawn theme ${theme}`
    )
  }

  assert.doesNotMatch(css, /omarchy-/)
  for (const [, theme] of css.matchAll(/\[data-theme=['"]([^'"]+)['"]\]/g)) {
    assert.ok(DRAWN_THEMES.includes(theme), 'unexpected theme ' + theme)
  }
  assert.deepEqual(manifest.context['data-theme-variant'], [
    'tinted',
    'minimal',
  ])
  assert.ok(
    css.includes("[data-dazzui][data-theme-variant='minimal']"),
    'expected scoped minimal light variant selector'
  )
  assert.ok(
    css.includes(
      "[data-dazzui][data-theme$='-dark'][data-theme-variant='minimal']"
    ),
    'expected scoped minimal dark variant selector'
  )
})

test('compiles shared React CSS without leaking .dz-* selectors', () => {
  const { css, min } = compile()
  assert.equal(
    /\.dz-[a-z0-9_-]+/i.test(css),
    false,
    'no .dz-* classes may remain in CSS'
  )
  assert.equal(
    /\.dz-[a-z0-9_-]+/i.test(min),
    false,
    'no .dz-* classes may remain in minified CSS'
  )
  assert.ok(
    css.includes('--control-surface'),
    'must preserve ds control state machine'
  )
  assert.ok(
    css.includes('--base-color-white'),
    'must retain base colors referenced by control.css'
  )
  assert.ok(
    css.includes('--wash-surface'),
    'must include compiled React card/callout washes'
  )
  assert.ok(
    css.includes('--switch-medium-width'),
    'must include compiled React switch geometry'
  )
  assert.equal(
    /:where\(a\)/.test(css),
    false,
    'React BEM child classes must stay scoped and never leak onto bare a'
  )
  assert.equal(
    /:where\(\)/.test(css),
    false,
    'compiled CSS must never contain empty :where() selectors'
  )
})

test('skill bundle stays in sync with compiled output', () => {
  const { min, manifest } = compile()
  const skillMin = resolve(skillRoot, 'assets', 'dazzui-html.min.css')
  const skillManifest = resolve(skillRoot, 'references', 'manifest.json')

  assert.ok(
    existsSync(skillMin),
    'skills/dazzui-html/assets/dazzui-html.min.css must exist'
  )
  assert.equal(readFileSync(skillMin, 'utf8'), min)
  assert.equal(
    readFileSync(skillManifest, 'utf8'),
    JSON.stringify(manifest, null, 2) + '\n'
  )
})

test('showcase.html renders every slot declared in manifest.json', () => {
  const { manifest } = compile()
  const showcasePath = resolve(pkgRoot, 'showcase.html')
  assert.ok(existsSync(showcasePath), 'showcase.html must exist')
  const html = readFileSync(showcasePath, 'utf8')
  for (const name of Object.keys(manifest.slots)) {
    assert.ok(
      html.includes(`data-showcase-slot="${name}"`),
      `showcase.html must render slot "${name}"`
    )
  }
})

test('offline showcase pairs themes and resolves native interaction targets', () => {
  const html = readFileSync(resolve(pkgRoot, 'showcase.html'), 'utf8')
  assert.doesNotMatch(html, /<script\b|<link\b/i)
  const body = html.slice(html.indexOf('<body'))
  const themes = [...body.matchAll(/data-theme="([^"]+)" class="sample"/g)]
  assert.deepEqual(
    themes.map(match => match[1]),
    DRAWN_THEMES
  )

  const ids = [...body.matchAll(/\bid="([^"]+)"/g)].map(match => match[1])
  const targets = new Set(ids)
  assert.equal(targets.size, ids.length, 'duplicate showcase ID')
  for (const [, id] of body.matchAll(
    /\b(?:href="#|(?:commandfor|popovertarget|for|aria-describedby|aria-labelledby)=")([^"]+)"/g
  )) {
    assert.ok(targets.has(id), 'Missing showcase target ' + id)
  }
})

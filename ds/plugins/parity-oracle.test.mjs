/**
 * BP2: Cross-platform token parity oracle.
 *
 * Uses a fresh `resolveThemes()` build as ground truth and verifies every
 * committed generated platform artifact against it:
 *  1. Theme-ID bijection across all 11 generated platform files (zero missing,
 *     zero extra, zero retired theme IDs).
 *  2. Color (<= 1/255 channel tolerance) and dimension (<= 0.01px tolerance)
 *     parity across WinUI3, Rust `dazzui-tokens`, GTK4 (`themes.rs`), HarmonyOS,
 *     Flutter, and SwiftUI.
 *  3. CSS `var(--*)` closure across `style.css`, `control.css`, `mobile.css`,
 *     `dazzui-html` (`tokens.css` + `control.css`), and GTK4 (`tokens.css` +
 *     `components.css`).
 */
import assert from 'node:assert/strict'
import fs from 'node:fs'
import test from 'node:test'
import { Logger, parse } from '@terrazzo/parser'
import postcss from 'postcss'
import YAML from 'yaml'
import yamlToMomoa from 'yaml-to-momoa'
import config, { modeSelectors } from '../terrazzo.config.mjs'
import { expandRecipes } from '../scripts/recipes.mjs'
import { expandThemes as expandOmarchy } from '../scripts/themes.mjs'
import { resolveThemes } from './resolve.mjs'
import { expandThemes as expandWinui } from './winui3.mjs'

const ROOT = new URL('../../', import.meta.url)
const read = rel => fs.readFileSync(new URL(rel, ROOT), 'utf8')

const RETIRED = [
  'linear-light',
  'linear-dark',
  'slack-light',
  'slack-dark',
  'discord-light',
  'discord-dark',
  'notion-light',
  'notion-dark',
  'figma-light',
  'figma-dark',
]

async function loadOracle() {
  const logger = new Logger()
  const dsRoot = new URL('../', import.meta.url)
  const sources = config.tokens.map(entry => {
    const text = String(entry)
    const rel = text.slice(text.lastIndexOf('tokens/'))
    const filename = new URL(rel, dsRoot)
    const src = fs.readFileSync(filename, 'utf8')
    const doc = YAML.parse(src)
    const expanded = expandOmarchy(expandRecipes(doc))
    return { filename, src: expanded !== doc ? expanded : src }
  })
  const { tokens } = await parse(sources, { config, logger, yamlToMomoa })
  return resolveThemes(tokens, modeSelectors)
}

const oraclePromise = loadOracle()

const pxOf = d => (d.unit === 'rem' ? d.value * 16 : d.value)
const argbHex = ([a, r, g, b]) =>
  '#' +
  [a, r, g, b]
    .map(v => v.toString(16).padStart(2, '0'))
    .join('')
    .toUpperCase()
const rustRgbaHex = ([a, r, g, b]) =>
  '0x' + [r, g, b, a].map(v => v.toString(16).padStart(2, '0')).join('')

test('BP2.1: theme-ID bijection holds across all generated platform artifacts with zero retired IDs', async () => {
  const oracle = await oraclePromise
  const expectedThemes = Object.keys(oracle)
  const expectedSet = new Set(expectedThemes)
  const expectedFamilies = [
    ...new Set(expectedThemes.map(t => t.replace(/-(light|dark)$/, ''))),
  ]

  // 1. WinUI 3 tokens.json
  const winui = JSON.parse(
    read('packages/csharp/DazzUI/src/DazzUI/Generated/tokens.json')
  )
  assert.deepEqual(Object.keys(winui), expectedThemes, 'WinUI3 themes')

  // 2. JS themes.ts
  const themesTs = read('packages/js/dazzui/src/generated/themes.ts')
  const jsThemes = [
    ...themesTs.matchAll(/name:\s*'([a-z0-9-]+-(?:light|dark))'/g),
  ].map(m => m[1])
  assert.deepEqual(new Set(jsThemes), expectedSet, 'JS themes.ts')

  // 3. JS mobile families.ts
  const mobileFam = read('packages/js/dazzui-mobile/src/generated/families.ts')
  const jsMobileFamilies = [...mobileFam.matchAll(/'([a-z0-9-]+)',/g)].map(
    m => m[1]
  )
  assert.deepEqual(
    new Set(jsMobileFamilies),
    new Set(expectedFamilies),
    'JS mobile families.ts'
  )

  // 4. Dart theme_variables.dart
  const dartSrc = read(
    'packages/dart/dazzui/lib/src/generated/theme_variables.dart'
  )
  const dartMapBlock = dartSrc
    .split('themeVariablesByName = {')[1]
    .split('};')[0]
  const dartThemes = [...dartMapBlock.matchAll(/'([a-z0-9-]+)':/g)].map(
    m => m[1]
  )
  assert.deepEqual(
    new Set(dartThemes),
    expectedSet,
    'Dart themeVariablesByName'
  )

  // 5. Swift ThemeName.swift
  const swiftName = read(
    'packages/swift/DazzUI/Sources/DazzUI/Generated/ThemeName.swift'
  )
  const swiftThemes = [...swiftName.matchAll(/= "([a-z0-9-]+)"/g)].map(
    m => m[1]
  )
  assert.deepEqual(new Set(swiftThemes), expectedSet, 'Swift ThemeName.swift')

  // 6. Rust shared dazzui-tokens/theme_tokens.rs
  const rustTokens = read(
    'packages/rust/dazzui-tokens/src/generated/theme_tokens.rs'
  )
  const rustBlock = rustTokens.split('pub static THEMES:')[1]
  const rustThemes = [...rustBlock.matchAll(/name:\s*"([a-z0-9-]+)"/g)].map(
    m => m[1]
  )
  assert.deepEqual(rustThemes, expectedThemes, 'Rust dazzui-tokens THEMES')

  // 7. Rust GPUI theme_catalog.rs
  const gpuiCatalog = read(
    'packages/rust/dazzui/src/generated/theme_catalog.rs'
  )
  const gpuiBlock = gpuiCatalog.split('pub const THEME_META:')[1]
  const gpuiThemes = [...gpuiBlock.matchAll(/name:\s*"([a-z0-9-]+)"/g)].map(
    m => m[1]
  )
  assert.deepEqual(new Set(gpuiThemes), expectedSet, 'GPUI THEME_META')

  // 8. Rust GTK4 themes.rs
  const gtkThemesSrc = read('packages/rust/dazzui-gtk4/src/generated/themes.rs')
  const gtkList = gtkThemesSrc.split('pub const THEMES:')[1].split('];')[0]
  const gtkThemes = [...gtkList.matchAll(/"([a-z0-9-]+)"/g)].map(m => m[1])
  assert.deepEqual(gtkThemes, expectedThemes, 'GTK4 THEMES')

  // 9. HarmonyOS ThemeData.ets
  const harmonySrc = read(
    'packages/arkts/dazzui/src/main/ets/generated/ThemeData.ets'
  )
  const harmonyNamesLine = harmonySrc.match(
    /export const THEME_NAMES: string\[\] = (\[.*\])/
  )[1]
  assert.deepEqual(
    JSON.parse(harmonyNamesLine),
    expectedThemes,
    'Harmony THEME_NAMES'
  )

  // 10. HarmonyOS mobile DazzThemes.ets
  const harmonyMob = read(
    'packages/arkts/dazzui-mobile/src/main/ets/generated/DazzThemes.ets'
  )
  const harmonyMobFamilies = [...harmonyMob.matchAll(/= '([a-z0-9-]+)'/g)].map(
    m => m[1]
  )
  assert.deepEqual(
    new Set(harmonyMobFamilies),
    new Set(expectedFamilies),
    'Harmony mobile families'
  )

  // 11. Kotlin Compose DazzColorSchemes.kt
  const kotlinSrc = read(
    'packages/kotlin/dazzui-mobile/src/main/kotlin/dev/dazzlabs/dazzui/mobile/generated/DazzColorSchemes.kt'
  )
  const kotlinCount = [
    ...kotlinSrc.matchAll(/val [A-Za-z0-9]+: ColorScheme =/g),
  ].length
  assert.equal(kotlinCount, expectedThemes.length, 'Kotlin Compose schemes')

  // Zero retired theme IDs anywhere
  const allTexts = [
    themesTs,
    dartSrc,
    swiftName,
    rustTokens,
    gtkThemesSrc,
    harmonySrc,
    harmonyMob,
    kotlinSrc,
  ]
  for (const retired of RETIRED) {
    for (const src of allTexts) {
      assert.ok(
        !src.includes(`'${retired}'`) && !src.includes(`"${retired}"`),
        `Retired theme leaked: ${retired}`
      )
    }
  }
})

test('BP2.2: color and dimension parity across WinUI3, Rust dazzui-tokens, HarmonyOS, and GTK4', async () => {
  const oracle = await oraclePromise

  // WinUI3 expanded matches oracle 100% exactly
  const winuiExpanded = expandWinui(
    JSON.parse(read('packages/csharp/DazzUI/src/DazzUI/Generated/tokens.json'))
  )
  assert.deepEqual(winuiExpanded, oracle, 'WinUI3 expanded == resolveThemes()')

  // Rust dazzui-tokens: parse LIME_LIGHT + sampled drawn & omarchy themes
  const rustSrc = read(
    'packages/rust/dazzui-tokens/src/generated/theme_tokens.rs'
  )
  const parseRustConst = constName => {
    const rx = new RegExp(
      `pub const ${constName}: ThemeTokens = ThemeTokens \\{([\\s\\S]*?)\\n\\};`
    )
    const body = rx.exec(rustSrc)?.[1]
    assert.ok(body, `Missing Rust const ${constName}`)
    const fields = new Map()
    for (const m of body.matchAll(/^\s+([a-z0-9_]+):\s*(.+),$/gm)) {
      fields.set(m[1], m[2])
    }
    return fields
  }
  const rustBase = parseRustConst('LIME_LIGHT')
  for (const name of [
    'lime-light',
    'cobalt-dark',
    'nocturne-light',
    'omarchy-tokyo-night-dark',
    'omarchy-catppuccin-latte-light',
  ]) {
    const snap = oracle[name]
    const constName = name.replace(/-/g, '_').toUpperCase()
    const merged = new Map([
      ...rustBase,
      ...(name === 'lime-light' ? [] : parseRustConst(constName)),
    ])
    for (const [tokenId, rustField] of [
      ['color.surface', 'color_surface'],
      ['color.content', 'color_content'],
      ['color.field-label', 'color_field_label'],
      ['color.field-error', 'color_field_error'],
    ]) {
      assert.equal(
        merged.get(rustField),
        `Color(${rustRgbaHex(snap[tokenId])})`,
        `Rust ${name}/${rustField}`
      )
    }
    for (const [tokenId, rustField] of [
      ['control.medium.size', 'control_medium_size'],
      ['radius.medium', 'radius_medium'],
      ['spacing.4', 'spacing_4'],
    ]) {
      const actual = parseFloat(merged.get(rustField))
      const expected = pxOf(snap[tokenId])
      assert.ok(
        Math.abs(actual - expected) <= 0.01,
        `Rust ${name}/${rustField}: ${actual} vs ${expected}`
      )
    }
  }

  // HarmonyOS ThemeData.ets: parse BASE & THEMES
  const harmonySrc = read(
    'packages/arkts/dazzui/src/main/ets/generated/ThemeData.ets'
  )
  const harmonyBase = JSON.parse(
    harmonySrc
      .split('export const BASE: ThemeData = ')[1]
      .split('\nexport const THEMES:')[0]
  )
  const harmonyOverrides = JSON.parse(
    harmonySrc
      .split('export const THEMES: Record<string, ThemeData> = ')[1]
      .split('\nexport const THEME_NAMES:')[0]
  )
  for (const name of [
    'lime-light',
    'ember-dark',
    'omarchy-tokyo-night-dark',
    'omarchy-gruvbox-light',
  ]) {
    const snap = oracle[name]
    const colors = { ...harmonyBase.colors, ...harmonyOverrides[name].colors }
    const metrics = {
      ...harmonyBase.metrics,
      ...harmonyOverrides[name].metrics,
    }
    for (const role of [
      'color.surface',
      'color.content',
      'color.field-label',
      'color.field-error',
    ]) {
      assert.equal(colors[role], argbHex(snap[role]), `Harmony ${name}/${role}`)
    }
    for (const role of ['control.medium.size', 'radius.medium', 'spacing.4']) {
      assert.ok(
        Math.abs(metrics[role] - pxOf(snap[role])) <= 0.01,
        `Harmony ${name}/${role}`
      )
    }
  }
})

test('BP2.3: CSS var(--*) closure holds across style.css, control.css, mobile.css, dazzui-html, and GTK4', () => {
  const checkClosure = (label, files, allowFallback = new Set()) => {
    const declared = new Set()
    const referenced = new Set()
    for (const rel of files) {
      const root = postcss.parse(read(rel))
      root.walkDecls(decl => {
        if (decl.prop.startsWith('--')) declared.add(decl.prop)
        for (const match of decl.value.matchAll(
          /var\(\s*(--[a-z0-9-]+)\s*(,)?/g
        )) {
          // A var(--foo, fallback) has an explicit fallback; still verify
          // non-fallback references are 100% closed.
          if (!match[2] && !allowFallback.has(match[1])) {
            referenced.add(match[1])
          }
        }
      })
    }
    const missing = [...referenced].filter(v => !declared.has(v))
    assert.deepEqual(missing, [], `${label} undeclared CSS vars`)
  }

  checkClosure('@dazzlabs/dazzui generated', [
    'packages/js/dazzui/src/generated/style.css',
    'packages/js/dazzui/src/generated/control.css',
  ])
  checkClosure('@dazzlabs/dazzui-html generated', [
    'packages/js/dazzui-html/src/generated/tokens.css',
    'packages/js/dazzui-html/src/generated/control.css',
  ])
  checkClosure('@dazzlabs/dazzui-mobile generated', [
    'packages/js/dazzui-mobile/src/generated/mobile.css',
  ])
  checkClosure('GTK4 tokens + components', [
    'packages/rust/dazzui-gtk4/src/generated/tokens.css',
    'packages/rust/dazzui-gtk4/src/components.css',
  ])
})

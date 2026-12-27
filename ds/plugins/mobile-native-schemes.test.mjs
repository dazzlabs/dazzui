import assert from 'node:assert/strict'
import fs from 'node:fs'
import test from 'node:test'
import { Logger, parse } from '@terrazzo/parser'
import YAML from 'yaml'
import yamlToMomoa from 'yaml-to-momoa'
import config, { modeSelectors } from '../terrazzo.config.mjs'
import { expandRecipes } from '../scripts/recipes.mjs'
import { expandThemes as expandOmarchy } from '../scripts/themes.mjs'
import { generateNativeColorSchemesFile } from './swiftui.mjs'

const ROOT = new URL('../../', import.meta.url)
const read = rel => fs.readFileSync(new URL(rel, ROOT), 'utf8')

async function loadTokens() {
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
  return tokens
}

const nativeSchemesSrc = read(
  'packages/swift/DazzUIMobile/Sources/DazzUIMobile/Theme/Generated/NativeColorSchemes.swift'
)
const themeFamilySrc = read(
  'packages/swift/DazzUIMobile/Sources/DazzUIMobile/Theme/Generated/ThemeFamily.swift'
)
const kotlinSrc = read(
  'packages/kotlin/dazzui-mobile/src/main/kotlin/dev/dazzlabs/dazzui/mobile/generated/DazzColorSchemes.kt'
)
const harmonyMobileSrc = read(
  'packages/arkts/dazzui-mobile/src/main/ets/generated/DazzThemes.ets'
)

const pascal = name =>
  name
    .split('-')
    .map(part => part[0].toUpperCase() + part.slice(1))
    .join('')

const camel = name => {
  const p = pascal(name)
  return p[0].toLowerCase() + p.slice(1)
}

function parseSwiftStaticStruct(src, structName, propName) {
  const rx = new RegExp(
    `public static let ${propName} = ${structName}\\(([\\s\\S]*?)\\n  \\)`
  )
  const body = rx.exec(src)?.[1]
  assert.ok(body, `Missing ${structName}.${propName}`)
  const fields = {}
  for (const match of body.matchAll(
    /^\s+([a-zA-Z0-9]+):\s*0x([0-9A-F]{4})_([0-9A-F]{4}),?$/gm
  )) {
    fields[match[1]] = `0x${match[2]}${match[3]}`
  }
  return fields
}

test('NativeColorSchemes.swift is reproducible from the token graph', async () => {
  const tokens = await loadTokens()
  assert.equal(
    nativeSchemesSrc,
    generateNativeColorSchemesFile(tokens, modeSelectors)
  )
})

test('NativeColorSchemes.swift and ThemeFamily.swift guard SwiftUI imports for Android/HarmonyOS', () => {
  for (const [label, src] of [
    ['NativeColorSchemes.swift', nativeSchemesSrc],
    ['ThemeFamily.swift', themeFamilySrc],
  ]) {
    assert.ok(
      src.includes('#if canImport(SwiftUI)\nimport SwiftUI\n#endif'),
      `${label} must guard import SwiftUI with #if canImport(SwiftUI)`
    )
    const stripped = src.replace(
      /#if canImport\(SwiftUI\)\nimport SwiftUI\n#endif/g,
      ''
    )
    assert.ok(
      !stripped.includes('import SwiftUI'),
      `${label} has unguarded import SwiftUI`
    )
  }
})

test('MobileMaterialColorScheme matches Kotlin DazzColorSchemes.kt bit-for-bit across all 60 themes', () => {
  const kotlinBlocks = [
    ...kotlinSrc.matchAll(
      /val ([A-Za-z0-9]+): ColorScheme = (?:light|dark)ColorScheme\(\n([\s\S]*?)\n    \)/g
    ),
  ]
  assert.equal(kotlinBlocks.length, 60)

  for (const [, kotlinName, body] of kotlinBlocks) {
    const swiftProp = kotlinName[0].toLowerCase() + kotlinName.slice(1)
    const swiftFields = parseSwiftStaticStruct(
      nativeSchemesSrc,
      'MobileMaterialColorScheme',
      swiftProp
    )
    assert.equal(Object.keys(swiftFields).length, 35)

    const kotlinFields = {}
    for (const match of body.matchAll(
      /^\s+([a-zA-Z0-9]+) = Color\((0x[0-9A-F]{8})\),$/gm
    )) {
      kotlinFields[match[1]] = match[2]
    }
    for (const [role, swiftHex] of Object.entries(swiftFields)) {
      assert.equal(
        swiftHex,
        kotlinFields[role],
        `Material mismatch for ${kotlinName}.${role}`
      )
    }
  }
})

test('MobileArkUIColorScheme matches HarmonyOS DazzThemes.ets bit-for-bit across all 60 themes', () => {
  const cases = [
    ...harmonyMobileSrc.matchAll(
      /case DazzThemeFamily\.([A-Za-z0-9]+):\n      return (\{[\s\S]*?\n      \})\n/g
    ),
  ]
  assert.equal(cases.length, 30)

  for (const [, familyPascal, jsonText] of cases) {
    const parsed = JSON.parse(jsonText)
    const familyCamel = camel(
      familyPascal.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase()
    )
    // Match exact Swift property name from PascalCase directly
    const base = familyPascal[0].toLowerCase() + familyPascal.slice(1)
    assert.ok(familyCamel.length > 0)

    for (const [half, arkKey] of [
      ['Light', 'colors'],
      ['Dark', 'darkColors'],
    ]) {
      const swiftFields = parseSwiftStaticStruct(
        nativeSchemesSrc,
        'MobileArkUIColorScheme',
        `${base}${half}`
      )
      assert.equal(Object.keys(swiftFields).length, 45)
      const arkColors = parsed[arkKey]
      for (const [swiftRole, swiftHex] of Object.entries(swiftFields)) {
        const arkRole =
          swiftRole === 'compBackgroundPrimaryContr'
            ? 'compBackgroundPrimaryContrary'
            : swiftRole === 'compCommonContraryColor'
              ? 'compCommonContrary'
              : swiftRole
        const expectedHex = `0x${arkColors[arkRole].slice(1).toUpperCase()}`
        assert.equal(
          swiftHex,
          expectedHex,
          `ArkUI mismatch for ${base}${half}.${swiftRole}`
        )
      }
    }
  }
})

import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { resolve } from 'node:path'

import { transform } from 'lightningcss'
import postcss from 'postcss'

import { compileReactComponents, REACT_SOURCES } from './react-bridge.mjs'

export const ROOT = '[data-dazzui]'
export const IGNORE = '[data-dazzui-ignore]'
export const EXCLUSION = `:not(${IGNORE}, ${IGNORE} *)`

const pkgRoot = resolve(import.meta.dirname, '..')
const srcDir = resolve(pkgRoot, 'src')

export const DRAWN_THEMES = [
  'bright-light',
  'bright-dark',
  'cobalt-light',
  'cobalt-dark',
  'frost-light',
  'frost-dark',
  'graphite-light',
  'graphite-dark',
  'ember-light',
  'ember-dark',
  'nocturne-light',
  'nocturne-dark',
]

const VALID_CAPABILITIES = new Set(['static', 'native', 'partial', 'snapshot'])

export function loadManifest() {
  return JSON.parse(readFileSync(resolve(srcDir, 'manifest.json'), 'utf8'))
}

export function implicitTags(slot) {
  return slot.implicit === true ? slot.tags : (slot.implicit ?? [])
}

export function slotSelector(slots, name) {
  const slot = slots[name]
  if (!slot) throw new Error(`Unknown slot "${name}"`)
  const implicit = implicitTags(slot)
  const targets = [
    ...implicit.map(tag => `${tag}:not([data-slot])`),
    ...slot.tags.map(tag => `${tag}[data-slot="${name}"]`),
  ]
  return `:is(${targets.join(', ')})`
}

function validateManifest(manifest) {
  if (!manifest.slots || typeof manifest.slots !== 'object') {
    throw new Error('Manifest is missing slots object')
  }
  for (const [name, slot] of Object.entries(manifest.slots)) {
    if (!VALID_CAPABILITIES.has(slot.capability)) {
      throw new Error(
        `Invalid capability "${slot.capability}" on slot "${name}"`
      )
    }
    if (!Array.isArray(slot.tags) || slot.tags.length === 0) {
      throw new Error(`Slot "${name}" must declare at least one tag`)
    }
    if (
      Array.isArray(slot.implicit) &&
      slot.implicit.some(tag => !slot.tags.includes(tag))
    ) {
      throw new Error(`Slot "${name}" implicit tags must be a subset of tags`)
    }
    if (!slot.example || typeof slot.example !== 'string') {
      throw new Error(`Slot "${name}" must provide an example snippet`)
    }
    for (const attrs of [
      slot.attributes ?? {},
      ...Object.values(slot.children ?? {}),
    ]) {
      for (const [attr, values] of Object.entries(attrs)) {
        if (
          !Array.isArray(values) ||
          values.length === 0 ||
          new Set(values).size !== values.length
        ) {
          throw new Error(
            `Slot "${name}" has invalid values for attribute "${attr}"`
          )
        }
      }
    }
  }
}

/**
 * Remove `--base-color-*` declarations never referenced by any of the 6 drawn
 * themes (e.g., imported Omarchy/desktop/application palettes).
 */
function pruneUnusedBaseColors(root, extraCssText = '') {
  const referenced = new Set()
  const varRef = /var\(\s*(--[a-z0-9-]+)\b/gi

  const collectFromText = text => {
    let match
    while ((match = varRef.exec(text)) !== null) {
      referenced.add(match[1])
    }
  }

  collectFromText(extraCssText)
  root.walkDecls(decl => {
    if (decl.prop.startsWith('--base-color-')) return
    collectFromText(decl.value)
  })

  let changed = true
  while (changed) {
    changed = false
    root.walkDecls(decl => {
      if (!referenced.has(decl.prop)) return
      let match
      while ((match = varRef.exec(decl.value)) !== null) {
        if (!referenced.has(match[1])) {
          referenced.add(match[1])
          changed = true
        }
      }
    })
  }

  root.walkDecls(decl => {
    if (decl.prop.startsWith('--base-color-') && !referenced.has(decl.prop)) {
      decl.remove()
    }
  })
}

function scopeTokenSheet(cssText, from, controlCssText = '') {
  const parsed = postcss.parse(cssText, { from })
  pruneUnusedBaseColors(parsed, controlCssText)

  parsed.walkRules(rule => {
    const selectors = rule.selectors.map(sel => {
      const trimmed = sel.trim()
      if (trimmed === ':root') return ROOT
      if (trimmed.startsWith('[data-theme=')) return `${ROOT}${trimmed}`
      return trimmed.replace(/:root\b/g, ROOT)
    })
    rule.selectors = selectors

    const hasDark = selectors.some(s => s.includes('-dark'))
    const hasLight = selectors.some(s => s === ROOT || s.includes('-light'))
    if (hasDark && !hasLight) {
      rule.prepend(postcss.decl({ prop: 'color-scheme', value: 'dark' }))
    } else if (selectors.includes(ROOT)) {
      rule.prepend(postcss.decl({ prop: 'color-scheme', value: 'light' }))
    }
  })

  return parsed
}

/**
 * Expand DazzUI's `control.css` recipe engine so plain semantic HTML controls
 * (`<button>`, `<span data-slot="badge">`, `<aside data-slot="callout">`, etc.)
 * inherit the exact contrast-guarded recipes and size profiles without needing
 * explicit `data-control`, `data-tint`, `data-variant`, or `data-size` defaults.
 */
function expandControlSelector(sel, slots) {
  const btn = slotSelector(slots, 'button')
  const badge = slotSelector(slots, 'badge')
  const tag = slotSelector(slots, 'tag')
  const card = slotSelector(slots, 'card')
  const callout = slotSelector(slots, 'callout')
  const banner = slotSelector(slots, 'banner')
  const sw = slotSelector(slots, 'switch')
  const avatar = slotSelector(slots, 'avatar')
  const dot = slotSelector(slots, 'status-dot')
  const input = slotSelector(slots, 'input')
  const select = slotSelector(slots, 'select')

  const defaultUntinted = [
    `${btn}:not([data-tint])`,
    `${badge}:not([data-tint])`,
    `${tag}:not([data-tint])`,
    `${card}:not([data-tint])`,
    `${callout}:not([data-tint])`,
    `${banner}:not([data-tint])`,
    `${sw}:not([data-tint])`,
    `${avatar}:not([data-tint])`,
    `${dot}:not([data-tint])`,
  ]

  // Bind bare `[data-tint]` recipe declarations onto untinted default slots too.
  if (sel === '[data-tint]') {
    return [sel, ...defaultUntinted]
  }
  if (sel === "[data-tint='neutral']") {
    return [
      sel,
      `${btn}:not([data-tint])`,
      `${badge}:not([data-tint])`,
      `${tag}:not([data-tint])`,
      `${card}:not([data-tint])`,
    ]
  }
  if (sel === "[data-tint='info']") {
    return [sel, `${callout}:not([data-tint])`, `${banner}:not([data-tint])`]
  }
  if (sel === "[data-tint='primary']") {
    return [sel, `${sw}:not([data-tint])`, `${avatar}:not([data-tint])`]
  }
  if (sel === "[data-tint='success']") {
    return [sel, `${dot}:not([data-tint])`]
  }
  if (sel === "[data-size='medium']") {
    return [
      sel,
      `${btn}:not([data-size])`,
      `${input}:not([data-size])`,
      `${select}:not([data-size])`,
    ]
  }

  // Let `<button>` opt into the `[data-control]` state machine automatically,
  // with `outlined` as its default variant when `data-variant` is omitted.
  if (sel.startsWith('[data-control]')) {
    const out = [sel, sel.replace('[data-control]', btn)]
    if (sel.includes("[data-variant='outlined']")) {
      out.push(
        sel
          .replace('[data-control]', btn)
          .replace("[data-variant='outlined']", ':not([data-variant])')
      )
    }
    return out
  }

  return [sel]
}

function scopeControlSheet(cssText, from, slots) {
  const parsed = postcss.parse(cssText, { from })

  parsed.walkRules(rule => {
    const scopedSelectors = []
    for (const raw of rule.selectors) {
      const trimmed = raw.trim()
      if (trimmed === ':root') {
        scopedSelectors.push(ROOT)
        continue
      }
      if (trimmed.startsWith('[data-theme=')) {
        const spaceIdx = trimmed.indexOf(' ')
        if (spaceIdx === -1) {
          scopedSelectors.push(`${ROOT}${trimmed}`)
          continue
        }
        const themePart = trimmed.slice(0, spaceIdx)
        const rest = trimmed.slice(spaceIdx + 1)
        for (const expanded of expandControlSelector(rest, slots)) {
          scopedSelectors.push(
            `${ROOT}${themePart} :where(${expanded})${EXCLUSION}`
          )
        }
        continue
      }
      for (const expanded of expandControlSelector(trimmed, slots)) {
        scopedSelectors.push(`:where(${ROOT}) :where(${expanded})${EXCLUSION}`)
      }
    }
    rule.selectors = scopedSelectors
  })

  return parsed
}

function scopeAuthorSelector(slots, selector) {
  const pseudoMatch = selector.match(/::[\w-]+$/)
  const pseudo = pseudoMatch ? pseudoMatch[0] : ''
  const core = pseudo ? selector.slice(0, -pseudo.length) : selector

  const isContent = /^:content\s/.test(core)
  const plain = isContent
    ? core.replace(':content', ':slot(prose)') +
      ':not([data-slot], [data-slot="prose"] [data-slot] *)'
    : core

  const expanded = plain.replace(/:slot\(([\w-]+)\)/g, (_, name) =>
    slotSelector(slots, name)
  )

  const isHost = expanded.startsWith(':host')
  const target = isHost ? expanded.replace(/^:host/, ROOT) : expanded
  return (
    (isHost ? '' : `:where(${ROOT}) `) +
    `:where(${target})${EXCLUSION}${pseudo}`
  )
}

function expandTypeAtRules(root) {
  root.walkAtRules('type', rule => {
    const role = rule.params.trim()
    rule.replaceWith(
      postcss.decl({
        prop: 'font-family',
        value: `var(--${role}-font-family)`,
      }),
      postcss.decl({
        prop: 'font-size',
        value: `var(--${role}-font-size)`,
      }),
      postcss.decl({
        prop: 'font-weight',
        value: `var(--${role}-font-weight)`,
      }),
      postcss.decl({
        prop: 'line-height',
        value: `var(--${role}-line-height)`,
      })
    )
  })
}

function scopeParsedTree(parsed, slots) {
  parsed.walkRules(rule => {
    if (
      rule.parent?.type === 'atrule' &&
      rule.parent.name.endsWith('keyframes')
    ) {
      return
    }
    rule.selectors = rule.selectors.map(sel =>
      scopeAuthorSelector(slots, sel.trim())
    )
  })
  return parsed
}

function compileAuthorFile(filePath, slots, manifest, isLayout = false) {
  const parsed = postcss.parse(readFileSync(filePath, 'utf8'), {
    from: filePath,
  })
  expandTypeAtRules(parsed)

  if (isLayout && manifest.slots.grid?.attributes?.['data-gap']) {
    for (const gap of manifest.slots.grid.attributes['data-gap']) {
      const selector = ['row', 'stack', 'grid']
        .map(name => `:slot(${name})[data-gap="${gap}"]`)
        .join(', ')
      const tokenName = gap.replace('.', '-')
      parsed.append(
        postcss.rule({ selector }).append({
          prop: '--gap',
          value: gap === '0' ? '0px' : `var(--spacing-${tokenName})`,
        })
      )
    }
  }

  return scopeParsedTree(parsed, slots)
}

export function compile() {
  const manifest = loadManifest()
  validateManifest(manifest)

  const tokensPath = resolve(srcDir, 'generated', 'tokens.css')
  const controlPath = resolve(srcDir, 'generated', 'control.css')
  if (!existsSync(tokensPath) || !existsSync(controlPath)) {
    throw new Error(
      'Generated token files missing. Run `pnpm tokens` from the repository root first.'
    )
  }

  const bundle = postcss.root()
  bundle.append(
    postcss.comment({
      text: `DazzUI HTML — semantic HTML + CSS compiled from ds tokens and ${REACT_SOURCES.length} React component stylesheets.\nSix drawn theme families (bright, cobalt, frost, graphite, ember, nocturne) in light and dark.\nScoped to [data-dazzui]; exclude subtrees with [data-dazzui-ignore].`,
    })
  )

  // 1. Six-theme design tokens + full control recipe state machine from ds.
  const tokensCss = readFileSync(tokensPath, 'utf8')
  const controlCss = readFileSync(controlPath, 'utf8')
  bundle.append(scopeTokenSheet(tokensCss, tokensPath, controlCss))
  bundle.append(scopeControlSheet(controlCss, controlPath, manifest.slots))

  // 2. Base document reset, prose typography, and responsive layout primitives.
  for (const name of ['base.css', 'prose.css', 'layout.css']) {
    const filePath = resolve(srcDir, name)
    if (!existsSync(filePath)) continue
    bundle.append(
      compileAuthorFile(
        filePath,
        manifest.slots,
        manifest,
        name === 'layout.css'
      )
    )
  }

  // 3. Shared component styles compiled directly from packages/js/dazzui/src/components/*.css.
  bundle.append(scopeParsedTree(compileReactComponents(), manifest.slots))

  // 4. HTML-only extensions (reports/charts) and thin zero-JS native bridges.
  const componentDir = resolve(srcDir, 'components')
  const componentFiles = existsSync(componentDir)
    ? readdirSync(componentDir)
        .filter(name => name.endsWith('.css'))
        .sort()
        .map(name => resolve(componentDir, name))
    : []

  for (const filePath of componentFiles) {
    bundle.append(compileAuthorFile(filePath, manifest.slots, manifest, false))
  }

  for (const name of ['states.css', 'print.css']) {
    const filePath = resolve(srcDir, name)
    if (!existsSync(filePath)) continue
    bundle.append(compileAuthorFile(filePath, manifest.slots, manifest, false))
  }

  const css = bundle.toString() + '\n'
  const minified = transform({
    filename: 'dazzui-html.css',
    code: Buffer.from(css),
    minify: true,
    errorRecovery: false,
  })
  const min = minified.code.toString('utf8') + '\n'

  const components = {}
  for (const [name, slot] of Object.entries(manifest.slots)) {
    components[name] = {
      capability: slot.capability,
      tags: slot.tags,
      ...(slot.implicit ? { implicit: slot.implicit } : {}),
      ...(slot.parts ? { parts: slot.parts } : {}),
      example: slot.example,
    }
  }

  return { css, min, manifest, components }
}

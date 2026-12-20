import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { resolve } from 'node:path'

import { transform } from 'lightningcss'
import postcss from 'postcss'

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
 * Remove `--base-color-*` declarations that are never referenced by any other
 * variable in the 6 drawn themes (e.g., imported Omarchy/desktop/Spotify ramps).
 */
function pruneUnusedBaseColors(root) {
  const referenced = new Set()
  const varRef = /var\(\s*(--[a-z0-9-]+)\b/gi

  const collectRefs = () => {
    referenced.clear()
    root.walkDecls(decl => {
      if (decl.prop.startsWith('--base-color-')) return
      let match
      while ((match = varRef.exec(decl.value)) !== null) {
        referenced.add(match[1])
      }
    })
    // Transitively include any `--base-color-*` referenced by another used `--base-color-*`.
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
  }

  collectRefs()
  root.walkDecls(decl => {
    if (decl.prop.startsWith('--base-color-') && !referenced.has(decl.prop)) {
      decl.remove()
    }
  })
}

function scopeTokenSheet(cssText, from) {
  const parsed = postcss.parse(cssText, { from })
  pruneUnusedBaseColors(parsed)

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

function scopeControlSheet(cssText, from) {
  const parsed = postcss.parse(cssText, { from })

  // Keep only what dazzui-html reads: `--tint-*` ramp bindings and resolved
  // theme washes (`--focus-ring`, `--focus-glow`, `--dialog-scrim`). Dropping
  // unused React `[data-control]` state-machine matrices cuts ~180 KB from
  // single-file inline bundles.
  parsed.walkRules(rule => {
    rule.walkDecls(decl => {
      if (
        decl.prop.startsWith('--dz-') ||
        decl.prop.startsWith('--control-color-') ||
        decl.prop === '--control-surface' ||
        decl.prop === '--control-content' ||
        decl.prop === '--control-border' ||
        decl.prop.startsWith('--control-pressed-')
      ) {
        decl.remove()
      }
    })
    if (rule.nodes.length === 0) {
      rule.remove()
      return
    }
    const sel = rule.selector.trim()
    if (sel.includes('[data-control')) {
      rule.remove()
      return
    }
    rule.selectors = rule.selectors.map(s => {
      const trimmed = s.trim()
      if (trimmed === ':root') return ROOT
      if (trimmed.startsWith('[data-theme=')) {
        const spaceIdx = trimmed.indexOf(' ')
        if (spaceIdx === -1) return `${ROOT}${trimmed}`
        const themePart = trimmed.slice(0, spaceIdx)
        const rest = trimmed.slice(spaceIdx + 1)
        return `${ROOT}${themePart} :where(${rest})${EXCLUSION}`
      }
      return `:where(${ROOT}) :where(${trimmed})${EXCLUSION}`
    })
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
      text: 'DazzUI HTML — semantic HTML + CSS for desktop prototypes, reports, and static interfaces.\nSix drawn theme families (bright, cobalt, frost, graphite, ember, nocturne) in light and dark.\nScoped to [data-dazzui]; exclude subtrees with [data-dazzui-ignore].',
    })
  )

  bundle.append(scopeTokenSheet(readFileSync(tokensPath, 'utf8'), tokensPath))
  bundle.append(
    scopeControlSheet(readFileSync(controlPath, 'utf8'), controlPath)
  )

  const componentDir = resolve(srcDir, 'components')
  const componentFiles = existsSync(componentDir)
    ? readdirSync(componentDir)
        .filter(name => name.endsWith('.css'))
        .sort()
        .map(name => resolve(componentDir, name))
    : []

  const authorFiles = [
    resolve(srcDir, 'base.css'),
    resolve(srcDir, 'prose.css'),
    resolve(srcDir, 'layout.css'),
    ...componentFiles,
    resolve(srcDir, 'states.css'),
    resolve(srcDir, 'print.css'),
  ]

  for (const filePath of authorFiles) {
    if (!existsSync(filePath)) continue
    const isLayout = filePath.endsWith('/layout.css')
    bundle.append(
      compileAuthorFile(filePath, manifest.slots, manifest, isLayout)
    )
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

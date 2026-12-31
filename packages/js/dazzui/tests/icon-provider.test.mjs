import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { resolve } from 'node:path'
import test from 'node:test'

import {
  DEFAULT_ICONS,
  EditableText,
  Icon,
  IconProvider,
  SearchField,
  SystemIcon,
} from '../dist/index.js'

const pkgRoot = resolve(import.meta.dirname, '..')
const requireFromExample = createRequire(
  resolve(pkgRoot, 'example', 'package.json')
)
const React = requireFromExample('react')
const { renderToStaticMarkup } = requireFromExample('react-dom/server')

test('@dazzlabs/dazzui has zero dependency on any icon library', () => {
  const pkg = JSON.parse(readFileSync(resolve(pkgRoot, 'package.json'), 'utf8'))
  const allDeps = {
    ...pkg.dependencies,
    ...pkg.peerDependencies,
    ...pkg.optionalDependencies,
  }
  for (const name of Object.keys(allDeps)) {
    assert.equal(
      /icon/i.test(name),
      false,
      `unexpected icon library dependency: ${name}`
    )
  }
  const bundle = readFileSync(resolve(pkgRoot, 'dist', 'index.js'), 'utf8')
  assert.doesNotMatch(bundle, /@fluentui\/react-icons|lucide-react|phosphor/)
})

test('.dz-icon does not force fill: currentColor so stroke-based icon sets stay outlined', () => {
  const css = readFileSync(resolve(pkgRoot, 'dist', 'components.css'), 'utf8')
  const match = css.match(/\.dz-icon\s*\{[^}]*\}/)
  assert.ok(match, 'expected .dz-icon rule in components.css')
  assert.doesNotMatch(match[0], /fill\s*:/)
})

test('every built-in default chrome icon renders a valid 256x256 Phosphor SVG', () => {
  const names = Object.keys(DEFAULT_ICONS)
  assert.equal(names.length, 25)
  for (const name of names) {
    const html = renderToStaticMarkup(React.createElement(SystemIcon, { name }))
    assert.match(html, /^<svg\b[^>]*viewBox="0 0 256 256"/)
    assert.match(html, /class="dz-icon"/)
    assert.match(html, /aria-hidden="true"/)
  }
})

test('IconProvider allows partial and nested overrides with arbitrary host icon components', () => {
  function LucideStyleSearch(props) {
    return React.createElement(
      'svg',
      {
        ...props,
        'data-host-icon': 'lucide-search',
        fill: 'none',
        stroke: 'currentColor',
        strokeWidth: 2,
        viewBox: '0 0 24 24',
      },
      React.createElement('circle', { cx: 11, cy: 11, r: 8 })
    )
  }

  function PhosphorStyleClose(props) {
    return React.createElement(
      'svg',
      {
        ...props,
        'data-host-icon': 'phosphor-close',
        fill: 'currentColor',
        viewBox: '0 0 256 256',
      },
      React.createElement('path', { d: 'M0 0' })
    )
  }

  // Default rendering uses built-in icons with no provider.
  const baseline = renderToStaticMarkup(
    React.createElement(SearchField, { value: 'hello', onValueChange() {} })
  )
  assert.doesNotMatch(baseline, /data-host-icon/)

  // Single-icon override replaces only `search`; `close` remains default.
  const single = renderToStaticMarkup(
    React.createElement(
      IconProvider,
      { icons: { search: LucideStyleSearch } },
      React.createElement(SearchField, { value: 'hello', onValueChange() {} })
    )
  )
  assert.match(single, /data-host-icon="lucide-search"/)
  assert.doesNotMatch(single, /data-host-icon="phosphor-close"/)

  // Nested IconProvider merges with its parent rather than wiping it out.
  const nested = renderToStaticMarkup(
    React.createElement(
      IconProvider,
      { icons: { search: LucideStyleSearch } },
      React.createElement(
        IconProvider,
        { icons: { close: PhosphorStyleClose } },
        React.createElement(SearchField, { value: 'hello', onValueChange() {} })
      )
    )
  )
  assert.match(nested, /data-host-icon="lucide-search"/)
  assert.match(nested, /data-host-icon="phosphor-close"/)

  // Content <Icon> works with stroke-based icons too.
  const content = renderToStaticMarkup(
    React.createElement(Icon, { icon: LucideStyleSearch, size: 16 })
  )
  assert.match(content, /data-host-icon="lucide-search"/)
  assert.match(content, /fill="none"/)

  // EditableText renders the edit icon only when showEditIcon is enabled.
  const plainEditable = renderToStaticMarkup(
    React.createElement(EditableText, {
      value: 'Coastline',
      onValueChange() {},
    })
  )
  assert.doesNotMatch(plainEditable, /dz-editable-text__icon/)
  const hintedEditable = renderToStaticMarkup(
    React.createElement(EditableText, {
      value: 'Coastline',
      onValueChange() {},
      showEditIcon: true,
    })
  )
  assert.match(hintedEditable, /dz-editable-text__icon/)
})

import { existsSync, readFileSync } from 'node:fs'
import { resolve } from 'node:path'

import postcss from 'postcss'

const reactComponentsDir = resolve(
  import.meta.dirname,
  '..',
  '..',
  'dazzui',
  'src',
  'components'
)

/**
 * Shared React component stylesheets compiled directly into @dazzlabs/dazzui-html.
 *
 * Each entry maps `.dz-*` class selectors (longest first) to semantic HTML
 * `:slot(...)` / `[data-slot="..."]` selectors, translates Base UI runtime
 * state attributes into native HTML pseudo-classes/attributes, and expands
 * default `data-size` / `data-variant` / `data-orientation` values so authors
 * can write plain semantic HTML without repeating defaults.
 */
export const REACT_SOURCES = [
  {
    file: 'button.css',
    classes: {
      '.dz-button': ':slot(button)',
      '.dz-spinner': ':slot(spinner)',
    },
  },
  {
    file: 'link.css',
    classes: {
      '.dz-link__external': '[data-slot="link-external"]',
      '.dz-link': ':slot(link)',
    },
  },
  {
    file: 'badge.css',
    classes: {
      '.dz-badge': ':slot(badge)',
      '.dz-tag': ':slot(tag)',
    },
    defaults: [
      { attr: "[data-size='medium']", whenMissing: 'data-size' },
      { attr: "[data-variant='tinted']", whenMissing: 'data-variant' },
    ],
  },
  {
    file: 'tag.css',
    classes: {
      '.dz-tag__label': '[data-slot="tag-label"]',
      '.dz-tag__remove': '[data-slot="tag-remove"]',
      '.dz-tag__icon': '[data-slot="tag-icon"]',
      '.dz-tag': ':slot(tag)',
    },
  },
  {
    file: 'card.css',
    classes: {
      '.dz-card__header': '[data-slot="card-header"]',
      '.dz-card__title': '[data-slot="card-title"]',
      '.dz-card__description': '[data-slot="card-description"]',
      '.dz-card__content': '[data-slot="card-content"]',
      '.dz-card__footer': '[data-slot="card-footer"]',
      '.dz-card': ':slot(card)',
    },
    defaults: [
      { attr: "[data-size='medium']", whenMissing: 'data-size' },
      { attr: "[data-variant='raised']", whenMissing: 'data-variant' },
    ],
  },
  {
    file: 'callout.css',
    classes: {
      '.dz-callout__icon': '[data-slot="callout-icon"]',
      '.dz-callout__body': '[data-slot="callout-body"]',
      '.dz-callout__title': '[data-slot="callout-title"]',
      '.dz-callout__description': '[data-slot="callout-description"]',
      '.dz-callout__action': '[data-slot="callout-action"]',
      '.dz-callout': ':slot(callout)',
    },
    defaults: [{ attr: "[data-size='medium']", whenMissing: 'data-size' }],
  },
  {
    file: 'banner.css',
    classes: {
      '.dz-callout': ':slot(callout)',
      '.dz-banner': ':slot(banner)',
    },
  },
  {
    file: 'avatar.css',
    classes: {
      '.dz-avatar-group__rest': '[data-slot="avatar-group-count"]',
      '.dz-avatar-group': ':slot(avatar-group)',
      '.dz-avatar__image': 'img',
      '.dz-avatar__fallback': '[data-slot="avatar-fallback"]',
      '.dz-avatar': ':slot(avatar)',
    },
    defaults: [
      { attr: "[data-size='medium']", whenMissing: 'data-size' },
      { attr: "[data-shape='circle']", whenMissing: 'data-shape' },
    ],
  },
  {
    file: 'status-dot.css',
    classes: {
      '.dz-status-dot': ':slot(status-dot)',
      '.dz-indicator': '[data-slot="indicator"]',
    },
  },
  {
    file: 'spinner.css',
    classes: {
      '.dz-spinner': ':slot(spinner)',
    },
    defaults: [{ attr: "[data-size='medium']", whenMissing: 'data-size' }],
  },
  {
    file: 'skeleton.css',
    classes: {
      '.dz-skeleton-text': '[data-slot="skeleton-text"]',
      '.dz-skeleton': ':slot(skeleton)',
    },
    defaults: [{ attr: "[data-shape='text']", whenMissing: 'data-shape' }],
  },
  {
    file: 'empty-state.css',
    classes: {
      '.dz-empty-state__icon': '[data-slot="empty-state-icon"]',
      '.dz-empty-state__title': 'h3',
      '.dz-empty-state__description': 'p',
      '.dz-empty-state__action': '[data-slot="empty-state-action"]',
      '.dz-empty-state': ':slot(empty-state)',
    },
  },
  {
    file: 'divider.css',
    classes: {
      '.dz-divider': ':slot(separator)',
    },
    defaults: [
      {
        attr: "[data-orientation='horizontal']",
        whenMissing: 'data-orientation',
      },
      { attr: "[data-tone='default']", whenMissing: 'data-tone' },
    ],
  },
  {
    file: 'toolbar.css',
    classes: {
      '.dz-toolbar__separator': ':slot(separator)',
      '.dz-toolbar__group': '[data-slot="button-group"]',
      '.dz-toolbar__run': '[data-slot="toolbar-run"]',
      '.dz-toolbar__ruler': '[data-slot="toolbar-ruler"]',
      '.dz-toolbar': ':slot(toolbar)',
    },
  },
  {
    file: 'status-bar.css',
    classes: {
      '.dz-window-frame__footer': ':slot(window-frame) > footer',
      '.dz-status-bar__section': '[data-slot="status-bar-section"]',
      '.dz-status-bar__item': '[data-slot="status-bar-item"]',
      '.dz-status-bar__label': '[data-slot="status-bar-label"]',
      '.dz-status-bar__separator': ':slot(separator)',
      '.dz-status-bar': ':slot(status-bar)',
      '.dz-progress': ':slot(progress)',
    },
  },
  {
    file: 'breadcrumb.css',
    classes: {
      '.dz-breadcrumb__list': 'ol',
      '.dz-breadcrumb__item': 'li',
      '.dz-breadcrumb__link': 'a',
      '.dz-breadcrumb__current': '[aria-current="page"]',
      '.dz-breadcrumb__separator': '[data-slot="breadcrumb-separator"]',
      '.dz-breadcrumb': ':slot(breadcrumb)',
      '.dz-button': ':slot(button)',
    },
  },
  {
    file: 'pagination.css',
    classes: {
      '.dz-pagination': ':slot(pagination)',
    },
  },
  {
    file: 'tooltip.css',
    classes: {
      '.dz-tooltip': ':slot(tooltip) > [role="tooltip"]',
    },
  },
  {
    file: 'switch.css',
    classes: {
      '.dz-switch__thumb': '::before',
      '.dz-switch': ':slot(switch)',
    },
    defaults: [{ attr: "[data-size='medium']", whenMissing: 'data-size' }],
    extraRewrite: sel =>
      // Native `<input type="checkbox">` uses `::before` directly on the input,
      // not a descendant `.dz-switch__thumb`.
      sel.replace(/\s+::before/g, '::before'),
  },
  {
    file: 'activity-bar.css',
    classes: {
      '.dz-activity-bar__item': 'a',
      '.dz-activity-bar': ':slot(activity-bar)',
      '.dz-badge': ':slot(badge)',
    },
  },
]

const STATE_REWRITES = [
  [/\[data-checked\]/g, ':checked'],
  [/\[data-disabled='true'\]/g, ':disabled'],
  [/\[data-disabled\]/g, ':disabled'],
  [/\[data-open\]/g, '[open]'],
  [/\[data-selected='true'\]/g, '[aria-current="page"]'],
  [
    /\[data-status='(primary|success|warning|danger|info|neutral)'\]/g,
    "[data-tint='$1']",
  ],
]

function rewriteSelector(selector, entry) {
  let out = selector
  const keys = Object.keys(entry.classes).sort((a, b) => b.length - a.length)
  for (const key of keys) {
    const escaped = key.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
    out = out.replace(
      new RegExp(`${escaped}(?![a-z0-9_-])`, 'g'),
      entry.classes[key]
    )
  }
  for (const [pattern, replacement] of STATE_REWRITES) {
    out = out.replace(pattern, replacement)
  }
  if (entry.extraRewrite) {
    out = entry.extraRewrite(out)
  }
  return out
}

function expandDefaults(selector, defaults = []) {
  const results = [selector]
  for (const { attr, whenMissing } of defaults) {
    if (selector.includes(attr)) {
      results.push(selector.replace(attr, `:not([${whenMissing}])`))
    }
  }
  return results
}

/**
 * Compile shared component rules directly from `packages/js/dazzui/src/components/*.css`.
 * Returns a PostCSS Root whose selectors use `:slot(...)` syntax ready for the
 * main scoping pass in `compile.mjs`.
 */
export function compileReactComponents() {
  const root = postcss.root()
  root.append(
    postcss.comment({
      text: 'Shared component styles compiled directly from packages/js/dazzui/src/components/*.css',
    })
  )

  for (const entry of REACT_SOURCES) {
    const filePath = resolve(reactComponentsDir, entry.file)
    if (!existsSync(filePath)) {
      throw new Error(`Missing React component CSS source: ${filePath}`)
    }
    const parsed = postcss.parse(readFileSync(filePath, 'utf8'), {
      from: filePath,
    })

    parsed.walkComments(comment => comment.remove())

    parsed.walkRules(rule => {
      if (
        rule.parent?.type === 'atrule' &&
        rule.parent.name.endsWith('keyframes')
      ) {
        return
      }
      const rewritten = []
      for (const sel of rule.selectors) {
        const mapped = rewriteSelector(sel.trim(), entry)
        // Drop any rule that still references an unmapped internal `.dz-*` class
        // (e.g. Base UI portal/positioner wrappers not present in static HTML).
        if (/\.dz-[a-z0-9_-]+/i.test(mapped)) continue
        rewritten.push(...expandDefaults(mapped, entry.defaults))
      }
      if (rewritten.length === 0) {
        rule.remove()
        return
      }
      rule.selectors = rewritten
    })

    // Remove empty at-rules left after dropping internal `.dz-*` rules.
    parsed.walkAtRules(atRule => {
      if (atRule.nodes && atRule.nodes.length === 0) atRule.remove()
    })

    root.append(parsed)
  }

  return root
}

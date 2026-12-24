import assert from 'node:assert/strict'
import { existsSync, readFileSync } from 'node:fs'
import { test } from 'node:test'
import { chromium } from 'playwright'
import { DRAWN_THEME_FAMILIES } from '@dazzlabs/dazzui'
import { compile } from '../../../dazzui-html/scripts/compile.mjs'

const htmlMinUrl = new URL(
  '../../../dazzui-html/dist/dazzui-html.min.css',
  import.meta.url
)

function loadHtmlMinCss() {
  return existsSync(htmlMinUrl)
    ? readFileSync(htmlMinUrl, 'utf8')
    : compile().min
}

// ds checks the numerical floors. Verify the shipping selectors still paint
// those exact roles, including the native placeholder and switch pseudo-elements.
test('desktop and HTML samples use the contrast-checked roles', async t => {
  const browser = await chromium.launch({
    executablePath: process.env.DAZZUI_CHROMIUM_EXECUTABLE || undefined,
  })
  t.after(() => browser.close())
  const react =
    readFileSync(
      new URL(import.meta.resolve('@dazzlabs/dazzui/style.css')),
      'utf8'
    ) +
    readFileSync(
      new URL(import.meta.resolve('@dazzlabs/dazzui/components.css')),
      'utf8'
    )
  const htmlCss = loadHtmlMinCss()
  const verify = async html => {
    const page = await browser.newPage({ reducedMotion: 'reduce' })
    await page.setContent(`<style>${html ? htmlCss : react}
      *, *::before, *::placeholder { transition: none !important }
    </style>
    <main ${html ? 'data-dazzui' : ''}>
      <article class="dz-card" data-slot="card" data-variant="sunken">
        <span data-slot="card-description" class="dz-card__description">Description</span>
      </article>
      <input type="text" class="dz-text-field" placeholder="Placeholder">
      ${
        html
          ? '<input data-slot="switch" type="checkbox" role="switch">'
          : `<span class="dz-switch"><span class="dz-switch__thumb"></span></span>
             <button class="dz-tabs__tab">Tab</button>
             <div class="dz-sidebar__inner"></div>
             <div class="dz-window-frame__main">
               <div class="dz-window-frame__titlebar"></div>
               <div class="dz-sidebar" data-side="left" data-collapsible="none"></div>
               <div class="dz-sidebar-inset"></div>
             </div>`
      }
      ${['neutral', 'primary', 'warning', 'success', 'danger']
        .map(tone =>
          html
            ? `<span data-slot="status-dot" data-tint="${tone}"></span>`
            : `<span class="dz-status-dot" data-status="${tone}"></span>`
        )
        .join('')}
    </main>`)
    for (const family of DRAWN_THEME_FAMILIES) {
      for (const mode of ['light', 'dark']) {
        const theme = family + '-' + mode
        const failures = await page.evaluate(
          ({ theme, html, mode }) => {
            const scope = document.querySelector('main')
            const root = html ? scope : document.documentElement
            if (theme === 'lime-light') root.removeAttribute('data-theme')
            else root.dataset.theme = theme
            const probe = scope.appendChild(document.createElement('i'))
            const errors = []
            function check(selector, role, prop = 'color', pseudo = null) {
              probe.style.color = `var(--${role})`
              const expected = getComputedStyle(probe).color
              const style = getComputedStyle(
                document.querySelector(selector),
                pseudo
              )
              if (
                !getComputedStyle(scope).getPropertyValue('--' + role) ||
                style[prop] !== expected ||
                style.opacity !== '1'
              )
                errors.push(
                  `${selector} ${prop}: ${style[prop]}, expected ${role} (${expected})`
                )
            }
            check('article', 'color-surface-muted', 'backgroundColor')
            check('[data-slot=card-description]', 'color-content-subtle')
            check(
              '[type=text]',
              html ? 'color-surface-raised' : 'color-surface-muted',
              'backgroundColor'
            )
            check(
              '[type=text]',
              html && mode === 'dark'
                ? 'color-content-secondary'
                : 'color-content-muted',
              'color',
              '::placeholder'
            )
            const track = html ? '[role=switch]' : '.dz-switch'
            check(track, 'color-surface-sunken', 'backgroundColor')
            check(
              html ? track : '.dz-switch__thumb',
              'color-content-muted',
              'backgroundColor',
              html ? '::before' : null
            )
            if (!html) {
              check('.dz-tabs__tab', 'color-content-subtle')
              check(
                '.dz-sidebar__inner',
                'color-surface-column',
                'backgroundColor'
              )
              check(
                '.dz-window-frame__titlebar',
                'color-surface-chrome',
                'backgroundColor'
              )
              check('.dz-sidebar-inset', 'color-surface', 'backgroundColor')
              probe.style.color =
                'color-mix(in srgb, var(--color-surface-column) 50%, var(--color-surface))'
              const rail = getComputedStyle(scope.querySelector('.dz-sidebar'))
              if (rail.backgroundColor !== getComputedStyle(probe).color)
                errors.push(
                  'Secondary sidebar must sit halfway between sidebar and content'
                )
            }
            for (const [tone, role] of Object.entries({
              neutral: 'color-border-muted',
              primary: 'dz-primary-filled-surface-normal',
              warning: 'color-status-warning',
              success: 'color-status-success',
              danger: 'color-danger-500',
            }))
              check(
                `[data-${html ? 'tint' : 'status'}=${tone}]`,
                role,
                'backgroundColor'
              )
            if (!html) {
              // Compare a website swatch inside an opposite theme with
              // the same palette applied to the page on its own.
              const host = document.createElement('div')
              host.dataset.theme =
                mode === 'light' ? 'cobalt-dark' : 'frost-light'
              const preview = host.appendChild(document.createElement('div'))
              preview.dataset.themePreview = ''
              preview.dataset.theme = theme
              scope.appendChild(host)
              const actual = getComputedStyle(preview)
              const standalone = getComputedStyle(root)
              for (const key of standalone) {
                if (!/^--(color-|dz-|focus-ring)/.test(key)) continue
                if (
                  actual.getPropertyValue(key) !==
                  standalone.getPropertyValue(key)
                )
                  errors.push(`nested preview differs for ${key}`)
              }
              host.remove()
            }
            probe.remove()
            return errors
          },
          { theme, html, mode }
        )
        assert.deepEqual(
          failures,
          [],
          `${html ? 'HTML' : 'React'} ${theme}: ${failures.join(', ')}`
        )
      }
    }
    await page.close()
  }
  await Promise.all([verify(false), verify(true)])
})

import assert from 'node:assert/strict'
import { fileURLToPath } from 'node:url'
import { test } from 'node:test'
import { THEMES } from '@dazzlabs/dazzui'
import { chromium } from 'playwright'
import { createServer } from 'vite'

test('preference theme swatches retain button semantics, palettes and wrapping', async () => {
  const server = await createServer({
    root: fileURLToPath(new URL('..', import.meta.url)),
    cacheDir: 'node_modules/.vite-test-preference-swatches',
    logLevel: 'silent',
    server: { host: '127.0.0.1', port: 0 },
    plugins: [
      {
        name: 'preference-swatches-fixture',
        resolveId: id =>
          id === '/swatches-fixture.js' ? '\0swatches-fixture' : undefined,
        load: id =>
          id === '\0swatches-fixture'
            ? `
        import {createElement as h} from 'react'
        import {createRoot} from 'react-dom/client'
        import {flushSync} from 'react-dom'
        import {PreferenceRow, PreferenceSection, PreferenceThemeSwatches, Button} from '@dazzlabs/dazzui'
        const host=document.createElement('div')
        host.id='swatches-fixture'
        host.style.cssText='position:fixed;left:24px;top:64px;width:320px'
        document.body.append(host)
        const root=createRoot(host)
        let key=0
        export const changes=[]
        const options=['lime','cobalt','frost','graphite','ember','nocturne'].map(name=>({value:name+'-light',label:name,...(name==='lime'?{theme:''}:{})}))
        export function mount({value, defaultValue, width=320, row=false, pair=false, variant, special=false, reset=false}={}) {
          if(reset)key++
          host.style.width=width+'px'
          const choices=special?[
            {value:'root',label:'Root',theme:''},
            {value:'lime-light',label:'Inherited Lime name'},
            {value:'unknown-theme',label:'Inherited unknown'},
            {value:'alias',label:'Alias',theme:'cobalt-light'},
          ]:options
          const swatches=h(PreferenceThemeSwatches,{key,options:choices,value,defaultValue,onValueChange(value){changes.push(value)}})
          const content=pair?h(PreferenceSection,{variant},
            h(PreferenceRow,{title:'Light'},swatches),
            h(PreferenceRow,{title:'Dark'},h(PreferenceThemeSwatches,{options,value})),
            h(PreferenceRow,{title:'Button'},h(Button,null,'Button')),
            h(PreferenceRow,{title:'Text'})
          ):row?h(PreferenceRow,{title:'Theme'},swatches):swatches
          flushSync(()=>root.render(h('div',null,content,h(Button,null,'Next'))))
        }
      `
            : undefined,
      },
    ],
  })
  await server.listen()
  const browser = await chromium.launch({
    executablePath: process.env.DAZZUI_CHROMIUM_EXECUTABLE || undefined,
  })
  try {
    const page = await browser.newPage()
    await page.goto(
      new URL('conformance.html', server.resolvedUrls.local[0]).href
    )
    await page.waitForFunction(() => window.conformance)
    await page.evaluate(async () => {
      await window.conformance.show('preferences/3', 'cobalt-dark')
      document.getElementById('root').style.visibility = 'hidden'
      window.swatchesFixture = await import('/swatches-fixture.js')
    })
    const fixture = page.locator('#swatches-fixture')
    const radios = fixture.getByRole('radio')
    const mount = options =>
      page.evaluate(options => window.swatchesFixture.mount(options), options)
    const checked = () =>
      radios.evaluateAll(buttons =>
        buttons
          .filter(button => button.getAttribute('aria-checked') === 'true')
          .map(button => button.getAttribute('aria-label'))
      )
    await mount({ reset: true })
    assert.deepEqual(await checked(), [])
    await radios.nth(0).focus()
    await page.keyboard.press('ArrowRight')
    assert.equal(
      await radios.nth(0).evaluate(button => button === document.activeElement),
      true
    )
    await page.keyboard.down('Enter')
    assert.deepEqual(await checked(), ['lime'])
    await page.keyboard.up('Enter')
    await page.keyboard.press('Enter')
    assert.deepEqual(
      await page.evaluate(() => window.swatchesFixture.changes),
      ['lime-light', 'lime-light']
    )
    await page.keyboard.press('Tab')
    await page.keyboard.down('Space')
    assert.deepEqual(await checked(), ['lime'])
    await page.keyboard.up('Space')
    assert.deepEqual(await checked(), ['cobalt'])
    for (const name of ['frost', 'graphite', 'ember', 'nocturne']) {
      await page.keyboard.press('Tab')
      assert.equal(
        await fixture
          .getByRole('radio', { name, exact: true })
          .evaluate(button => button === document.activeElement),
        true
      )
    }
    await page.keyboard.press('Tab')
    assert.equal(
      await fixture
        .getByRole('button', { name: 'Next' })
        .evaluate(button => button === document.activeElement),
      true
    )
    await mount({ reset: true, value: 'lime-light' })
    await radios.nth(1).click()
    assert.deepEqual(await checked(), ['lime'])
    await mount({})
    assert.deepEqual(await checked(), ['cobalt'])
    const preview = () =>
      fixture.locator('.dz-preference-themes__window').evaluateAll(nodes =>
        nodes.map(node => ({
          background: getComputedStyle(node).backgroundColor,
          height: node.getBoundingClientRect().height,
          accent: getComputedStyle(
            node.querySelector('.dz-preference-themes__accent')
          ).backgroundColor,
        }))
      )
    const originalPreviews = await preview()
    const lime = originalPreviews[0].background
    for (const host of ['lime-light', 'cobalt-dark', 'omarchy-nord-dark']) {
      await page.evaluate(
        host => window.conformance.show('preferences/3', host),
        host
      )
      await mount({ reset: true })
      const previews = await preview()
      assert.equal(previews[0].background, lime)
      assert.deepEqual(
        previews.slice(1).map(({ height: _height, ...colours }) => colours),
        originalPreviews
          .slice(1)
          .map(({ height: _height, ...colours }) => colours)
      )
      assert.ok(
        previews.every(preview => preview.height === previews[0].height)
      )
      assert.notEqual(previews[1].accent, previews[2].accent)
    }
    await mount({ reset: true, special: true })
    const special = await preview()
    assert.equal(special[0].background, lime)
    assert.equal(special[0].height, special[1].height)
    assert.equal(special[1].background, special[2].background)
    assert.notEqual(special[0].background, special[1].background)
    for (const width of [320, 200, 140]) {
      await mount({ reset: true, row: true, width })
      const actual = await fixture.evaluate(host => {
        const row = host
          .querySelector('.dz-preference-row')
          .getBoundingClientRect()
        const title = host
          .querySelector('.dz-preference-row__text')
          .getBoundingClientRect()
        const boxes = [
          ...host.querySelectorAll('.dz-preference-themes__window'),
        ].map(node => {
          const box = node.getBoundingClientRect()
          return { left: box.left, right: box.right, top: box.top }
        })
        return { right: row.right, titleWidth: title.width, boxes }
      })
      assert.ok(actual.boxes.every(box => box.right <= actual.right + 0.5))
      assert.ok(actual.titleWidth > 20)
      if (width < 300) assert.ok(actual.boxes.at(-1).top > actual.boxes[0].top)
    }
    await page.evaluate(() =>
      window.conformance.show('preferences/3', 'lime-light')
    )
    await mount({
      reset: true,
      pair: true,
      variant: 'plain',
      width: 480,
      value: 'nocturne-light',
    })
    // Resize the same mounted rows to check both wrapping and expansion.
    const swatchHeight = 24 // Lime's small control
    const swatchGap = 6 // preferences.theme-swatches-gap
    for (const [width, columns] of [
      [480, 6],
      [280, 3],
      [230, 3],
      [160, 2],
      [100, 1],
      [480, 6],
    ]) {
      const layout = await fixture.evaluate(async (host, width) => {
        host.style.width = width + 'px'
        await new Promise(resolve =>
          requestAnimationFrame(() => requestAnimationFrame(resolve))
        )
        const rows = host.querySelectorAll('.dz-preference-row')
        const boxes = Array.from(
          rows[0].querySelectorAll('[role="radio"]'),
          n => n.getBoundingClientRect()
        )
        const next = rows[1]
          .querySelector('[role="radio"]')
          .getBoundingClientRect()
        return {
          heights: boxes.map(b => b.height),
          offsets: boxes.map(b => b.top - boxes[0].top),
          separation: next.top - boxes.at(-1).bottom,
          minHeight: rows[3].getBoundingClientRect().height,
          controlPad:
            rows[2].getBoundingClientRect().height -
            rows[2].querySelector('button').getBoundingClientRect().height,
        }
      }, width)
      assert.deepEqual(layout.heights, Array(6).fill(swatchHeight))
      assert.deepEqual(
        layout.offsets,
        Array.from(
          { length: 6 },
          (_, i) => Math.floor(i / columns) * (swatchHeight + swatchGap)
        )
      )
      assert.equal(layout.separation, 16)
      assert.equal(layout.minHeight, 32)
      assert.equal(layout.controlPad, 8)
    }
    // The theme can change around a mounted section. Rows retain focus
    // and their swatch selection across theme changes.
    await mount({
      reset: true,
      pair: true,
      width: 480,
      defaultValue: 'cobalt-light',
    })
    const section = fixture.locator('.dz-preference-section')
    const rows = section.locator('.dz-preference-section__rows')
    const first = section.locator('.dz-preference-row').first()
    const geometry = () =>
      rows.evaluate(node => {
        const [a, b] = node.children
        const group = getComputedStyle(node)
        const row = getComputedStyle(a)
        return [
          group.borderTopWidth,
          row.borderTopWidth,
          row.minHeight,
          b.getBoundingClientRect().top - a.getBoundingClientRect().bottom,
        ]
      })
    assert.equal(await section.getAttribute('data-variant'), 'auto')
    assert.deepEqual(await geometry(), ['1px', '0px', '40px', 1])
    const selected = first.getByRole('radio', { checked: true })
    await selected.focus()
    await fixture.evaluate(node =>
      node.setAttribute('data-theme', 'graphite-light')
    )
    assert.deepEqual(await geometry(), ['1px', '0px', '40px', 1])
    await mount({ pair: true, variant: 'grouped', width: 480 })
    assert.deepEqual(await geometry(), ['1px', '0px', '40px', 1])
    assert.ok(await selected.evaluate(node => document.activeElement === node))
    await mount({ pair: true, variant: 'auto', width: 480 })
    await fixture.evaluate(node =>
      node.setAttribute('data-theme', 'omarchy-nord-dark')
    )
    assert.deepEqual(await geometry(), ['1px', '0px', '40px', 1])
    await fixture.evaluate(node => node.removeAttribute('data-theme'))
    await mount({ pair: true, variant: 'auto', width: 160 })
    const rings = await rows.evaluate(node => {
      const [a, b] = node.children
      const buttons = a.querySelectorAll('[role="radio"]')
      return (
        b.querySelector('[role="radio"]').getBoundingClientRect().top -
        buttons[buttons.length - 1].getBoundingClientRect().bottom
      )
    })
    assert.equal(rings, 21)

    // The panel and swatches use the host card corner even when the
    // nested preview is painted with a different theme.
    await page.goto(
      new URL('?theme=lime-light#/preferences', server.resolvedUrls.local[0])
        .href
    )
    await page
      .locator('.dz-preference-section[data-variant="grouped"]')
      .waitFor()
    const variants = page
      .locator('.gk-section')
      .filter({ hasText: 'Section variants' })
    assert.deepEqual(
      await variants
        .locator('.dz-preference-section')
        .evaluateAll(nodes => nodes.map(node => node.dataset.variant)),
      ['auto', 'grouped', 'plain']
    )
    const fills = await variants.evaluate((node, themes) => {
      const root = document.documentElement
      const background = selector =>
        getComputedStyle(node.querySelector(selector)).backgroundColor
      return themes.map(theme => {
        root.dataset.theme = theme
        const style = getComputedStyle(root)
        const rgb = role =>
          style
            .getPropertyValue('--color-' + role)
            .trim()
            .slice(1)
            .match(/../g)
            .map(byte => parseInt(byte, 16))
        const paper = rgb('surface')
        const column = rgb('surface-column')
        const channels = theme.startsWith('lime-')
          ? rgb('surface-muted')
          : paper.map((v, i) =>
              theme.endsWith('-dark')
                ? Math.round(v * 0.96 + 255 * 0.04)
                : Math.round((v + column[i]) / 2)
            )
        const rows = '.dz-preference-section__rows'
        return {
          theme,
          expected: 'rgb(' + channels.join(', ') + ')',
          automatic: background('[data-variant="auto"] ' + rows),
          grouped: background('[data-variant="grouped"] ' + rows),
        }
      })
    }, THEMES)
    for (const { theme, expected, automatic, grouped } of fills) {
      assert.equal(automatic, expected, theme + ' auto')
      assert.equal(grouped, expected, theme + ' grouped')
    }
    for (const [theme, tileRadius, swatchRadius] of [
      ['lime-light', '12px', '9999px'],
      ['cobalt-light', '12px', '8px'],
      ['graphite-light', '10px', '7px'],
      ['omarchy-tokyo-night-light', '0px', '0px'],
    ]) {
      await page.evaluate(
        name => document.documentElement.setAttribute('data-theme', name),
        theme
      )
      for (const [selector, expectedRadius] of [
        ['.gk-themes__tile', tileRadius],
        ['.dz-preference-themes__swatch', swatchRadius],
        ['.dz-preference-themes__window', swatchRadius],
      ]) {
        const corners = await page
          .locator(selector)
          .evaluateAll(nodes => [
            ...new Set(nodes.map(node => getComputedStyle(node).borderRadius)),
          ])
        assert.deepEqual(corners, [expectedRadius], theme + ' ' + selector)
      }
      const columns = await page
        .locator('.gk-section .dz-preferences')
        .evaluateAll(nodes =>
          nodes.map(node => {
            const { left, width } = node.getBoundingClientRect()
            return [left, width]
          })
        )
      assert.equal(columns.length, 5)
      for (const column of columns) assert.deepEqual(column, columns[0])
      const edges = await variants
        .locator('.dz-preferences')
        .evaluate(section => {
          const positions = (selector, edge) =>
            Array.from(
              section.querySelectorAll(selector),
              node => node.getBoundingClientRect()[edge]
            )
          return {
            leading: positions(
              '.dz-section-label, .dz-preference-row__text',
              'left'
            ),
            trailing: positions('.dz-preference-row__trailing', 'right'),
          }
        })
      assert.equal(edges.leading.length, 9)
      assert.equal(edges.trailing.length, 6)
      for (const values of Object.values(edges)) {
        assert.ok(Math.max(...values) - Math.min(...values) < 0.5, theme)
      }
    }

    // Family swatches on the Choosing a theme story adapt to light and dark.
    await page.evaluate(() =>
      document.documentElement.setAttribute('data-theme', 'cobalt-light')
    )
    const lightSwatches = await page
      .locator('.dz-preference-themes__window')
      .evaluateAll(nodes =>
        nodes.map(node => ({
          theme: node.getAttribute('data-theme'),
          preview: node.hasAttribute('data-theme-preview'),
          background: getComputedStyle(node).backgroundColor,
        }))
      )
    assert.equal(lightSwatches[0].theme, '')
    assert.equal(lightSwatches[0].preview, true)
    assert.equal(lightSwatches[1].theme, 'cobalt-light')
    await page.evaluate(() =>
      document.documentElement.setAttribute('data-theme', 'cobalt-dark')
    )
    const darkSwatches = await page
      .locator('.dz-preference-themes__window')
      .evaluateAll(nodes =>
        nodes.map(node => ({
          theme: node.getAttribute('data-theme'),
          preview: node.hasAttribute('data-theme-preview'),
          background: getComputedStyle(node).backgroundColor,
        }))
      )
    assert.equal(darkSwatches[0].theme, 'lime-dark')
    assert.equal(darkSwatches[0].preview, false)
    assert.equal(darkSwatches[1].theme, 'cobalt-dark')
    assert.notEqual(darkSwatches[0].background, lightSwatches[0].background)
    assert.notEqual(darkSwatches[1].background, lightSwatches[1].background)
  } finally {
    await browser.close()
    await server.close()
  }
})

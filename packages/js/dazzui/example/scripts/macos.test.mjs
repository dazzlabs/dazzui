import assert from 'node:assert/strict'
import { test } from 'node:test'
import { fileURLToPath } from 'node:url'
import { chromium } from 'playwright'
import { createServer } from 'vite'

test('Mac themes use contextual controls without changing the other families', async t => {
  const server = await createServer({
    root: fileURLToPath(new URL('..', import.meta.url)),
    cacheDir: 'node_modules/.vite-macos-test',
    server: { host: '127.0.0.1', port: 0 },
    logLevel: 'silent',
  })
  await server.listen()
  t.after(() => server.close())
  const browser = await chromium.launch({
    executablePath: process.env.DAZZUI_CHROMIUM_EXECUTABLE || undefined,
  })
  t.after(() => browser.close())
  const page = await browser.newPage()
  await page.goto(
    new URL('conformance.html', server.resolvedUrls.local[0]).href
  )
  await page.waitForFunction(() => window.conformance)
  const show = (scene, theme = 'macos27-light') =>
    page.evaluate(
      ([id, name]) => window.conformance.show(id, name),
      [scene, theme]
    )
  const style = (selector, prop) =>
    page
      .locator(selector)
      .first()
      .evaluate((node, key) => getComputedStyle(node)[key], prop)
  for (const family of ['macos15', 'macos27']) {
    for (const mode of ['light', 'dark']) {
      await show('preferences/0', family + '-' + mode)
      assert.equal(await style('.dz-section-label', 'fontSize'), '13px')
      assert.equal(
        await style('.dz-preference-row__title', 'fontWeight'),
        '400'
      )
      assert.equal(
        await style('.dz-preference-row__subtitle', 'fontSize'),
        '11px'
      )
      assert.equal(await style('.dz-button', 'fontWeight'), '400')
      assert.equal(await style('.dz-preference-section__rows', 'rowGap'), '0px')
      assert.equal(
        await style('.dz-select', 'backgroundColor'),
        'rgba(0, 0, 0, 0)'
      )
      assert.equal(await style('.dz-select__pair', 'display'), 'block')
      assert.equal(
        await style('.dz-switch', 'width'),
        family === 'macos27' ? '36px' : '32px'
      )
      assert.equal(
        await style('.dz-switch__thumb', 'width'),
        family === 'macos27' ? '20px' : '14px'
      )
      const accent = await style('.dz-switch', 'backgroundColor')
      const choice = page.getByRole('combobox')
      await choice.press('Enter')
      await page.getByRole('option', { name: 'Chinese' }).click()
      assert.equal(await choice.innerText(), 'Chinese')
      const toggle = page.getByRole('switch')
      await toggle.press('Space')
      assert.equal(await toggle.getAttribute('aria-checked'), 'false')
      const section = page.locator('.dz-preference-section')
      await section.evaluate(node => node.setAttribute('data-variant', 'plain'))
      assert.equal(await style('.dz-preference-section__rows', 'rowGap'), '4px')
      await section.evaluate(node =>
        node.setAttribute('data-variant', 'grouped')
      )
      assert.equal(
        await style('.dz-preference-section__rows', 'borderTopWidth'),
        family === 'macos27' ? '0px' : '1px'
      )
      await section.evaluate(node =>
        node.setAttribute('data-theme', 'cobalt-light')
      )
      assert.equal(await style('.dz-select__pair', 'display'), 'none')
      assert.equal(await style('.dz-button', 'fontWeight'), '600')
      assert.equal(await toggle.getAttribute('aria-checked'), 'false')

      await show('menu/0', family + '-' + mode)
      const trigger = page.getByRole('button', { name: 'Actions' })
      await trigger.press('ArrowDown')
      const highlighted = '.dz-menu .dz-popup__item[data-highlighted]'
      // The first highlight can appear before the menu takes keyboard focus.
      await page.locator(highlighted + ':focus').waitFor()
      assert.equal(
        await style('.dz-menu', 'borderRadius'),
        family === 'macos27' ? '16px' : '10px'
      )
      assert.equal(await style(highlighted, 'backgroundColor'), accent)
      assert.equal(await style(highlighted, 'color'), 'rgb(255, 255, 255)')
      await page.keyboard.press('ArrowDown')
      assert.equal(
        await style(highlighted + ' .dz-key-cap', 'color'),
        'rgb(255, 255, 255)'
      )
      await page.keyboard.press('Escape')
      await page.locator('.dz-menu').waitFor({ state: 'hidden' })
    }
  }

  await show('segmented-control/0')
  assert.equal(
    await style('.dz-segmented-control__segment[data-pressed]', 'fontWeight'),
    '500'
  )
  await show('sidebar/0')
  assert.equal(await style('.dz-sidebar__menu-button', 'borderRadius'), '8px')
  await show('text-field/0')
  await page.locator('.dz-text-field').first().focus()
  assert.match(await style('.dz-text-field', 'boxShadow'), /0\.45/)
  await show('preferences/0', 'bright-light')
  assert.equal(await style('.dz-switch', 'width'), '32px')
  assert.equal(await style('.dz-preference-section__rows', 'rowGap'), '0px')
  assert.equal(await style('.dz-select__pair', 'display'), 'none')
})

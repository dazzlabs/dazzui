import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'

test('ScrollArea keeps keyboard and drag attached to the native viewport', async t => {
  const { page, show } = await desktopScene(t, 'scroll-area')
  const area = page.getByRole('region', { name: 'Project files' })
  const tracks = page.locator('.dz-scroll-area__track')
  await show(0)
  await tracks.waitFor({ state: 'attached' })
  assert.equal(await tracks.evaluate(n => getComputedStyle(n).opacity), '0')
  await page.keyboard.press('Tab')
  assert(await area.evaluate(n => n.matches(':focus-visible')))
  await page.keyboard.press('ArrowDown')
  await page.waitForFunction(() => document.activeElement.scrollTop > 0)
  await show('preview')
  const thumb = page.locator('.dz-scroll-area__thumb')
  await thumb.hover()
  const box = await thumb.boundingBox()
  await page.mouse.down()
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2 + 20)
  await page.mouse.up()
  assert(await area.evaluate(n => n.scrollTop > 0))
  await show(1)
  assert.equal(await tracks.getAttribute('data-orientation'), 'horizontal')
  await show(2, 'cobalt-dark')
  await tracks.nth(1).waitFor({ state: 'visible' })
  await area.evaluate(n => n.scrollTo(30, 30))
  await page.waitForSelector('[data-overflow-x-start][data-overflow-y-start]')
  assert.notEqual(
    await area.evaluate(n => getComputedStyle(n).maskImage),
    'none'
  )
})

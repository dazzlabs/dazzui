import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('StatusBar owns footer height, truncates and keeps actions reachable', async t => {
  const { page, show } = await desktopScene(t, 'status-bar')
  const bar = page.locator('.dz-status-bar')
  await show(0)
  assert.equal((await bar.boundingBox()).height, 24)
  await show(1)
  assert.equal((await bar.boundingBox()).height, 32)
  assert.deepEqual(
    await bar.boundingBox(),
    await page.locator('.dz-window-frame__footer').boundingBox()
  )
  assert.equal(
    await page.getByRole('progressbar').getAttribute('aria-valuenow'),
    '65'
  )
  await page.getByRole('button', { name: 'Ln 12' }).click()
  assert(await page.getByRole('button', { name: 'Ln 1' }).isVisible())
  await page.getByRole('button', { name: 'UTF-8' }).click()
  await page.getByText('UTF-16', { exact: true }).click()
  assert(await page.getByRole('button', { name: 'UTF-16' }).isVisible())
  await show(2)
  assert(
    await page
      .locator('.dz-status-bar__label')
      .first()
      .evaluate(el => el.scrollWidth > el.clientWidth)
  )
})

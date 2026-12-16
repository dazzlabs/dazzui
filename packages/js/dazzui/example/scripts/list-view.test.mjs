import { test } from 'node:test'
import assert from 'node:assert/strict'
import { desktopScene } from './desktop-scene.mjs'
test('ListView and GridList recycle items and preserve absolute navigation', async t => {
  const { page, show } = await desktopScene(t, 'list-view')
  await show(0)
  const list = page.getByRole('listbox')
  const rows = list.getByRole('option')
  assert.ok((await rows.count()) < 15)
  await rows.first().click()
  await list.press('End')
  await list.press('Space')
  assert.equal(
    await list.locator('[aria-selected=true]').innerText(),
    'Frame 20000'
  )
  await list.press('Home')
  assert.equal(await rows.first().getAttribute('aria-selected'), 'false')
  await show(1)
  await rows.first().click()
  await list.press('Shift+ArrowDown')
  assert.equal(await list.locator('[aria-selected=true]').count(), 4)
  await rows.nth(1).click({ modifiers: ['ControlOrMeta'] })
  assert.equal(await list.locator('[aria-selected=true]').count(), 3)
  await show(2)
  const head = list.locator('.dz-list-view__header').first()
  const before = (await head.boundingBox()).y
  await list.evaluate(el => {
    el.scrollTop = 320
  })
  await page.getByText('Frame 10011', { exact: true }).waitFor()
  assert.equal((await head.boundingBox()).y, before)
  await show(3)
  await list.press('End')
  await list.press('ArrowUp')
  await list.press('Space')
  assert.equal(
    await list.locator('[aria-selected=true]').innerText(),
    'Frame 19997'
  )
  await show(4)
  assert.equal(await page.getByRole('status').innerText(), 'No frames')
  await show(5)
  assert.equal(await page.getByRole('status').innerText(), 'Loading frames…')
  await show(6)
  await page.getByText('Frame 20000', { exact: true }).waitFor()
  assert.ok((await rows.count()) < 15)
})

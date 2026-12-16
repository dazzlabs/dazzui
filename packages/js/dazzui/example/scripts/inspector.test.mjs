import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'

test('Inspector keeps values, resizes from the left and leaves focus order when closed', async t => {
  const { page, show } = await desktopScene(t, 'inspector')
  await show(3)
  const width = page.getByRole('textbox', { name: 'Width' })
  await width.fill('42')
  const disclosure = page.getByRole('button', { name: 'Layout' })
  await disclosure.click()
  await width.waitFor({ state: 'hidden' })
  await disclosure.click()
  assert.equal(await width.inputValue(), '42')
  const handle = page.getByRole('separator')
  await handle.press('ArrowLeft')
  assert.ok(Number(await handle.getAttribute('aria-valuenow')) > 260)
  await page.getByRole('button', { name: 'Inspector' }).click()
  assert.equal(await page.getByRole('textbox').count(), 0)
  assert.equal(
    await page.locator('.dz-inspector').evaluate(el => el.inert),
    true
  )
  await show(0)
  assert.equal(await page.getByText('Mixed').count(), 2)
})

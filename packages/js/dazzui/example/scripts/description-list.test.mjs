import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('metadata retains its plain text and copies only the requested value', async t => {
  const { page, show } = await desktopScene(t, 'description-list')
  await page.context().grantPermissions(['clipboard-read', 'clipboard-write'])
  await show('preview')
  assert.equal(await page.locator('dt').count(), 4)
  await page.getByRole('button', { name: 'Copy Revision' }).click()
  await page.getByRole('button', { name: 'Copied' }).waitFor()
  assert.equal(
    await page.evaluate(() => navigator.clipboard.readText()),
    '8df2b03'
  )
})
test('controlled and local pages respect both ends and work from the keyboard', async t => {
  const { page, show } = await desktopScene(t, 'pagination')
  await show('preview')
  const button = name => page.getByRole('button', { name, exact: true })
  await button('Next page').press('Enter')
  assert.equal(await page.locator('[aria-current=page]').textContent(), '8')
  assert.equal(await page.getByText('…', { exact: true }).count(), 2)
  await button('Page 18').click()
  assert.ok(await button('Next page').isDisabled())
  await show(0)
  assert.ok(await button('Previous page').isDisabled())
  await button('Page 4').click()
  assert.equal(await page.locator('[aria-current=page]').textContent(), '4')
  await show(2)
  await button('Next page').click()
  await page.getByText('8 / 18').waitFor()
  await show(4)
  assert.ok(await button('Next page').isDisabled())
})

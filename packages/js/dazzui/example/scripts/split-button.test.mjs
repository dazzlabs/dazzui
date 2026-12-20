import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'

test('SplitButton keeps activation, focus and loading independent', async t => {
  const { page, show } = await desktopScene(t, 'split-button')
  const button = name => page.getByRole('button', { name, exact: true })
  await show('preview')
  const corner = () =>
    button('More actions').evaluate(
      n => getComputedStyle(n).borderTopRightRadius
    )
  const beforeOpen = await corner()
  await button('More actions').click()
  await page.getByRole('menu').waitFor()
  assert.equal(await corner(), beforeOpen)
  await page.getByRole('menuitem', { name: 'Save draft' }).click()
  await button('Saved').click()
  assert(await button('Sent').isVisible())
  await show(1)
  assert(await button('Send').isDisabled())
  assert(await button('More actions').isDisabled())
  await show(2)
  const pull = await button('Pull').boundingBox(),
    push = await button('Push').boundingBox()
  assert.equal(push.x - pull.x, pull.width - 1)
  await show(3)
  const first = await button('Pull').boundingBox(),
    second = await button('Push').boundingBox()
  assert.equal(second.y - first.y, first.height - 1)
  for (const theme of ['cobalt-light', 'graphite-dark']) {
    await show(4, theme)
    const sync = button('Synchronize')
    const before = await sync.boundingBox()
    await sync.click()
    assert(await sync.isDisabled())
    assert.equal(await sync.getAttribute('aria-busy'), 'true')
    assert.deepEqual(await sync.boundingBox(), before)
    await button('Cancel').click()
    assert(await sync.isEnabled())
  }
  await show(5)
  const publish = button('Publish')
  await page.keyboard.press('Tab')
  assert(await publish.evaluate(n => n === document.activeElement))
  assert.equal(await publish.getAttribute('aria-disabled'), 'true')
})

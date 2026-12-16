import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('Banner spans the panel, separates retry and dismissal and announces changes', async t => {
  const { page, show } = await desktopScene(t, 'banner')
  const banner = page.locator('.dz-banner')
  for (const [i, tint] of [
    'neutral',
    'primary',
    'success',
    'warning',
    'danger',
  ].entries()) {
    await show(i)
    assert.equal(await banner.getAttribute('data-tint'), tint)
    assert(
      await banner.evaluate(node => {
        const css = getComputedStyle(node),
          parent = node.parentElement,
          box = getComputedStyle(parent)
        return (
          css.borderRadius === '0px' &&
          css.borderTopWidth === '0px' &&
          parseFloat(css.borderBottomWidth) > 0 &&
          node.offsetWidth ===
            parent.clientWidth -
              parseFloat(box.paddingLeft) -
              parseFloat(box.paddingRight)
        )
      })
    )
  }
  assert(await page.getByRole('alert').isVisible())
  await page.getByRole('button', { name: 'Retry' }).click()
  assert.equal(
    await page.getByRole('status').innerText(),
    'All changes synced.'
  )
  await show(3)
  await page.getByRole('button', { name: 'Dismiss' }).click()
  assert.equal(await banner.count(), 0)
})

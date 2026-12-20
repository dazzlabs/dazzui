import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('read-only content, aligned changes, event order and finite graphs', async t => {
  const { page, show } = await desktopScene(t, 'extras')
  await show('preview')
  assert.equal(await page.getByRole('heading').innerText(), 'Release notes')
  assert.match(await page.locator('blockquote').innerText(), /Ready/)
  assert.match(await page.locator('pre').innerText(), /cobalt/)
  await show(0)
  assert.equal(await page.getByRole('row').count(), 3)
  assert(await page.getByRole('checkbox', { name: 'Build' }).isChecked())
  assert(await page.getByRole('checkbox', { name: 'Publish' }).isDisabled())
  await show(1)
  assert.equal(await page.locator('[data-change]').count(), 5)
  assert.equal(await page.locator('[data-change="add"]').count(), 2)
  await show(2)
  assert.equal(await page.locator('[data-change]').count(), 8)
  assert.equal(await page.locator('[data-change="remove"]').count(), 1)
  await show(3)
  assert.deepEqual(await page.locator('time').allTextContents(), [
    '09:00',
    '09:12',
    '09:14',
  ])
  for (const [i, tone] of ['success', 'danger', 'neutral'].entries()) {
    await show(i + 4)
    assert.equal(await page.locator('.dz-stat').getAttribute('data-tone'), tone)
    const points = await page.locator('polyline').getAttribute('points')
    assert(!/NaN|Infinity/.test(points))
    if (i === 2) assert(points.split(' ').every(p => p.endsWith(',16')))
  }
})

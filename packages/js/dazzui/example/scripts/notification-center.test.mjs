import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('notification history separates cancellation, retry, read and clear', async t => {
  const { page, show } = await desktopScene(t, 'notification-center')
  page.setDefaultTimeout(4000)
  await show('preview')
  const click = name => page.getByRole('button', { name, exact: true }).click()
  assert.equal(await page.getByLabel('1 unread').count(), 1)
  assert.equal(await page.getByText('62%').count(), 1)
  assert.equal(await page.getByLabel('Clear Syncing library').count(), 0)
  assert.equal(await page.getByText('Couldn’t write to Downloads.').count(), 1)
  await click('Cancel')
  assert.equal(await page.getByRole('progressbar').count(), 0)
  await click('Retry')
  await page.getByText('Export saved').waitFor()
  const dismissWarning = page.getByLabel('Clear Disk space is low')
  await dismissWarning.hover()
  assert.equal(
    await dismissWarning.evaluate(node => getComputedStyle(node).opacity),
    '1'
  )
  await click('Read all')
  assert.equal(await page.getByLabel('Unread').count(), 0)
  const dismiss = page.getByLabel('Clear Sync stopped')
  await dismiss.focus()
  assert.equal(
    await dismiss.evaluate(node => getComputedStyle(node).opacity),
    '1'
  )
  await dismiss.press('Enter')
  assert.equal(await page.getByRole('listitem').count(), 2)
  await click('Clear history')
  await page.getByText('No notifications').waitFor()
  await show(2)
  const history = page.locator(
    '.dz-notifications__history .dz-scroll-area__viewport'
  )
  const task = page.getByRole('progressbar')
  const initial = await task.boundingBox()
  assert(
    await history.evaluate(node => {
      node.scrollTop = 200
      return node.scrollTop > 0
    })
  )
  assert.deepEqual(await task.boundingBox(), initial)
  await click('Clear history')
  assert.equal(await task.getAttribute('aria-valuenow'), '62')
  assert(await page.getByLabel('Clear history').isDisabled())
  assert(await page.getByLabel('Read all').isDisabled())
  assert.equal(await page.getByText('Earlier').count(), 0)
  await click('Cancel')
  await page.getByText('Sync stopped').waitFor()
  assert(await page.getByLabel('Clear history').isEnabled())
  await show(1)
  await click('Import')
  await page.locator('.dz-toast__dismiss').click()
  await click('History')
  await page.locator('.dz-notifications').getByText('Import finished').waitFor()
})

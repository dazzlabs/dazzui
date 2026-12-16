import assert from 'node:assert/strict'
import { test } from 'node:test'
import { dockPanel, restoreDock, groups } from '@dazzlabs/dazzui/dock'
import { desktopScene } from './desktop-scene.mjs'
test('dock layouts survive JSON and never duplicate panels', () => {
  const tabs = ['a', 'b', 'c']
  const group = { tabs, active: 'a' }
  const serialize = root =>
    JSON.stringify({ version: 1, root, bottomOpen: true, bottomPercent: 30 })
  for (const edge of ['left', 'right', 'top', 'bottom']) {
    const root = dockPanel(group, 'a', 'b', edge)
    assert.equal(groups(root).length, 2)
    assert.deepEqual(restoreDock(serialize(root), tabs).root, root)
    assert.equal(groups(dockPanel(root, 'a', 'b', 'center')).length, 1)
    assert.equal(restoreDock(serialize({ ...root, percent: 0 }), tabs), null)
  }
  assert.equal(
    restoreDock(serialize({ ...group, tabs: [...tabs, 'c'] }), tabs),
    null
  )
  assert.equal(restoreDock(serialize({ ...group, active: 'd' }), tabs), null)
})
test('drag, merge, toggle terminal and restore saved proportions', async t => {
  const { page, show } = await desktopScene(t, 'dock-area')
  await show('preview')
  const groups = page.locator('.dz-dock-group')
  await page
    .getByRole('tab', { name: 'app.ts' })
    .dragTo(groups, { targetPosition: { x: 515, y: 100 } })
  assert.equal(await groups.count(), 2)
  await page.getByText('Terminal', { exact: false }).first().click()
  await page.getByText('Save layout').click()
  await page
    .getByLabel('Move app.ts')
    .selectOption({ label: 'Merge · index.ts' })
  assert.equal(await groups.count(), 1)
  await page.getByText('Restore layout').click()
  assert.equal(await groups.count(), 2)
  assert(await page.getByText(/Ready in/).isVisible())
})

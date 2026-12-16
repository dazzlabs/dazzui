import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('local actions, guidance, validation, busy state and shortcut filtering', async t => {
  const { page, show } = await desktopScene(t, 'guidance')
  const button = name => page.getByRole('button', { name, exact: true })
  await show(0)
  await button('Delete').click()
  await button('Cancel').click()
  await button('Delete').first().click()
  await page.locator('.dz-popover').getByText('Delete', { exact: true }).click()
  assert(await button('Deleted').isDisabled())
  await show(1)
  await button('Tour').click()
  await button('Next').click()
  await button('Done').click()
  await show(2)
  await button('Next').click()
  assert.equal(
    await page.getByRole('alert').innerText(),
    'Enter a workspace name.'
  )
  await page.getByPlaceholder('Workspace name').fill('Studio')
  await button('Next').click()
  await button('Back').click()
  assert.equal(
    await page.getByPlaceholder('Workspace name').inputValue(),
    'Studio'
  )
  await button('Next').click()
  await button('Finish').click()
  assert(await page.getByText('Workspace created').isVisible())
  await show(3)
  assert(
    await page
      .locator('.dz-loading-overlay > div')
      .first()
      .evaluate(node => {
        node.querySelector('button').focus()
        return node.inert && !node.contains(document.activeElement)
      })
  )
  await show(4)
  assert(await button('Sync now').isEnabled())
  await show(5)
  await page.keyboard.press('Meta+?')
  const field = page.getByPlaceholder('Search shortcuts')
  await field.fill('project')
  assert(await page.getByText('Open project').isVisible())
  assert.equal(await page.getByText('Help', { exact: true }).count(), 0)
  await field.fill('missing')
  assert(await page.getByText('No shortcuts found').isVisible())
  await button('Done').click()
})

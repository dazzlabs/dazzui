import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('arrow keys cross groups, skip disabled views and update the sidebar', async t => {
  const { page, show } = await desktopScene(t, 'activity-bar')
  const button = name => page.getByRole('button', { name, exact: true })
  await show(1)
  await button('Files').press('ArrowDown')
  assert.equal(await button('Mail').getAttribute('aria-pressed'), 'true')
  await page.keyboard.press('ArrowDown')
  assert.equal(await button('Settings').getAttribute('aria-pressed'), 'true')
  await page.keyboard.press('ArrowDown')
  assert.equal(await button('Files').getAttribute('aria-pressed'), 'true')
  await show(2)
  await button('Search').click()
  await page.getByText('Recent searches').waitFor()
  await button('Mail').hover()
  await page
    .locator('.dz-tooltip')
    .filter({ hasText: 'Mail' })
    .waitFor({ timeout: 3500 })
})

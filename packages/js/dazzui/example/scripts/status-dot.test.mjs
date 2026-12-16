import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('indicators have accessible names and honor reduced motion', async t => {
  const { page, show } = await desktopScene(t, 'status-dot')
  await page.emulateMedia({ reducedMotion: 'reduce' })
  await show(1)
  assert.equal(
    await page
      .getByLabel('Busy')
      .evaluate(el => getComputedStyle(el).animationName),
    'none'
  )
})
test('copy only confirms a successful write and resets', async t => {
  const { page, show } = await desktopScene(t, 'copy-button')
  await page.context().grantPermissions(['clipboard-read', 'clipboard-write'])
  await show(0)
  const button = page.getByRole('button')
  await button.click()
  await page.getByText('Copied').waitFor()
  assert.equal(
    await page.evaluate(() => navigator.clipboard.readText()),
    'atlas'
  )
  await page.getByText('Copy', { exact: true }).waitFor()
  await page.evaluate(() =>
    Object.defineProperty(navigator, 'clipboard', { value: undefined })
  )
  await button.click()
  assert.equal(await button.textContent(), 'Copy')
})
test('heading level and line limits', async t => {
  const { page, show } = await desktopScene(t, 'typography')
  await show(4)
  assert.equal(
    await page.getByRole('heading', { level: 1 }).textContent(),
    'Workspace'
  )
  await show(3)
  const lines = await page
    .locator('.dz-typography')
    .evaluate(
      el => el.clientHeight / parseFloat(getComputedStyle(el).lineHeight)
    )
  assert.equal(Math.round(lines), 2)
})

import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('find and replace forwards actions and protects empty result sets', async t => {
  const { page, show } = await desktopScene(t, 'find-replace-bar')
  await show('preview')
  const field = page.getByRole('textbox', { name: 'Find' })
  const status = page.getByRole('status')
  await field.press('Enter')
  assert.equal(await status.innerText(), '3 / 14')
  await field.press('Shift+Enter')
  assert.equal(await status.innerText(), '2 / 14')
  const toggle = page.getByRole('button', { name: 'Match case' })
  await toggle.click()
  assert.equal(await toggle.getAttribute('aria-pressed'), 'true')
  await page.getByRole('button', { name: 'Toggle replace' }).click()
  await page.getByRole('textbox', { name: 'Replace' }).press('Enter')
  assert.equal(await status.innerText(), '2 / 13')
  await page.getByRole('button', { name: 'Replace all' }).click()
  assert.equal(await status.innerText(), 'No results')
  assert.ok(await page.getByRole('button', { name: 'Next match' }).isDisabled())
  await field.press('Escape')
  assert.equal(await page.getByRole('search').count(), 0)
})

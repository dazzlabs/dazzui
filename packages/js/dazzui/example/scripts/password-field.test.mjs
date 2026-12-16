import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('PasswordField preserves input focus and native form semantics', async t => {
  const { page, show } = await desktopScene(t, 'password-field')
  await show('preview')
  const input = page.locator('input')
  assert.equal(await input.getAttribute('type'), 'password')
  assert.equal(await input.getAttribute('autocomplete'), 'current-password')
  await input.fill('only-a-test')
  await page.getByRole('button', { name: 'Show password' }).click()
  assert(await input.evaluate(n => document.activeElement === n))
  assert.equal(await input.getAttribute('type'), 'text')
  assert.equal(await input.inputValue(), 'only-a-test')
  await page.getByRole('button', { name: 'Hide password' }).click()
  assert.equal(await input.getAttribute('type'), 'password')
  await input.evaluate(n =>
    n.dispatchEvent(
      new KeyboardEvent('keydown', {
        bubbles: true,
        modifierCapsLock: true,
        key: 'A',
      })
    )
  )
  assert(await page.getByText('Caps Lock').isVisible())
  await input.blur()
  assert.equal(await page.getByText('Caps Lock').count(), 0)
  await show(1)
  assert.equal(await input.getAttribute('autocomplete'), 'new-password')
  await page.getByRole('button', { name: 'Hide password' }).click()
  assert.equal(await input.getAttribute('type'), 'password')
  await show(2)
  assert.equal(await input.getAttribute('aria-invalid'), 'true')
  await show(3)
  assert(await input.isDisabled())
  assert(await page.getByRole('button').isDisabled())
})

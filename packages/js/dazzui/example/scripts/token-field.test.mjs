import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'

test('TokenField selects, creates, navigates and removes chips without losing hidden values', async t => {
  const { page, show } = await desktopScene(t, 'token-field')
  const input = page.getByRole('combobox')
  const chips = page.locator('.dz-tag__label')
  const key = k => page.keyboard.press(k)
  async function paste(text) {
    await input.evaluate((el, text) => {
      const data = new DataTransfer()
      data.setData('text/plain', text)
      el.dispatchEvent(
        new ClipboardEvent('paste', {
          clipboardData: data,
          bubbles: true,
          cancelable: true,
        })
      )
    }, text)
  }
  await show(0)
  await input.click()
  await page.getByRole('option', { name: 'Design' }).click()
  await input.fill('Eng')
  await key('ArrowDown')
  await key('Enter')
  assert.deepEqual(await chips.allTextContents(), ['Design', 'Engineering'])
  await page.getByRole('button', { name: 'Remove Design' }).click()
  assert.deepEqual(await chips.allTextContents(), ['Engineering'])
  await show(1)
  await input.click()
  await paste('A, B; C\nA，Design')
  assert.deepEqual(await chips.allTextContents(), ['Design', 'A', 'B', 'C'])
  await page.keyboard.type('Other,New')
  await key('Enter')
  assert.deepEqual(await chips.allTextContents(), [
    'Design',
    'A',
    'B',
    'C',
    'Other',
    'New',
  ])
  await key('ArrowLeft')
  await key('ArrowLeft')
  await key('Delete')
  assert.deepEqual(await chips.allTextContents(), [
    'Design',
    'A',
    'B',
    'C',
    'New',
  ])
  await show(2)
  assert.equal(await page.locator('.dz-tag:visible').count(), 2)
  await input.focus()
  assert.equal(await page.locator('.dz-tag:visible').count(), 5)
  await key('Backspace')
  assert.deepEqual(await chips.allTextContents(), [
    'Design',
    'Engineering',
    'Research',
    'Product',
  ])
  await show(3)
  assert.equal(await input.getAttribute('aria-invalid'), 'true')
  await show(4)
  assert(await input.isDisabled())
})

import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'

test('Command palette navigates, filters, runs and restores focus', async t => {
  const { page, show } = await desktopScene(t, 'command-palette')
  const input = page.getByRole('combobox')
  const active = () => page.getByRole('option', { selected: true }).innerText()
  const key = k => page.keyboard.press(k)
  const start = async i => {
    await show(i)
    await page.getByRole('button', { name: 'Run command' }).click()
    await input.waitFor()
    await page.waitForFunction(
      () => document.activeElement?.getAttribute('role') === 'combobox'
    )
  }
  await start('preview')
  assert.match(await active(), /New file/)
  const colors = () =>
    page
      .getByRole('option')
      .evaluateAll(nodes => nodes.map(n => getComputedStyle(n).backgroundColor))
  const before = await colors()
  assert.notEqual(before[0], before[1])
  await key('ArrowUp')
  const after = await colors()
  assert.equal(after[2], before[0])
  assert.equal(after[0], before[1])
  assert.match(await active(), /Settings/)
  await key('ArrowDown')
  await key('ArrowDown')
  await key('Enter')
  assert.match(await active(), /App.swift/)
  await key('Backspace')
  assert.match(await active(), /Open recent/)
  await key('Enter')
  await input.fill('views')
  assert.match(await active(), /Editor.swift/)
  await key('Enter')
  await page.getByRole('button', { name: 'Opened Editor.swift' }).waitFor()
  await page.getByRole('dialog').waitFor({ state: 'hidden' })
  await page.waitForFunction(
    () => document.activeElement?.textContent === 'Opened Editor.swift'
  )
  await page.getByRole('button', { name: 'Opened Editor.swift' }).click()
  await input.fill('zzzzz')
  assert(await page.getByText('No commands found').isVisible())
  await key('Escape')
  await page.getByRole('dialog').waitFor({ state: 'hidden' })
  await start(1)
  assert.equal(
    await page.getByRole('listbox').getAttribute('aria-busy'),
    'true'
  )
  await key('Enter')
  assert(await input.isVisible())
  await key('Escape')
  await start(2)
  assert(await page.getByText('No commands found').isVisible())
})

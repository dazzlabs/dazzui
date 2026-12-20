import assert from 'node:assert/strict'
import { test } from 'node:test'
import { desktopScene } from './desktop-scene.mjs'

test('Breadcrumb restores ancestors and commits only explicit edits', async t => {
  const { page, show } = await desktopScene(t, 'breadcrumb')
  const button = name => page.getByRole('button', { name, exact: true })
  const key = k => page.keyboard.press(k)
  const current = page.locator('nav > [aria-current="page"]')
  await show(0)
  assert.equal(await current.innerText(), 'Button.swift')
  await button('Parent folders').click()
  // The menu mounts in a portal. allTextContents reads immediately.
  const ancestors = page.getByRole('menuitem')
  await ancestors.first().waitFor()
  assert.deepEqual(await ancestors.allTextContents(), [
    'DazzUI',
    'Sources',
    'Views',
  ])
  await page.getByRole('menuitem', { name: 'DazzUI' }).click()
  await button('DazzUI').waitFor()
  assert.equal(await current.innerText(), 'DazzUI')
  await show(2)
  const nav = page.getByRole('navigation')
  await nav.evaluate(n => (n.style.width = '260px'))
  await button('Parent folders').waitFor()
  await nav.evaluate(n => (n.style.width = '512px'))
  await button('Views').waitFor()
  await button('Views').focus()
  await key('F2')
  const edit = page.getByRole('textbox')
  await edit.fill('Projects/Archive')
  await key('Escape')
  assert.equal(await current.innerText(), 'Button.swift')
  await button('Edit path').click()
  await edit.fill('Projects/Archive')
  await key('Enter')
  assert.equal(await current.innerText(), 'Archive')
})

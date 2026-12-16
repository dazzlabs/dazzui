import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'
test('all menu surfaces mix independent checks and branches', async t => {
  const { page, show } = await desktopScene(t, 'desktop-controls')
  page.setDefaultTimeout(4500)
  for (const id of ['preview', 0, 1]) {
    await show(id)
    const open = () =>
      page
        .getByText(id === 1 ? 'File' : 'Actions', { exact: true })
        .click({ button: id === 0 ? 'right' : 'left' })
    await open()
    await page.getByRole('separator').waitFor()
    assert.equal(await page.getByRole('heading').textContent(), 'Workspace')
    assert.equal(
      await page.getByText('Delete').locator('..').getAttribute('data-tone'),
      'danger'
    )
    await page.getByRole('menuitemcheckbox').click()
    await page.getByRole('menu').waitFor({ state: 'hidden' })
    await open()
    assert.equal(
      await page.getByRole('menuitemcheckbox').getAttribute('aria-checked'),
      'false'
    )
    await page.getByText('Export').hover()
    await page.getByText('PDF').click()
  }
})
test('pinned tabs keep their place through drag and drop', async t => {
  const { page, show } = await desktopScene(t, 'desktop-controls')
  await show(2)
  const tab = name => page.getByRole('tab', { name })
  await tab('Draft').dragTo(tab('Notes'))
  assert.deepEqual(await page.getByRole('tab').allTextContents(), [
    'Files',
    'Draft',
    'Notes',
  ])
  await tab('Files').dragTo(tab('Notes'))
  assert.deepEqual(await page.getByRole('tab').allTextContents(), [
    'Files',
    'Draft',
    'Notes',
  ])
})
test('marks and drag value work on both axes, directional keys follow the provider', async t => {
  const { page, show } = await desktopScene(t, 'desktop-controls')
  page.setDefaultTimeout(4500)
  for (const id of [3, 4]) {
    await show(id)
    const r = await page.locator('.dz-slider__control').boundingBox()
    assert.equal(await page.locator('.dz-slider__mark').count(), 5)
    const x = r.x + r.width / 2,
      y = r.y + r.height / 2
    await page.mouse.move(x, y)
    await page.mouse.down()
    await page.mouse.move(x + (id === 3 ? 60 : 0), y - (id === 4 ? 40 : 0), {
      steps: 6,
    })
    await page.locator('.dz-slider__tip').waitFor()
    assert.equal(await page.locator('.dz-slider__tip').textContent(), '75')
    await page.mouse.up()
    await page.locator('.dz-slider__tip').waitFor({ state: 'hidden' })
  }
  await show(7)
  await page.getByRole('slider').press('ArrowRight')
  assert.equal(await page.getByRole('slider').inputValue(), '24')
})
test('clear returns focus, counts graphemes and grows', async t => {
  const { page, show } = await desktopScene(t, 'desktop-controls')
  await show(5)
  await page.getByRole('button', { name: 'Clear' }).click()
  assert.equal(await page.locator('input').inputValue(), '')
  assert.ok(
    await page.locator('input').evaluate(el => el === document.activeElement)
  )
  await show(6)
  const field = page.locator('textarea')
  const start = await field.boundingBox()
  await field.fill('👩‍💻')
  assert.equal(
    await page.locator('.dz-text-field__counted span').textContent(),
    '1'
  )
  await field.fill('Long paragraph. '.repeat(50))
  assert.ok((await field.boundingBox()).height > start.height)
})

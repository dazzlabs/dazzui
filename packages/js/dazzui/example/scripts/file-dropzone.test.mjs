import assert from 'node:assert/strict'
import test from 'node:test'
import { desktopScene } from './desktop-scene.mjs'

test('panel and drop filter by extension, allow reselection, disable and remove', async t => {
  const { page, show } = await desktopScene(t, 'file-dropzone')
  await show('preview')
  const zone = page.locator('.dz-file-dropzone')
  const items = page.locator('.dz-file-item')
  const choose = async () => {
    const [chooser] = await Promise.all([
      page.waitForEvent('filechooser'),
      zone.click(),
    ])
    assert.ok(chooser.isMultiple())
    await chooser.setFiles(
      ['A.PNG', 'B.jpg', 'C.txt'].map(name => ({
        name,
        mimeType: 'application/octet-stream',
        buffer: Buffer.from('data'),
      }))
    )
    assert.equal(await items.count(), 2)
  }
  await choose()
  await page.getByRole('button', { name: 'Remove A.PNG' }).click()
  assert.equal(await items.count(), 1)
  await choose()
  const drop = async () => {
    const dataTransfer = await page.evaluateHandle(() => {
      const data = new DataTransfer()
      for (const name of ['D.jpg', 'E.txt'])
        data.items.add(new File(['data'], name))
      return data
    })
    await zone.dispatchEvent('dragover', { dataTransfer })
    if (await zone.isEnabled())
      await page
        .locator('.dz-file-dropzone[data-targeted]')
        .waitFor({ timeout: 3000 })
    else assert.equal(await zone.getAttribute('data-targeted'), null)
    await zone.dispatchEvent('drop', { dataTransfer })
    assert.equal(await zone.getAttribute('data-targeted'), null)
  }
  await drop()
  assert.equal(await items.count(), 1)
  assert.match(await items.innerText(), /D.jpg/)
  await show(0)
  await drop()
  assert.equal(await items.count(), 0)
  await show(1)
  assert.equal(await page.locator('input').evaluate(el => el.multiple), false)
  await show(2)
  assert.ok(await page.locator('input').evaluate(el => el.webkitdirectory))
})

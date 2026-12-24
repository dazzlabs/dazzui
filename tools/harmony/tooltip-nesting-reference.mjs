import assert from 'node:assert/strict'
import { withReferenceBrowser } from './reference.mjs'

const results = []
await withReferenceBrowser(
  {
    name: 'tooltip-nesting',
    defaultDir:
      'packages/arkts/dazzui/example/entry/build/verification/tooltip-nesting',
    ensureDir: true,
    fixtureScript: `
import {createElement as h,StrictMode,useState} from 'react'
import {createRoot} from 'react-dom/client'
import {Tooltip} from '../../../src/components/tooltip'
import {IconButton} from '../../../src/components/icon-button'
import {Settings20Regular} from '@fluentui/react-icons'
import '../../../src/generated/style.css'
import '../../../src/styles/components.css'
import '../../src/styles/base.css'
function Fixture(){
 const [actions,setActions]=useState(0),[nested,setNested]=useState(true)
 return h('div',{style:{margin:'96px 128px',display:'flex',flexDirection:'column',alignItems:'start',gap:32}},
  h('button',{id:'before'},'Before icon'),
  h(Tooltip,{label:'Custom settings',side:'bottom'},nested
   ?h(IconButton,{id:'target',label:'Settings',onClick:()=>setActions(n=>n+1)},h(Settings20Regular))
   :h('button',{id:'target',onClick:()=>setActions(n=>n+1)},'Raw control')),
  h('span',{id:'actions'},String(actions)),
  h('button',{id:'replace',onClick:()=>setNested(v=>!v)},'Replace control'))
}
createRoot(document.getElementById('root')).render(h(StrictMode,null,h(Fixture)))
`,
  },
  async ({ openPage, writeJSON }) => {
    const { page } = await openPage({
      viewport: { width: 1000, height: 800 },
      hasTouch: true,
    })
    await page.locator('#target').waitFor()
    const hints = () => page.locator('.dz-tooltip').allTextContents()
    const check = async (name, expected, actions) => {
      await page.waitForTimeout(100)
      const actual = await hints()
      assert.deepEqual(actual, expected, name)
      assert.equal(
        await page.locator('#actions').textContent(),
        String(actions),
        name + ' actions'
      )
      results.push({ name, tooltips: actual, actions })
    }
    const focus = async () => {
      await page.locator('#before').tap()
      await page.keyboard.press('Tab')
    }
    await page.locator('#target').hover()
    await page.locator('.dz-tooltip').waitFor()
    await check('hover', ['Settings'], 0)
    assert.equal(
      await page
        .locator('.dz-tooltip')
        .evaluate(node => node.closest('[data-side]').dataset.side),
      'top'
    )
    await page.keyboard.press('Escape')
    await page.waitForTimeout(750)
    await check('hover-escape', [], 0)
    await page.mouse.move(20, 20)
    await focus()
    await check('focus', ['Settings'], 0)
    await page.keyboard.press('Enter')
    await page.waitForTimeout(750)
    await check('enter', [], 1)
    await page.locator('#target').tap()
    await check('touch', [], 2)
    await focus()
    await check('refocus', ['Settings'], 2)
    await page.keyboard.press('Escape')
    await check('focus-escape', [], 2)
    await page.locator('#replace').tap()
    await focus()
    await check('unwrapped', ['Custom settings'], 2)
    assert.equal(
      await page
        .locator('.dz-tooltip')
        .evaluate(node => node.closest('[data-side]').dataset.side),
      'bottom'
    )
    await page.locator('#replace').tap()
    await focus()
    await check('rewrapped', ['Settings'], 2)
    await page.keyboard.press('Space')
    await check('space', [], 3)
    writeJSON('react-tooltip-nesting.json', results)
  }
)
console.log(
  'React nested tooltip: ' +
    results.length +
    ' interaction/lifecycle checkpoints passed'
)

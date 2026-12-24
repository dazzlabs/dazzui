import assert from 'node:assert/strict'
import { test } from 'node:test'
import { fileURLToPath } from 'node:url'
import * as flutter from '../flutter.mjs'
import * as gpui from '../gpui.mjs'
import * as gtk4 from '../gtk4.mjs'
import * as harmony from '../harmony.mjs'
import * as nsh from '../nsh.mjs'
import { kebab, scenesJson } from '../scenes.mjs'
import {
  overlayPlatformStories,
  readBaseStories,
  StoryCompiler,
} from '../stories.mjs'
import * as swiftui from '../swiftui.mjs'
import * as winui from '../winui.mjs'

const root = fileURLToPath(new URL('../../../', import.meta.url))
const context = { kitValues: { TINTS: ['primary', 'neutral', 'danger'] } }

function mulberry32(seed) {
  let state = seed >>> 0
  return () => {
    state = (state + 0x6d2b79f5) >>> 0
    let t = Math.imul(state ^ (state >>> 15), 1 | state)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

const pick = (rng, list) => list[Math.floor(rng() * list.length)]

const wrapStory = (body, imports = '') => `
import { Button, Switch, Tag, TINTS, useToast } from '@dazzlabs/dazzui'
import { Settings20Regular } from '@fluentui/react-icons'
import { useState } from 'react'
import { Col, Row, Text } from '../components/stage'
import type { Story } from '../lib/story'
${imports}
${body}
export default story
`

test('BP4: codegen compilation is deterministic and overlay never mutates shared base stories', async () => {
  const baseA = await readBaseStories(root)
  const baseB = await readBaseStories(root)
  assert.deepEqual(baseA.stories, baseB.stories)

  const snapshotBefore = JSON.stringify(baseA.stories)
  const platforms = [undefined, 'flutter', 'swiftui', 'winui', 'gpui']
  for (const platform of platforms) {
    const a = overlayPlatformStories(baseA, platform)
    const b = overlayPlatformStories(baseB, platform)
    assert.deepEqual(a, b, `overlay mismatch for ${platform ?? 'base'}`)
    const scenesA = scenesJson(a)
    const scenesB = scenesJson(b)
    assert.equal(
      scenesA,
      scenesB,
      `scenesJson non-deterministic for ${platform ?? 'base'}`
    )
  }
  assert.equal(
    JSON.stringify(baseA.stories),
    snapshotBefore,
    'overlayPlatformStories or scenesJson mutated base.stories'
  )

  // Representative emitters produce byte-for-byte identical output across runs.
  const s1 = overlayPlatformStories(baseA)
  const s2 = overlayPlatformStories(baseB)
  scenesJson(s1)
  scenesJson(s2)
  assert.equal(flutter.storyDart(s1[0]), flutter.storyDart(s2[0]))
  assert.equal(swiftui.storySwift(s1[0]), swiftui.storySwift(s2[0]))
  assert.equal(winui.storyCs(s1[0]), winui.storyCs(s2[0]))
  assert.equal(gpui.storyRs(s1[0]), gpui.storyRs(s2[0]))
  assert.equal(gtk4.storyRust(s1[0]), gtk4.storyRust(s2[0]))
  assert.deepEqual(nsh.storyData(s1[0]), nsh.storyData(s2[0]))
  assert.equal(harmony.storiesETS([s1[0]]), harmony.storiesETS([s2[0]]))
})

test('BP4: every scene has unique sequential state slots and zero dangling slot references', async () => {
  const base = await readBaseStories(root)
  const allSets = [
    overlayPlatformStories(base),
    overlayPlatformStories(base, 'flutter'),
    overlayPlatformStories(base, 'swiftui'),
    overlayPlatformStories(base, 'winui'),
    [...overlayPlatformStories(base, 'gpui'), ...gpui.readReactStories(root)],
  ]
  for (const stories of allSets) {
    for (const story of stories) {
      const scenes = [
        [`${story.id}/preview`, story.preview],
        ...story.examples.map((ex, i) => [`${story.id}/${i}`, ex.scene]),
      ]
      for (const [sceneId, scene] of scenes) {
        const slots = Object.keys(scene.state ?? {})
        // Slots must be contiguous s0..s{k-1} with no duplicates.
        assert.deepEqual(
          slots,
          slots.map((_, i) => `s${i}`),
          `${sceneId}: non-sequential state slots ${slots.join(', ')}`
        )
        const defined = new Set(slots)
        const walk = node => {
          if (Array.isArray(node)) return node.forEach(walk)
          if (!node || typeof node !== 'object') return
          if (typeof node.$state === 'string')
            assert.ok(
              defined.has(node.$state),
              `${sceneId}: dangling $state ${node.$state}`
            )
          if (Array.isArray(node.$do))
            for (const step of node.$do) {
              if (typeof step.set === 'string')
                assert.ok(
                  defined.has(step.set),
                  `${sceneId}: dangling set target ${step.set}`
                )
              if (typeof step.remove === 'string')
                assert.ok(
                  defined.has(step.remove),
                  `${sceneId}: dangling remove target ${step.remove}`
                )
            }
          Object.values(node).forEach(walk)
        }
        walk(scene.content)
      }
    }
  }
})

test('BP4: scenes.json specimen addresses form a strict bijection with compiled $at annotations', async () => {
  const base = await readBaseStories(root)
  const stories = overlayPlatformStories(base)
  const contract = JSON.parse(scenesJson(stories))
  const globalAddresses = new Set()
  const STAGE = new Set(['Row', 'Col', 'Frame', 'Text'])

  assert.equal(contract.stories.length, stories.length)
  for (let si = 0; si < stories.length; si++) {
    const story = stories[si]
    const contractStory = contract.stories[si]
    assert.equal(contractStory.id, story.id)
    const compiledScenes = [
      [`${story.id}/preview`, story.preview],
      ...story.examples.map((ex, idx) => [`${story.id}/${idx}`, ex.scene]),
    ]
    assert.equal(contractStory.scenes.length, compiledScenes.length)

    for (let ci = 0; ci < compiledScenes.length; ci++) {
      const [expectedSceneId, compiled] = compiledScenes[ci]
      const contractScene = contractStory.scenes[ci]
      assert.equal(contractScene.id, expectedSceneId)

      // Collect every $at written on the compiled AST.
      const astNodesByAt = new Map()
      const walkAst = node => {
        if (Array.isArray(node)) return node.forEach(walkAst)
        if (!node || typeof node !== 'object') return
        if ('$el' in node && '$at' in node) {
          assert.ok(
            !STAGE.has(node.$el),
            `${expectedSceneId}: stage element ${node.$el} must not have $at`
          )
          assert.ok(
            !astNodesByAt.has(node.$at),
            `${expectedSceneId}: duplicate $at ${node.$at}`
          )
          astNodesByAt.set(node.$at, node.$el)
        }
        Object.values(node).forEach(walkAst)
      }
      walkAst(compiled.content)

      assert.equal(
        astNodesByAt.size,
        contractScene.specimens.length,
        `${expectedSceneId}: $at count !== specimen count`
      )
      for (let i = 0; i < contractScene.specimens.length; i++) {
        const specimen = contractScene.specimens[i]
        const expectedAddress = `${expectedSceneId}/${i}`
        assert.equal(specimen.address, expectedAddress)
        assert.ok(
          !globalAddresses.has(specimen.address),
          `duplicate global specimen address ${specimen.address}`
        )
        globalAddresses.add(specimen.address)
        assert.ok(astNodesByAt.has(i), `${expectedSceneId}: missing $at=${i}`)
        assert.equal(
          kebab(astNodesByAt.get(i)),
          specimen.component,
          `${expectedAddress}: AST component mismatch`
        )
      }
    }
  }
  assert.ok(globalAddresses.size > 500, 'expected full specimen contract')
})

test('BP4: negative rejection fuzz — unsupported JSX, imports, hooks, live ops, and unmapped props fail closed', () => {
  const rng = mulberry32(0x4c0de004)
  const htmlTags = [
    'div',
    'span',
    'section',
    'button',
    'input',
    'p',
    'a',
    'svg',
  ]
  const badAttrs = ['style={{ padding: 4 }}', 'className="custom"']
  const badImports = [
    `import { x } from 'lodash'`,
    `import fs from 'node:fs'`,
    `import { useEffect } from 'react'`,
    `import { useMemo } from 'react'`,
    `import { UnknownStage } from '../components/stage'`,
  ]
  const badExprs = [
    '() => { const [n, setN] = useState(1); return <Button>{-n}</Button> }',
    '() => { const [n, setN] = useState(1); return <Button>{n - 1}</Button> }',
    '() => { const [n, setN] = useState(null); return <Button>{n ?? "x"}</Button> }',
    '() => { const [n, setN] = useState(0); return <Button onClick={() => { if (n) setN(1) }}>x</Button> }',
    '() => <Button>{`${new Date()}`}</Button>',
    '() => <Button>{`${new Set()}`}</Button>',
    '() => { const [v, setV] = useState({ a: 1 }); return <Button>{v.a}</Button> }',
  ]

  const compileFail = (source, label) =>
    assert.throws(
      () => new StoryCompiler('stories/fuzz.tsx', source, context).story(),
      Error,
      `Expected compiler rejection for: ${label}`
    )

  for (let i = 0; i < 40; i++) {
    const tag = pick(rng, htmlTags)
    compileFail(
      wrapStory(
        `const story: Story = { id: 'fuzz', name: 'Fuzz', summary: 'x', Preview: () => <Row><${tag}>bad</${tag}></Row>, examples: [] }`
      ),
      `html <${tag}>`
    )
    const attr = pick(rng, badAttrs)
    compileFail(
      wrapStory(
        `const story: Story = { id: 'fuzz', name: 'Fuzz', summary: 'x', Preview: () => <Button ${attr}>bad</Button>, examples: [] }`
      ),
      `attr ${attr}`
    )
  }
  for (const imp of badImports) {
    compileFail(
      wrapStory(
        `const story: Story = { id: 'fuzz', name: 'Fuzz', summary: 'x', Preview: () => <Button>x</Button>, examples: [] }`,
        imp
      ),
      imp
    )
  }
  for (const preview of badExprs) {
    compileFail(
      wrapStory(
        `const story: Story = { id: 'fuzz', name: 'Fuzz', summary: 'x', Preview: ${preview}, examples: [] }`
      ),
      preview
    )
  }

  // Unmapped component and unmapped prop must be rejected across ALL 6 desktop codegen targets.
  for (let i = 0; i < 15; i++) {
    const fakeProp = `bogusProp${Math.floor(rng() * 10000)}`
    const fakeEl = `BogusWidget${Math.floor(rng() * 10000)}`
    const badPropStory = {
      id: 'fuzz',
      name: 'Fuzz',
      summary: 'x',
      preview: { content: { $el: 'Button', props: { [fakeProp]: true } } },
      examples: [],
    }
    const badElStory = {
      id: 'fuzz',
      name: 'Fuzz',
      summary: 'x',
      preview: { content: { $el: fakeEl } },
      examples: [],
    }
    for (const [name, fn] of [
      ['flutter', s => flutter.unsupported([s])],
      ['swiftui', s => swiftui.unsupported([s])],
      ['winui', s => winui.unsupported([s])],
      ['gpui', s => gpui.unsupported([s])],
      ['nsh', s => nsh.unsupported([s])],
      ['gtk4', s => gtk4.sceneGaps('fuzz/preview', s.preview)],
      ['harmony', s => harmony.sceneGaps('fuzz/preview', s.preview)],
    ]) {
      assert.ok(fn(badPropStory).length > 0, `${name} accepted ${fakeProp}`)
      assert.ok(fn(badElStory).length > 0, `${name} accepted <${fakeEl}>`)
    }
  }
})

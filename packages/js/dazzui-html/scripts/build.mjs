import {
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  writeFileSync,
} from 'node:fs'
import { resolve } from 'node:path'

import { compile } from './compile.mjs'
import { buildShowcaseHtml } from './showcase.mjs'

const pkgRoot = resolve(import.meta.dirname, '..')
const distDir = resolve(pkgRoot, 'dist')
const examplesSrcDir = resolve(pkgRoot, 'examples')
const examplesDistDir = resolve(distDir, 'examples')
const skillRoot = resolve(pkgRoot, '..', '..', '..', 'skills', 'dazzui-html')
const skillAssetsDir = resolve(skillRoot, 'assets')
const skillRefsDir = resolve(skillRoot, 'references')

const { css, min, manifest, components } = compile()

mkdirSync(examplesDistDir, { recursive: true })
writeFileSync(resolve(distDir, 'dazzui-html.css'), css)
writeFileSync(resolve(distDir, 'dazzui-html.min.css'), min)
writeFileSync(
  resolve(distDir, 'manifest.json'),
  JSON.stringify(manifest, null, 2) + '\n'
)
writeFileSync(
  resolve(distDir, 'components.json'),
  JSON.stringify(components, null, 2) + '\n'
)

const exampleFiles = existsSync(examplesSrcDir)
  ? readdirSync(examplesSrcDir)
      .filter(name => name.endsWith('.html'))
      .sort()
  : []

for (const name of exampleFiles) {
  const html = readFileSync(resolve(examplesSrcDir, name), 'utf8')
  writeFileSync(
    resolve(examplesDistDir, name),
    html.replace('href="../dist/dazzui-html.css"', 'href="../dazzui-html.css"')
  )
}

// Standalone offline single-file showcase displaying all themes & all slots.
writeFileSync(
  resolve(pkgRoot, 'showcase.html'),
  buildShowcaseHtml(min, manifest, exampleFiles)
)

// Keep the standalone skill bundle in sync with dist/.
mkdirSync(skillAssetsDir, { recursive: true })
mkdirSync(skillRefsDir, { recursive: true })
writeFileSync(resolve(skillAssetsDir, 'dazzui-html.css'), css)
writeFileSync(resolve(skillAssetsDir, 'dazzui-html.min.css'), min)
writeFileSync(
  resolve(skillRefsDir, 'manifest.json'),
  JSON.stringify(manifest, null, 2) + '\n'
)
writeFileSync(
  resolve(skillRefsDir, 'components.json'),
  JSON.stringify(components, null, 2) + '\n'
)
for (const name of exampleFiles) {
  const html = readFileSync(resolve(examplesSrcDir, name), 'utf8')
  writeFileSync(
    resolve(skillAssetsDir, name),
    html.replace('href="../dist/dazzui-html.css"', 'href="./dazzui-html.css"')
  )
}

const kb = n => `${(Buffer.byteLength(n, 'utf8') / 1024).toFixed(1)} KB`
console.log(
  `✔  dazzui-html built (${Object.keys(manifest.slots).length} slots, ${exampleFiles.length} examples + showcase.html)`
)
console.log(`   dazzui-html.css     ${kb(css)}`)
console.log(`   dazzui-html.min.css ${kb(min)}`)

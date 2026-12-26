import assert from 'node:assert/strict'
import { createElement as h } from 'react'
import { createRequire } from 'node:module'
import { dirname, resolve } from 'node:path'
import { test } from 'node:test'
import { fileURLToPath } from 'node:url'

const pkgRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const requireFromExample = createRequire(
  resolve(pkgRoot, 'example/package.json')
)

test('Markdown parses and renders full CommonMark + GFM subset safely', async () => {
  const { Markdown } = await import('../dist/index.js')
  const extras = await import('../dist/extras.js')
  assert.equal(extras.Markdown, Markdown)
  const { renderToStaticMarkup } = requireFromExample('react-dom/server')

  const source = [
    '# Heading 1',
    '## Heading 2',
    '### Heading 3',
    '',
    'Paragraph with **bold *and italic***, ~~strike~~, `code` and &mdash; &amp; &#x2713;.',
    '',
    'See [inline](https://example.com "Docs"), [ref][r1], <https://auto.example>, bare https://bare.example/path_(1). and hi@example.com.',
    '',
    'Unsafe [js](javascript:alert(1)) and ![bad](javascript:alert(2)) and ![ok](https://example.com/a.png) and [fn][^note].',
    '',
    '> [!WARNING]',
    '> Alert body with<br>line break.',
    '',
    '- [x] Checked',
    '- [ ] Unchecked',
    '  - Nested item',
    '',
    '3. Ordered start',
    '4. Next item',
    '',
    '    indentedCode()',
    '',
    '| Col A | Col B | Col C |',
    '|-|:-:|---:|',
    '| a \\| b | center | 100 |',
    '| row 2 | middle | 200 |',
    '',
    '---',
    '',
    '```ts',
    'const closed = true',
    '```',
    '',
    '[r1]: https://ref.example "Ref Title"',
    '[^note]: Footnote content here.',
  ].join('\n')

  const html = renderToStaticMarkup(h(Markdown, { source }))

  assert.match(html, /<h1>Heading 1<\/h1>/)
  assert.match(html, /<h2>Heading 2<\/h2>/)
  assert.match(html, /<h3>Heading 3<\/h3>/)
  assert.match(html, /<strong>bold <em>and italic<\/em><\/strong>/)
  assert.match(html, /<del>strike<\/del>/)
  assert.match(html, /<code class="dz-code">code<\/code>/)
  assert.ok(html.includes('— &amp; ✓'))
  assert.match(html, /href="https:\/\/example\.com"/)
  assert.match(html, /href="https:\/\/ref\.example"/)
  assert.match(html, /href="https:\/\/auto\.example"/)
  assert.match(html, /href="https:\/\/bare\.example\/path_\(1\)"/)
  assert.match(html, /href="mailto:hi@example\.com"/)
  assert.ok(!html.includes('javascript:'))
  assert.match(html, /<img src="https:\/\/example\.com\/a\.png" alt="ok"/)
  assert.match(html, /data-alert="warning"/)
  assert.match(html, /<br\/>/)
  assert.match(html, /<ol start="3">/)
  assert.match(html, /indentedCode\(\)/)
  assert.match(html, /<td>a \| b<\/td>/)
  assert.match(html, /<td>row 2<\/td>/)
  assert.equal((html.match(/<table/g) ?? []).length, 1)
  assert.match(html, /text-align:center/)
  assert.match(html, /text-align:right/)
  assert.match(html, /<hr\/>/)
  assert.match(html, /const closed = true/)
  assert.match(html, /dz-markdown-footnotes/)
  assert.match(html, /Footnote content here\./)

  const streaming = renderToStaticMarkup(
    h(Markdown, { source: '```swift\nlet streaming = true' })
  )
  assert.match(streaming, /let streaming = true/)
})

test('Markdown supports compact density, breaks mode, and raw HTML safety', async () => {
  const { Markdown } = await import('../dist/index.js')
  const { renderToStaticMarkup } = requireFromExample('react-dom/server')

  const html = renderToStaticMarkup(
    h(Markdown, {
      source: 'Line one\nLine two\n\n<script>alert(1)</script>',
      compact: true,
      breaks: true,
    })
  )

  assert.match(html, /data-density="compact"/)
  assert.match(html, /Line one<br\/>Line two/)
  assert.ok(!html.includes('<script>'))
  assert.ok(html.includes('&lt;script&gt;alert(1)&lt;/script&gt;'))
})

import assert from 'node:assert/strict'
import { readFileSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { join } from 'node:path'

const requireExample = createRequire(
  new URL('../../../packages/js/dazzui/example/package.json', import.meta.url)
)
const { chromium } = requireExample('playwright')
const { createElement: h } = requireExample('react')
const { renderToStaticMarkup } = requireExample('react-dom/server')

export async function captureWeb({ repo, out, suite }, name) {
  const root = join(repo, 'packages/js')
  const react = name === 'react'
  const { Text } = react
    ? await import('../../../packages/js/dazzui/dist/index.js')
    : {}
  const css = (
    react
      ? ['dazzui/src/generated/style.css', 'dazzui/dist/components.css']
      : ['dazzui-html/dist/dazzui-html.min.css']
  )
    .map(file => readFileSync(join(root, file), 'utf8'))
    .join('\n')
  const browser = await chromium.launch({
    executablePath: process.env.DAZZUI_CHROMIUM_EXECUTABLE,
  })
  try {
    const page = await browser.newPage({
      viewport: { width: 576, height: suite.height },
      deviceScaleFactor: 2,
      offline: true,
      javaScriptEnabled: false,
    })
    const labels = [0, 1].flatMap(column =>
      suite.rows.map(row => {
        const props = {
          id: column + '-' + row.id,
          style: {
            position: 'absolute',
            left: 8 + 288 * column,
            top: row.top,
            width: row.width,
            whiteSpace: row.limit ? 'nowrap' : 'pre-wrap',
            fontFamily: column ? 'Arial' : undefined,
          },
        }
        if (react)
          return h(
            Text,
            { ...props, truncate: !!row.limit, tabularNums: row.tabular },
            row.text
          )
        if (row.tabular) {
          // Exercise the shipped HTML table rule for figures, at the same size as the other rows.
          return h(
            'div',
            { style: props.style },
            h(
              'table',
              {
                style: {
                  fontFamily: 'inherit',
                  fontSize: 'inherit',
                  lineHeight: 'inherit',
                },
              },
              h(
                'tbody',
                null,
                h(
                  'tr',
                  null,
                  h('td', { id: props.id, style: { padding: 0 } }, row.text)
                )
              )
            )
          )
        }
        return h(
          'span',
          {
            ...props,
            style: {
              ...props.style,
              ...(row.limit && {
                overflow: 'hidden',
                textOverflow: 'ellipsis',
              }),
            },
          },
          row.text
        )
      })
    )
    const body = renderToStaticMarkup(
      h(
        'body',
        {
          'data-theme': 'cobalt-light',
          'data-dazzui': react ? undefined : '',
          style: { margin: 0, background: 'white' },
        },
        ...labels
      )
    )
    await page.setContent(
      '<!doctype html><html lang="zh-CN"><meta charset="utf-8"><style>' +
        css +
        '</style>' +
        body +
        '</html>'
    )
    await page.evaluate(() => document.fonts.ready)
    const client = await page.context().newCDPSession(page)
    await client.send('DOM.enable')
    await client.send('CSS.enable')
    const { root: doc } = await client.send('DOM.getDocument')
    const records = { browser: browser.version() }
    for (const column of [0, 1]) {
      for (const row of suite.rows) {
        const id = column + '-' + row.id
        const selector = '[id="' + id + '"]'
        const result = await page.locator(selector).evaluate(el => {
          const range = document.createRange()
          range.selectNodeContents(el)
          const style = getComputedStyle(el)
          return {
            width: range.getBoundingClientRect().width,
            height: el.getBoundingClientRect().height,
            fontSize: style.fontSize,
            lineHeight: style.lineHeight,
            tabular: style.fontVariantNumeric,
            kerning: style.fontKerning,
            truncated:
              el.scrollWidth > el.clientWidth &&
              style.textOverflow === 'ellipsis' &&
              style.overflow === 'hidden',
          }
        })
        const { nodeId } = await client.send('DOM.querySelector', {
          nodeId: doc.nodeId,
          selector,
        })
        const { fonts } = await client.send('CSS.getPlatformFontsForNode', {
          nodeId,
        })
        records[id] = { ...result, fonts }
        assert.ok(
          fonts.some(f => f.glyphCount > 0),
          id
        )
        assert.equal(result.fontSize, '13px', id)
        assert.equal(result.lineHeight, '20px', id)
        assert.equal(result.height, (row.lines ?? 1) * 20, id)
        if (row.limit) assert.ok(result.truncated, id)
        if (row.tabular) {
          assert.equal(result.tabular, 'tabular-nums', id)
          assert.equal(result.kerning, 'none', id)
          if (column === 1)
            assert.ok(
              fonts.some(f => f.familyName === 'Arial'),
              id
            )
        }
      }
    }
    assert.ok(
      records['1-latin'].fonts.some(f => f.familyName === 'Arial'),
      'Arial control not available'
    )
    for (const column of [0, 1]) {
      assert.equal(
        records[column + '-ones'].width,
        records[column + '-zeros'].width,
        'Clock advance in column ' + column
      )
      assert.equal(
        records[column + '-amountOnes'].width,
        records[column + '-amountMixed'].width,
        'Amount advance in column ' + column
      )
    }
    assert.ok(
      records['1-han'].fonts.every(font => font.familyName !== 'Arial'),
      'Missing CJK fallback'
    )
    await page.screenshot({ path: join(out, name + '.png') })
    writeFileSync(join(out, name + '.json'), JSON.stringify(records, null, 2))
  } finally {
    await browser.close()
  }
}

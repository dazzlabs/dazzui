import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import test from 'node:test'

test('shared dazzui-tokens crate carries the complete toolkit-agnostic Rust tokens', () => {
  const read = path => readFileSync(new URL(path, import.meta.url), 'utf8')
  const shared = read(
    '../../packages/rust/dazzui-tokens/src/generated/theme_tokens.rs'
  )
  assert.match(shared, /pub struct ThemeTokens/)
  assert.match(shared, /pub static THEMES: &\[ThemeEntry\]/)
  assert.match(shared, /pub const FONT_UI: &\[&str\]/)
  assert.match(shared, /pub const FONT_DISPLAY: &\[&str\]/)
  assert.match(shared, /pub const FONT_CODE: &\[&str\]/)
  assert.match(shared, /TintIndex::Primary/)
  assert.doesNotMatch(shared, /use gpui|use nsh_core|#!\[allow/)
})

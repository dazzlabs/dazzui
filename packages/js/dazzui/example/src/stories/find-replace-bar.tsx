import { Button, FindReplaceBar } from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'
export const portable = false

function Find({ query = 'color', expanded = false, options = false }) {
  const [open, setOpen] = useState(true)
  const [lastQuery, setLastQuery] = useState(query)
  const [current, setCurrent] = useState(2)
  const [total, setTotal] = useState(query === 'absent' ? 0 : 14)
  if (!open) return <Button onClick={() => setOpen(true)}>Find</Button>
  return (
    <div style={{ position: 'relative', width: 496, height: 108 }}>
      <FindReplaceBar
        contained
        current={current}
        total={total}
        defaultValue={{
          query,
          expanded,
          replacement: 'tint',
          matchCase: options,
          wholeWord: options,
          regex: options,
        }}
        onValueChange={state => {
          if (state.query !== lastQuery) {
            setLastQuery(state.query)
            setTotal(state.query === 'absent' ? 0 : 14)
            setCurrent(1)
          }
        }}
        onAction={action => {
          if (action === 'close') setOpen(false)
          if (action === 'next') setCurrent((current % total) + 1)
          if (action === 'previous')
            setCurrent(((current + total - 2) % total) + 1)
          if (action === 'replaceAll') setTotal(0)
          if (action === 'replace') {
            setTotal(total - 1)
            setCurrent(Math.min(current, total - 1))
          }
        }}
      />
    </div>
  )
}

export default {
  id: 'find-replace-bar',
  name: 'FindReplaceBar',
  summary: 'A floating search panel with optional replacement actions.',
  Preview: () => <Find />,
  examples: [
    { title: 'Start a search', Demo: () => <Find query="" /> },
    { title: 'No results', Demo: () => <Find query="absent" /> },
    { title: 'Matching options', Demo: () => <Find options /> },
    { title: 'Replace', Demo: () => <Find expanded /> },
    {
      title: 'Replace without matches',
      Demo: () => <Find expanded query="absent" />,
    },
  ],
} satisfies Story

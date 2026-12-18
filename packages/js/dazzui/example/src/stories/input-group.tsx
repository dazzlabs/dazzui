import { Button, InputGroup, Select, TextField } from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'

export const portable = false

function RequestBar() {
  const [method, setMethod] = useState('GET')
  const [sent, setSent] = useState(false)
  return (
    <div style={{ width: 380 }}>
      <InputGroup aria-label="Request">
        <Select
          options={['GET', 'POST', 'PUT', 'DELETE'].map(value => ({
            value,
            label: value,
          }))}
          value={method}
          aria-label="Method"
          onValueChange={next => {
            if (next) setMethod(next)
            setSent(false)
          }}
        />
        <TextField
          aria-label="URL"
          defaultValue="https://api.example.org/v1/items"
          onChange={() => setSent(false)}
        />
        <Button onClick={() => setSent(true)}>{sent ? 'Sent' : 'Send'}</Button>
      </InputGroup>
    </div>
  )
}

function UnitInput() {
  return (
    <div style={{ width: 220 }}>
      <InputGroup aria-label="Timeout">
        <TextField aria-label="Timeout" defaultValue="300" />
        <span>ms</span>
      </InputGroup>
    </div>
  )
}

function SearchAction() {
  const [query, setQuery] = useState('')
  return (
    <div style={{ width: 320 }}>
      <InputGroup aria-label="Filter">
        <TextField
          aria-label="Query"
          placeholder="Search packages"
          value={query}
          onChange={event => setQuery(event.target.value)}
        />
        <Button variant="filled" onClick={() => setQuery('')}>
          Clear
        </Button>
      </InputGroup>
    </div>
  )
}

const story: Story = {
  id: 'input-group',
  name: 'InputGroup',
  summary: 'Compose fields, selectors and actions on a shared border.',
  Preview: RequestBar,
  examples: [
    { title: 'Method, URL and action', Demo: RequestBar },
    { title: 'Field with unit', Demo: UnitInput },
    { title: 'Field with primary action', Demo: SearchAction },
  ],
}

export default story

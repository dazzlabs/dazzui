import {
  EditableText,
  InputGroup,
  TextField,
  Select,
  Button,
  NumberField,
} from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'

export const portable = false

function Rename({
  doubleClick = false,
  disabled = false,
  showEditIcon = false,
}) {
  const [value, setValue] = useState('Coastline')
  return (
    <div style={{ width: 220 }}>
      <EditableText
        value={value}
        onValueChange={setValue}
        doubleClick={doubleClick}
        commitOnBlur={!doubleClick}
        disabled={disabled}
        showEditIcon={showEditIcon}
      />
    </div>
  )
}

function Request() {
  const [sent, setSent] = useState(false)
  return (
    <div style={{ width: 360 }}>
      <InputGroup aria-label="Request">
        <Select
          options={['GET', 'POST'].map(value => ({ value, label: value }))}
          defaultValue="GET"
          aria-label="Method"
          onValueChange={() => setSent(false)}
        />
        <TextField
          aria-label="URL"
          defaultValue="https://example.org"
          onChange={() => setSent(false)}
        />
        <Button onClick={() => setSent(true)}>{sent ? 'Sent' : 'Send'}</Button>
      </InputGroup>
    </div>
  )
}
export default {
  id: 'editable-text',
  name: 'EditableText',
  summary: 'Rename in place, combine fields and scrub numeric values.',
  Preview: () => <Rename />,
  examples: [
    {
      title: 'Double-click to edit, blur to cancel',
      Demo: () => <Rename doubleClick />,
    },
    { title: 'Disabled', Demo: () => <Rename disabled /> },
    { title: 'With edit icon', Demo: () => <Rename showEditIcon /> },
    { title: 'InputGroup with a method and action', Demo: Request },
    {
      title: 'InputGroup with a unit',
      Demo: () => (
        <div style={{ width: 220 }}>
          <InputGroup aria-label="Timeout">
            <TextField aria-label="Timeout" defaultValue="300" />
            <span>ms</span>
          </InputGroup>
        </div>
      ),
    },
    {
      title: 'Scrubbable NumberField',
      note: 'Drag Width. Hold Shift for large steps or Alt for fine steps.',
      Demo: () => (
        <div style={{ width: 220 }}>
          <NumberField
            defaultValue={120}
            min={0}
            max={500}
            unit="px"
            aria-label="Width"
            scrubbable
            scrubLabel="Width"
          />
        </div>
      ),
    },
  ],
} satisfies Story

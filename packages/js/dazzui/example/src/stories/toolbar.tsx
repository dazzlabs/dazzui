import { useState } from 'react'
import {
  TextBold20Regular,
  TextItalic20Regular,
  TextUnderline20Regular,
} from '@fluentui/react-icons'
import {
  Button,
  Icon,
  Toggle,
  Toolbar,
  ToolbarButton,
  ToolbarInput,
  ToolbarGroup,
  ToolbarSeparator,
} from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'

export const portable = false

function Formatting({ vertical = false, narrow = false, search = false }) {
  const [bold, setBold] = useState(true)
  const [italic, setItalic] = useState(false)
  const [underline, setUnderline] = useState(false)
  const [wrap, setWrap] = useState(false)
  const reset = () => {
    setBold(false)
    setItalic(false)
    setUnderline(false)
  }
  return (
    <Toolbar
      aria-label="Formatting"
      orientation={vertical ? 'vertical' : 'horizontal'}
      style={
        vertical ? { height: 190, width: 96 } : { width: narrow ? 202 : '100%' }
      }
      secondary={
        search
          ? []
          : [
              { label: 'Clear styles', onSelect: reset },
              {
                label: wrap ? 'Unwrap' : 'Wrap text',
                onSelect: () => setWrap(!wrap),
              },
            ]
      }
    >
      <ToolbarGroup aria-label="Text style">
        <ToolbarButton
          render={
            <Toggle label="Bold" pressed={bold} onPressedChange={setBold}>
              <Icon icon={TextBold20Regular} />
            </Toggle>
          }
        />
        <ToolbarButton
          render={
            <Toggle label="Italic" pressed={italic} onPressedChange={setItalic}>
              <Icon icon={TextItalic20Regular} />
            </Toggle>
          }
        />
        <ToolbarButton
          render={
            <Toggle
              label="Underline"
              pressed={underline}
              onPressedChange={setUnderline}
            >
              <Icon icon={TextUnderline20Regular} />
            </Toggle>
          }
        />
      </ToolbarGroup>
      <ToolbarSeparator />
      {search && <ToolbarInput aria-label="Find" placeholder="Find" />}
      <ToolbarButton
        render={<Button variant="plain" tint="neutral" />}
        onClick={reset}
      >
        Reset
      </ToolbarButton>
    </Toolbar>
  )
}

export default {
  id: 'toolbar',
  name: 'Toolbar',
  summary:
    'Group commands at a single tab stop and move secondary actions into a menu.',
  Preview: () => <Formatting />,
  examples: [
    { title: 'Groups and toggles', Demo: () => <Formatting /> },
    { title: 'Overflow', Demo: () => <Formatting narrow /> },
    { title: 'Vertical', Demo: () => <Formatting vertical /> },
    { title: 'Text entry', Demo: () => <Formatting search /> },
  ],
} satisfies Story

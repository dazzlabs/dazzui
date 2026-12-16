import {
  Button,
  Inspector,
  InspectorHeader,
  InspectorSection,
  InspectorRow,
  SidebarProvider,
  TextField,
} from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'

export const portable = false

function Panel({
  mixed = false,
  folded = false,
  width = 260,
  trigger = false,
}) {
  const [open, setOpen] = useState(true)
  return (
    <SidebarProvider
      style={{ width: trigger ? 460 : width, height: 230, overflow: 'hidden' }}
    >
      {trigger && (
        <div style={{ flex: 1 }}>
          <Button onClick={() => setOpen(!open)} aria-expanded={open}>
            Inspector
          </Button>
        </div>
      )}
      <Inspector
        open={open}
        onOpenChange={setOpen}
        defaultWidth={width}
        resizable={trigger}
      >
        <InspectorHeader>{mixed ? '2 layers' : 'Layer'}</InspectorHeader>
        <InspectorSection title="Layout" defaultOpen={!folded}>
          {['Width', 'Height'].map((label, index) => (
            <InspectorRow key={label} label={label} mixed={mixed && !index}>
              <TextField
                size="small"
                aria-label={label}
                defaultValue={index ? '180' : '320'}
              />
            </InspectorRow>
          ))}
        </InspectorSection>
        <InspectorSection title="Appearance">
          <InspectorRow label="Opacity" mixed={mixed}>
            <TextField size="small" aria-label="Opacity" defaultValue="100%" />
          </InspectorRow>
        </InspectorSection>
      </Inspector>
    </SidebarProvider>
  )
}
export default {
  id: 'inspector',
  name: 'Inspector',
  summary: 'Properties for the current selection.',
  Preview: () => <Panel />,
  examples: [
    { title: 'Multiple layers', Demo: () => <Panel mixed /> },
    { title: 'Folded section', Demo: () => <Panel folded /> },
    { title: 'Wide', Demo: () => <Panel width={340} /> },
    { title: 'Toggle and resize', Demo: () => <Panel trigger /> },
  ],
} satisfies Story

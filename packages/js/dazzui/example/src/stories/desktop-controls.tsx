import {
  Button,
  CSPProvider,
  ContextMenu,
  DirectionProvider,
  Menu,
  type MenuItem,
  Menubar,
  Slider,
  Tabs,
  TextField,
} from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'
export const portable = false

function Actions({
  surface = 'menu',
}: {
  surface?: 'menu' | 'context' | 'bar'
}) {
  const [checked, setChecked] = useState(true)
  const items: MenuItem[] = [
    { group: 'Workspace' },
    { label: 'Sidebar', checked, onSelect: () => setChecked(!checked) },
    { label: 'Export', items: [{ label: 'PDF' }, { label: 'Text' }] },
    { separator: true },
    { label: 'Delete', tone: 'danger' },
  ]
  if (surface === 'context')
    return (
      <ContextMenu items={items}>
        <Button>Actions</Button>
      </ContextMenu>
    )
  if (surface === 'bar') return <Menubar menus={[{ label: 'File', items }]} />
  return <Menu items={items} trigger={<Button>Actions</Button>} />
}
function Documents() {
  const [docs, setDocs] = useState(['Notes', 'Draft', 'Files'])
  const [selected, select] = useState('Notes')
  return (
    <div style={{ height: 36, display: 'flex' }}>
      <Tabs
        items={docs.map(label => ({
          label,
          value: label,
          pinned: label === 'Files',
          closable: true,
        }))}
        value={selected}
        onValueChange={select}
        onClose={name => {
          const next = docs.filter(doc => doc !== name)
          setDocs(next)
          if (name === selected) select(next[0] ?? 'Files')
        }}
        onReorder={(source, target) => {
          const next = docs.filter(doc => doc !== source)
          next.splice(docs.indexOf(target), 0, source)
          setDocs(next)
        }}
      />
    </div>
  )
}
const marks = [0, 25, 50, 75, 100]
function Scale({ vertical = false }: { vertical?: boolean }) {
  return (
    <div style={vertical ? { height: 160 } : { width: 240 }}>
      <Slider
        orientation={vertical ? 'vertical' : 'horizontal'}
        defaultValue={50}
        marks={marks}
        valueTooltip
      />
    </div>
  )
}
const story: Story = {
  id: 'desktop-controls',
  name: 'Desktop controls',
  summary: 'Menu structure, pinned documents, marked scales and text editing.',
  Preview: Actions,
  examples: [
    { title: 'Context menu', Demo: () => <Actions surface="context" /> },
    { title: 'Menubar', Demo: () => <Actions surface="bar" /> },
    { title: 'Pinned files and movable drafts', Demo: Documents },
    { title: 'Marked scale', Demo: Scale },
    { title: 'Vertical scale', Demo: () => <Scale vertical /> },
    {
      title: 'Clear input',
      Demo: () => (
        <TextField
          style={{ width: 260 }}
          clearable
          defaultValue="Design guide"
          placeholder="Search"
        />
      ),
    },
    {
      title: 'Growing notes',
      Demo: () => (
        <TextField
          style={{ width: 260 }}
          multiline
          autoGrow
          showCount
          rows={2}
          defaultValue="Three notes"
        />
      ),
    },
    {
      title: 'Right to left with a style nonce',
      Demo: () => (
        <CSPProvider nonce="example">
          <DirectionProvider direction="rtl">
            <div dir="rtl" style={{ width: 240 }}>
              <Slider defaultValue={25} />
            </div>
          </DirectionProvider>
        </CSPProvider>
      ),
    },
  ],
}
export default story

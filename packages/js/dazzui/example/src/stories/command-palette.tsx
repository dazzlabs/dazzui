import { useState } from 'react'
import {
  Document20Regular,
  Folder20Regular,
  Settings20Regular,
} from '@fluentui/react-icons'
import {
  Button,
  CommandPalette,
  Icon,
  type CommandItem,
} from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'

export const portable = false

function Launcher({
  loading = false,
  empty = false,
}: {
  loading?: boolean
  empty?: boolean
}) {
  const [open, setOpen] = useState(false)
  const [result, setResult] = useState('Run command')
  const items: CommandItem[] = [
    {
      id: 'new',
      label: 'New file',
      group: 'Workspace',
      icon: <Icon icon={Document20Regular} />,
      shortcut: '⌘N',
      onSelect: () => setResult('Created file'),
    },
    {
      id: 'open',
      label: 'Open recent',
      group: 'Workspace',
      icon: <Icon icon={Folder20Regular} />,
      items: [
        {
          id: 'app',
          label: 'App.swift',
          detail: 'Sources',
          onSelect: () => setResult('Opened App.swift'),
        },
        {
          id: 'view',
          label: 'Editor.swift',
          detail: 'Sources / Views',
          onSelect: () => setResult('Opened Editor.swift'),
        },
      ],
    },
    {
      id: 'settings',
      label: 'Settings',
      group: 'Application',
      icon: <Icon icon={Settings20Regular} />,
      shortcut: '⌘,',
      onSelect: () => setResult('Opened settings'),
    },
  ]
  return (
    <CommandPalette
      trigger={<Button>{result}</Button>}
      items={empty ? [] : items}
      open={open}
      onOpenChange={setOpen}
      loading={loading}
      footer="↑↓ Select  ·  ↵ Run  ·  Esc Close"
    />
  )
}

export default {
  id: 'command-palette',
  name: 'CommandPalette',
  summary: 'Search and execute grouped or nested commands from the keyboard.',
  Preview: Launcher,
  examples: [
    { title: 'Groups and recent files', Demo: Launcher },
    { title: 'Loading', Demo: () => <Launcher loading /> },
    { title: 'No matches', Demo: () => <Launcher empty /> },
  ],
} satisfies Story

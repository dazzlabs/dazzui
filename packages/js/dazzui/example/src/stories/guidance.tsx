import { useState, useEffect } from 'react'
import {
  Button,
  Popconfirm,
  TeachingTip,
  Wizard,
  TextField,
  LoadingOverlay,
  ShortcutsDialog,
} from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
function Confirm() {
  const [deleted, setDeleted] = useState(false)
  return (
    <Popconfirm
      trigger={
        <Button disabled={deleted}>{deleted ? 'Deleted' : 'Delete'}</Button>
      }
      title="Delete draft?"
      description="This cannot be undone."
      confirmLabel="Delete"
      onConfirm={() => setDeleted(true)}
    />
  )
}
function Tip() {
  return (
    <TeachingTip
      trigger={<Button>Tour</Button>}
      steps={[
        {
          title: 'Pin a project',
          description: 'Keep a project in the sidebar.',
        },
        {
          title: 'Open quickly',
          description: 'Press ⌘ K to search your projects.',
        },
      ]}
    />
  )
}
function Setup() {
  const [name, setName] = useState('')
  const [done, finish] = useState(false)
  return (
    <div style={{ width: 320 }}>
      {done ? (
        'Workspace created'
      ) : (
        <Wizard
          steps={[
            {
              label: 'Name',
              content: (
                <TextField
                  placeholder="Workspace name"
                  value={name}
                  onChange={e => setName(e.currentTarget.value)}
                />
              ),
              validate: () =>
                name.trim() ? undefined : 'Enter a workspace name.',
            },
            { label: 'Review', content: 'Create ' + name + '?' },
          ]}
          onFinish={() => finish(true)}
        />
      )}
    </div>
  )
}
function Loading({ busy = true }) {
  return (
    <LoadingOverlay busy={busy} label="Syncing">
      <div
        style={{
          width: 260,
          height: 96,
          display: 'grid',
          placeItems: 'center',
          background: 'var(--color-surface-muted)',
        }}
      >
        <Button>Sync now</Button>
      </div>
    </LoadingOverlay>
  )
}
function Shortcuts() {
  const [open, setOpen] = useState(false)
  useEffect(() => {
    function listen(e: KeyboardEvent) {
      if ((e.metaKey || e.ctrlKey) && e.key === '?') {
        e.preventDefault()
        setOpen(true)
      }
    }
    window.addEventListener('keydown', listen)
    return () => window.removeEventListener('keydown', listen)
  }, [])
  return (
    <ShortcutsDialog
      trigger={<Button>Shortcuts</Button>}
      open={open}
      onOpenChange={setOpen}
      groups={[
        {
          title: 'Workspace',
          items: [
            { label: 'Open project', keys: ['⌘', 'O'] },
            { label: 'Search', keys: ['⌘', 'K'] },
          ],
        },
        {
          title: 'Help',
          items: [{ label: 'Keyboard shortcuts', keys: ['⌘', '?'] }],
        },
      ]}
    />
  )
}
export default {
  id: 'guidance',
  name: 'Guidance',
  summary: 'Confirm an action, tour a feature and guide setup.',
  Preview: Confirm,
  examples: [
    { title: 'Popconfirm', Demo: Confirm },
    { title: 'TeachingTip', Demo: Tip },
    { title: 'Wizard', Demo: Setup },
    { title: 'LoadingOverlay', Demo: () => <Loading /> },
    { title: 'Ready', Demo: () => <Loading busy={false} /> },
    { title: 'ShortcutsDialog', Demo: Shortcuts },
  ],
} satisfies Story

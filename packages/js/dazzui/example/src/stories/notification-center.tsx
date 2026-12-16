import {
  Button,
  NotificationCenter,
  type NotificationItem,
  Popover,
  retainToast,
  ToastProvider,
  ToastViewport,
  useToast,
} from '@dazzlabs/dazzui'
import { useEffect, useState } from 'react'
import type { Story } from '../lib/story'
export const portable = false
function History({
  anchored = false,
  long = false,
}: {
  anchored?: boolean
  long?: boolean
}) {
  const toast = useToast()
  const done: NotificationItem = {
    id: 'sync',
    title: 'Library synced',
    timestamp: '10:42',
    severity: 'Complete',
    tint: 'success',
  }
  const [items, setItems] = useState<NotificationItem[]>([
    {
      id: 'sync',
      title: 'Syncing library',
      timestamp: '10:42',
      severity: 'In progress',
      progress: 62,
      onCancel: () =>
        setItems(old =>
          old.map(item =>
            item.id === 'sync'
              ? {
                  ...done,
                  title: 'Sync stopped',
                  severity: 'Canceled',
                  tint: 'neutral',
                }
              : item
          )
        ),
    },
    {
      id: 'export',
      title: 'Export failed',
      detail: 'Couldn’t write to Downloads.',
      timestamp: '10:40',
      severity: 'Error',
      tint: 'danger',
      action: {
        label: 'Retry',
        onClick: () =>
          setItems(old =>
            old.map(item =>
              item.id === 'export'
                ? { ...done, id: 'export', title: 'Export saved' }
                : item
            )
          ),
      },
    },
    {
      id: 'storage',
      title: 'Disk space is low',
      detail: '1.8 GB remaining on Macintosh HD.',
      timestamp: '10:36',
      severity: 'Warning',
      tint: 'warning',
      unread: false,
    },
    ...(long
      ? Array.from({ length: 12 }, (_, index) => ({
          ...done,
          id: 'build-' + index,
          title: 'Build ' + (12 - index) + ' finished',
          timestamp: '10:' + String(34 - index),
          unread: false,
        }))
      : []),
  ])
  useEffect(() => {
    if (!anchored) return
    const timer = setInterval(() => {
      setItems(old =>
        old.map(item => {
          if (item.progress === undefined) return item
          if (item.progress >= 99)
            return {
              ...item,
              progress: undefined,
              onCancel: undefined,
              title: 'Library synced',
              severity: 'Complete',
              tint: 'success',
            }
          return { ...item, progress: item.progress + 1 }
        })
      )
    }, 1000)
    return () => clearInterval(timer)
  }, [anchored])
  const panel = (
    <NotificationCenter
      style={{ width: 344 }}
      items={items}
      onItemsChange={setItems}
    />
  )
  if (!anchored) return panel
  return (
    <>
      <Button
        onClick={() =>
          toast.add(
            retainToast(
              { id: 'import', title: 'Import finished', tint: 'success' },
              'Complete',
              entry =>
                setItems(old => [
                  entry,
                  ...old.filter(item => item.id !== entry.id),
                ])
            )
          )
        }
      >
        Import
      </Button>
      <Popover trigger={<Button>History</Button>}>{panel}</Popover>
      <ToastViewport />
    </>
  )
}
const story: Story = {
  id: 'notification-center',
  name: 'NotificationCenter',
  summary: 'Keep alerts and tasks available after a toast disappears.',
  Preview: () => (
    <ToastProvider>
      <History />
    </ToastProvider>
  ),
  examples: [
    {
      title: 'Cancel, retry and clear',
      Demo: () => (
        <ToastProvider>
          <History />
        </ToastProvider>
      ),
    },
    {
      title: 'Retain an import receipt when its toast closes',
      Demo: () => (
        <ToastProvider>
          <History anchored />
        </ToastProvider>
      ),
    },
    {
      title: 'Scrollable history',
      Demo: () => (
        <ToastProvider>
          <History long />
        </ToastProvider>
      ),
    },
  ],
}
export default story

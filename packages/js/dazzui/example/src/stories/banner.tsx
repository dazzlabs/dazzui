import { useState } from 'react'
import {
  CheckmarkCircle20Regular,
  CloudOff20Regular,
  Info20Regular,
  Warning20Regular,
} from '@fluentui/react-icons'
import { Banner, Button, Icon } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'

export const portable = false

function Sync() {
  const [synced, setSynced] = useState(false)
  return synced ? (
    <Banner tint="success" icon={<Icon icon={CheckmarkCircle20Regular} />}>
      All changes synced.
    </Banner>
  ) : (
    <Banner
      tint="danger"
      icon={<Icon icon={CloudOff20Regular} />}
      title="Sync failed"
      dismissible
      action={
        <Button
          size="small"
          variant="tinted"
          tint="danger"
          onClick={() => setSynced(true)}
        >
          Retry
        </Button>
      }
    >
      Your edits are saved on this device.
    </Banner>
  )
}

export default {
  id: 'banner',
  name: 'Banner',
  summary: 'A dismissible notice spanning the top of a panel.',
  Preview: Sync,
  examples: [
    {
      title: 'Neutral',
      Demo: () => <Banner>Viewing a read-only copy.</Banner>,
    },
    {
      title: 'Update available',
      Demo: () => (
        <Banner tint="primary" icon={<Icon icon={Info20Regular} />} dismissible>
          Restart to finish installing updates.
        </Banner>
      ),
    },
    {
      title: 'Success',
      Demo: () => (
        <Banner tint="success" icon={<Icon icon={CheckmarkCircle20Regular} />}>
          All changes synced.
        </Banner>
      ),
    },
    {
      title: 'Warning',
      Demo: () => (
        <Banner
          tint="warning"
          icon={<Icon icon={Warning20Regular} />}
          dismissible
        >
          Storage is almost full.
        </Banner>
      ),
    },
    { title: 'Retry or dismiss', Demo: Sync },
  ],
} satisfies Story

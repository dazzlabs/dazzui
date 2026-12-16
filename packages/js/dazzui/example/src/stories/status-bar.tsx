import { useState } from 'react'
import {
  StatusBar,
  StatusBarItem,
  StatusBarSection,
  StatusBarSeparator,
  WindowFooter,
  Menu,
  Tooltip,
} from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false

function DocumentStatus() {
  const [encoding, setEncoding] = useState('UTF-8')
  const [line, setLine] = useState(12)
  return (
    <WindowFooter>
      <StatusBar interactive aria-label="Editor status">
        <StatusBarSection>
          <StatusBarItem dot="success">Connected</StatusBarItem>
        </StatusBarSection>
        <StatusBarSection align="center">
          <StatusBarItem progress={65}>Indexing</StatusBarItem>
        </StatusBarSection>
        <StatusBarSection align="end">
          <Tooltip label="Go to first line">
            <StatusBarItem onClick={() => setLine(1)}>Ln {line}</StatusBarItem>
          </Tooltip>
          <StatusBarSeparator />
          <Menu
            side="top"
            trigger={<StatusBarItem interactive>{encoding}</StatusBarItem>}
            items={['UTF-8', 'UTF-16'].map(label => ({
              label,
              checked: label === encoding,
              onSelect: () => setEncoding(label),
            }))}
          />
        </StatusBarSection>
      </StatusBar>
    </WindowFooter>
  )
}

export default {
  id: 'status-bar',
  name: 'StatusBar',
  summary: 'Window status, progress and compact commands.',
  Preview: DocumentStatus,
  examples: [
    {
      title: 'Summary',
      Demo: () => (
        <StatusBar>
          <StatusBarSection>
            <StatusBarItem dot="success">Up to date</StatusBarItem>
          </StatusBarSection>
          <StatusBarSection align="end">
            <StatusBarItem>24 files</StatusBarItem>
          </StatusBarSection>
        </StatusBar>
      ),
    },
    { title: 'Editor footer', Demo: DocumentStatus },
    {
      title: 'Long messages',
      Demo: () => (
        <StatusBar>
          <StatusBarSection>
            <StatusBarItem dot="warning">
              Reconnecting to the workspace server
            </StatusBarItem>
          </StatusBarSection>
          <StatusBarSection align="end">
            <StatusBarItem>Offline</StatusBarItem>
          </StatusBarSection>
        </StatusBar>
      ),
    },
  ],
} satisfies Story

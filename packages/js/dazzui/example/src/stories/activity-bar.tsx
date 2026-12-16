import {
  ActivityBar,
  ActivityBarItem,
  Sidebar,
  SidebarProvider,
  SidebarHeader,
  SidebarMenuButton,
} from '@dazzlabs/dazzui'
import {
  Folder20Regular,
  Search20Regular,
  Mail20Regular,
  Settings20Regular,
} from '@fluentui/react-icons'
import { useState } from 'react'
import type { Story } from '../lib/story'
export const portable = false

function Rail({
  initial = 'Files',
  unread = 0,
  disabled = false,
  sidebar = false,
}) {
  const [view, setView] = useState(initial)
  return (
    <SidebarProvider style={{ height: 224, width: sidebar ? 260 : 48 }}>
      <ActivityBar
        value={view}
        onValueChange={setView}
        bottom={
          <ActivityBarItem
            value="Settings"
            label="Settings"
            icon={Settings20Regular}
          />
        }
      >
        <ActivityBarItem value="Files" label="Files" icon={Folder20Regular} />
        <ActivityBarItem
          value="Search"
          label="Search"
          icon={Search20Regular}
          disabled={disabled}
        />
        <ActivityBarItem
          value="Mail"
          label="Mail"
          icon={Mail20Regular}
          unread={unread}
        />
      </ActivityBar>
      {sidebar && (
        <Sidebar width={212} collapsible="none">
          <SidebarHeader>{view}</SidebarHeader>
          <SidebarMenuButton active>
            {view === 'Files'
              ? 'Workspace'
              : view === 'Search'
                ? 'Recent searches'
                : view === 'Mail'
                  ? 'Inbox'
                  : 'General'}
          </SidebarMenuButton>
        </Sidebar>
      )}
    </SidebarProvider>
  )
}
export default {
  id: 'activity-bar',
  name: 'ActivityBar',
  summary: 'Primary navigation along the edge of the window.',
  Preview: () => <Rail />,
  examples: [
    { title: 'Unread', Demo: () => <Rail initial="Mail" unread={3} /> },
    {
      title: 'Large count and disabled search',
      Demo: () => <Rail initial="Settings" unread={120} disabled />,
    },
    { title: 'With a sidebar', Demo: () => <Rail sidebar unread={3} /> },
  ],
} satisfies Story

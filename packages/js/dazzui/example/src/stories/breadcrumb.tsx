import { Folder20Regular } from '@fluentui/react-icons'
import { Breadcrumb, Icon } from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'

export const portable = false

function Path({ compact = false, custom = false }) {
  const [path, setPath] = useState('Projects/DazzUI/Sources/Views/Button.swift')
  const parts = path.split('/').filter(Boolean)
  return (
    <div style={{ width: compact ? 268 : 512, maxWidth: '100%' }}>
      <Breadcrumb
        path={path}
        items={parts.map((label, i) => ({
          id: parts.slice(0, i + 1).join('/'),
          label,
          icon: i === 0 ? <Icon icon={Folder20Regular} /> : undefined,
        }))}
        onNavigate={item => setPath(item.id)}
        separator={custom ? '/' : undefined}
        onPathSubmit={setPath}
      />
    </div>
  )
}
export default {
  id: 'breadcrumb',
  name: 'Breadcrumb',
  summary: 'Navigate a path, open hidden parents and edit the path with F2.',
  Preview: () => <Path />,
  examples: [
    { title: 'Collapsed parents', Demo: () => <Path compact /> },
    { title: 'Custom separator', Demo: () => <Path custom /> },
    { title: 'Click the empty space to edit', Demo: () => <Path /> },
  ],
} satisfies Story

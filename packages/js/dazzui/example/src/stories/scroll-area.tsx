import { ScrollArea, type ScrollAreaProps } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'

export const portable = false

const files = [
  'App.swift',
  'Assets.xcassets',
  'ContentView.swift',
  'Document.swift',
  'Editor.swift',
  'Navigator.swift',
  'Settings.swift',
  'Workspace.swift',
]

function Files({ axis = 'vertical', ...props }: ScrollAreaProps) {
  return (
    <ScrollArea
      axis={axis}
      aria-label="Project files"
      style={{ width: 240, height: axis === 'horizontal' ? 48 : 128 }}
      {...props}
    >
      <div
        style={{
          display: 'flex',
          flexDirection: axis === 'horizontal' ? 'row' : 'column',
          gap: 'var(--spacing-2)',
          padding: 'var(--spacing-3)',
          whiteSpace: 'nowrap',
        }}
      >
        {files.map(file => (
          <span key={file}>
            {axis === 'both' ? 'Workspace / Sources / Editor / ' : ''}
            {file}
          </span>
        ))}
      </div>
    </ScrollArea>
  )
}

export default {
  id: 'scroll-area',
  name: 'ScrollArea',
  summary: 'Native scrolling with overlay tracks and optional edge fades.',
  Preview: () => <Files alwaysShow />,
  examples: [
    { title: 'Automatic tracks', Demo: () => <Files /> },
    { title: 'Horizontal', Demo: () => <Files axis="horizontal" alwaysShow /> },
    {
      title: 'Both axes with fades',
      Demo: () => <Files axis="both" alwaysShow fadeEdges />,
    },
  ],
} satisfies Story

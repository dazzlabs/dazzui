import { useState } from 'react'
import {
  DockArea,
  dockPanel,
  restoreDock,
  type DockLayout,
} from '@dazzlabs/dazzui/dock'
import '@dazzlabs/dazzui/dock.css'
import type { Story } from '../lib/story'
export const portable = false
const panels = {
  index: { title: 'index.ts', content: 'export { App } from "./app"' },
  app: {
    title: 'app.ts',
    content: 'export function App() {\n  return "Hello"\n}',
  },
  readme: { title: 'README', content: 'Workspace\n\nRun pnpm dev to start.' },
}
const initial: DockLayout = {
  version: 1,
  root: { tabs: Object.keys(panels), active: 'app' },
  bottomOpen: false,
  bottomPercent: 30,
}
function Demo({ split = false, vertical = false, open = false } = {}) {
  const [layout, set] = useState<DockLayout>({
    ...initial,
    bottomOpen: open,
    root: split
      ? dockPanel(initial.root, 'app', 'index', vertical ? 'bottom' : 'right')
      : initial.root,
  })
  const [revision, reset] = useState(0)
  const [saved, save] = useState('')
  return (
    <div>
      <div style={{ width: 530, height: 320 }}>
        <DockArea
          key={revision}
          layout={layout}
          panels={panels}
          bottom={{ title: 'Terminal', content: '$ pnpm dev\nReady in 180 ms' }}
          onChange={set}
        />
      </div>
      <button onClick={() => save(JSON.stringify(layout))}>Save layout</button>
      <button
        disabled={!saved}
        onClick={() => {
          const restored = restoreDock(saved, Object.keys(panels))
          if (restored) {
            set(restored)
            reset(revision + 1)
          }
        }}
      >
        Restore layout
      </button>
    </div>
  )
}
export default {
  id: 'dock-area',
  name: 'DockArea',
  summary:
    'Drag the active tab to an edge to split, or to the center to merge.',
  Preview: () => <Demo />,
  examples: [
    { title: 'Side by side', Demo: () => <Demo split /> },
    { title: 'Stacked', Demo: () => <Demo split vertical /> },
    { title: 'Terminal', Demo: () => <Demo split open /> },
  ],
} satisfies Story

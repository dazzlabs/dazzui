import { Markdown, DiffViewer, Timeline, Stat } from '@dazzlabs/dazzui/extras'
import '@dazzlabs/dazzui/extras.css'
import type { Story } from '../lib/story'
export const portable = false
const rows = [
  { old: 'let config = {', new: 'let config = {' },
  { old: '  dark: false', new: '  dark: true' },
  { new: '  scale: 2' },
  { old: '}', new: '}' },
]
const items = [
  { time: '09:00', title: 'Build started' },
  { time: '09:12', title: 'Tests passed', tone: 'success' },
  { time: '09:14', title: 'Deployment failed', tone: 'danger' },
] as const
const metrics = [
  {
    label: 'Requests',
    value: '12,480',
    change: 18,
    samples: [3, 8, 5, 12, 10, 13, 19],
  },
  {
    label: 'Latency',
    value: '86 ms',
    change: -12,
    samples: [18, 17, 20, 12, 15, 11, 9],
  },
  { label: 'Workers', value: '16', change: 0, samples: [16, 16, 16, 16] },
]
export default {
  id: 'extras',
  name: 'Extras',
  summary: 'Documents, changes, activity and trends.',
  Preview: () => (
    <div style={{ width: 360 }}>
      <Markdown
        source={
          '# Release notes\nWorkspace 2.0\n> Ready for review\n```ts\nconst theme = "studio"\n```'
        }
      />
    </div>
  ),
  examples: [
    {
      title: 'Tables and tasks',
      Demo: () => (
        <div style={{ width: 360 }}>
          <Markdown
            source={
              '|Package|Status|\n|---|---|\n|React|Ready|\n|SwiftUI|Ready|\n\n- [x] Build\n- [ ] Publish'
            }
          />
        </div>
      ),
    },
    {
      title: 'Unified',
      Demo: () => (
        <div style={{ width: 460 }}>
          <DiffViewer rows={rows} />
        </div>
      ),
    },
    {
      title: 'Split',
      Demo: () => (
        <div style={{ width: 460 }}>
          <DiffViewer rows={rows} layout="split" />
        </div>
      ),
    },
    {
      title: 'Timeline',
      Demo: () => (
        <div style={{ width: 300 }}>
          <Timeline items={items} />
        </div>
      ),
    },
    ...metrics.map(metric => ({
      title: metric.label,
      Demo: () => (
        <div style={{ width: 220 }}>
          <Stat {...metric} />
        </div>
      ),
    })),
  ],
} satisfies Story

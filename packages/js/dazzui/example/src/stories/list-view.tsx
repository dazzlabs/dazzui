import { ListView, GridList } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const items = Array.from({ length: 10000 }, (_, i) => i)
const itemId = (i: number) => String(i)
const renderItem = (i: number) => 'Frame ' + (10001 + i)
const options = {
  items,
  itemId,
  renderItem,
  height: 162,
  'aria-label': 'Frames',
}
function Frames({
  grid = false,
  grouped = false,
  empty = false,
  loading = false,
  tail = false,
}: {
  grid?: boolean
  grouped?: boolean
  empty?: boolean
  loading?: boolean
  tail?: boolean
}) {
  const props = {
    ...options,
    items: empty ? [] : loading ? items.slice(0, 3) : items,
    empty: 'No frames',
    loading: loading ? 'Loading frames…' : undefined,
    followTail: tail,
    height: grouped ? 190 : 162,
    section: grouped
      ? (i: number) => 'Sequence ' + (1 + Math.floor(i / 100))
      : undefined,
  }
  return (
    <div style={{ width: grid ? 380 : 260, maxWidth: '100%' }}>
      {grid ? (
        <GridList {...props} columns={3} multiple />
      ) : (
        <ListView {...props} />
      )}
    </div>
  )
}
const story: Story = {
  id: 'list-view',
  name: 'ListView & GridList',
  summary: 'Browse and select from 10,000 frames in a list or grid.',
  Preview: Frames,
  examples: [
    { title: 'Single selection', Demo: Frames },
    {
      title: 'Multiple selection',
      note: 'Shift extends. Command or Control toggles.',
      Demo: () => <Frames grid />,
    },
    { title: 'Pinned section', Demo: () => <Frames grouped /> },
    { title: 'Grouped grid', Demo: () => <Frames grouped grid /> },
    { title: 'Empty', Demo: () => <Frames empty /> },
    { title: 'Loading more', Demo: () => <Frames loading /> },
    { title: 'Follow the tail', Demo: () => <Frames tail /> },
  ],
}
export default story

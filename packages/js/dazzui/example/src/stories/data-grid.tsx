import { DataGrid, type DataGridColumn } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false

const rows = Array.from({ length: 10000 }, (_, i) => ({
  job: 'Build ' + (10001 + i),
  region: ['Tokyo', 'London', 'Berlin', 'Oslo'][i % 4]!,
  seconds: (i * 17 + 8) % 101,
}))
type Run = (typeof rows)[number]
const rowId = (r: Run) => r.job
const columns: DataGridColumn<Run>[] = [
  {
    id: 'job',
    title: 'Job',
    width: 164,
    cell: r => r.job,
    compare: (a, b) => a.job.localeCompare(b.job),
  },
  {
    id: 'region',
    title: 'Region',
    width: 132,
    cell: r => r.region,
    compare: (a, b) => a.region.localeCompare(b.region),
  },
  {
    id: 'duration',
    title: 'Duration',
    width: 116,
    align: 'end',
    cell: r => r.seconds + ' s',
    compare: (a, b) => a.seconds - b.seconds,
  },
]
function Builds({
  sticky = true,
  empty = false,
}: {
  sticky?: boolean
  empty?: boolean
}) {
  return (
    <div style={{ width: 454, maxWidth: '100%' }}>
      <DataGrid
        aria-label="Build history"
        rows={empty ? [] : rows}
        columns={columns}
        rowId={rowId}
        height={194}
        stickyHeader={sticky}
      />
    </div>
  )
}
const story: Story = {
  id: 'data-grid',
  name: 'DataGrid',
  summary: 'Sort, compare and select rows in a large dataset.',
  Preview: Builds,
  examples: [
    {
      title: '10,000 builds',
      note: 'Click a heading to sort. Drag a divider to resize. Shift selects a range and Command or Control toggles a row.',
      Demo: Builds,
    },
    { title: 'Scrolling header', Demo: () => <Builds sticky={false} /> },
    { title: 'Empty', Demo: () => <Builds empty /> },
  ],
}
export default story

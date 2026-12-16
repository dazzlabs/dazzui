import { useState } from 'react'
import { FilterBar, type FilterCondition } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const fields = [
  { name: 'Status', values: ['Open', 'Closed', 'In review'] },
  { name: 'Priority', values: ['High', 'Medium', 'Low'] },
  { name: 'Owner', values: ['Me', 'Team', 'Unassigned'] },
]
const initial: FilterCondition[] = [
  { id: '1', field: 'Status', operation: 'is', value: 'Open' },
  { id: '2', field: 'Priority', operation: 'is not', value: 'Low' },
]
function Tasks({
  count = 1,
  disabled = false,
}: {
  count?: number
  disabled?: boolean
}) {
  const [filters, setFilters] = useState(initial.slice(0, count))
  return (
    <FilterBar
      fields={disabled ? [] : fields}
      filters={filters}
      onFiltersChange={setFilters}
    />
  )
}
const story: Story = {
  id: 'filter-bar',
  name: 'FilterBar',
  summary: 'Add, edit and remove conditions inline.',
  Preview: Tasks,
  examples: [
    { title: 'Start with a field', Demo: () => <Tasks count={0} /> },
    { title: 'Multiple conditions', Demo: () => <Tasks count={2} /> },
    { title: 'No fields available', Demo: () => <Tasks count={0} disabled /> },
  ],
}
export default story

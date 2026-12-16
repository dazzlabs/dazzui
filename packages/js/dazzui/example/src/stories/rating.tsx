import { useState } from 'react'
import { Rating } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
function Score({
  initial = 3.5,
  half = true,
  disabled = false,
  readOnly = false,
  maximum = 5,
}: {
  initial?: number
  half?: boolean
  disabled?: boolean
  readOnly?: boolean
  maximum?: number
}) {
  const [value, set] = useState(initial)
  return (
    <Rating
      value={value}
      onValueChange={set}
      half={half}
      disabled={disabled}
      readOnly={readOnly}
      aria-label="Score"
      maximum={maximum}
    />
  )
}
const story: Story = {
  id: 'rating',
  name: 'Rating',
  summary: 'Choose a score in whole or half stars.',
  Preview: Score,
  examples: [
    { title: 'Empty', Demo: () => <Score initial={0} /> },
    { title: 'Whole stars', Demo: () => <Score initial={3} half={false} /> },
    { title: 'Half stars', Demo: Score },
    { title: 'Read only', Demo: () => <Score initial={4.5} readOnly /> },
    { title: 'Disabled', Demo: () => <Score disabled /> },
    {
      title: 'Three levels',
      Demo: () => <Score maximum={3} initial={2} half={false} />,
    },
  ],
}
export default story

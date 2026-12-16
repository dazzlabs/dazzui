import { useState } from 'react'
import { Calendar, DatePicker, TimePicker } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const start = new Date(2028, 1, 29, 15, 30, 15)
const hasEvent = (date: Date) => [6, 13, 20].includes(date.getDate())
function Day({ disabled = false }: { disabled?: boolean }) {
  const [value, setValue] = useState(start)
  return (
    <DatePicker
      value={value}
      onValueChange={setValue}
      hasEvent={hasEvent}
      disabled={disabled}
      locale="en-US"
    />
  )
}
function Time({ detailed = false }: { detailed?: boolean }) {
  const [value, setValue] = useState(start)
  return (
    <TimePicker
      value={value}
      onValueChange={setValue}
      seconds={detailed}
      hour12={detailed}
      choices={[540, 720, 930, 1080]}
    />
  )
}
export default {
  id: 'date-picker',
  name: 'DatePicker',
  summary: 'Edit a date or time by segment, or choose a value from a panel.',
  Preview: Day,
  examples: [
    {
      title: 'Calendar events and quick navigation',
      Demo: () => (
        <Calendar defaultValue={start} locale="en-US" hasEvent={hasEvent} />
      ),
    },
    { title: '24 hour time', Demo: Time },
    { title: '12 hour time with seconds', Demo: () => <Time detailed /> },
    { title: 'Disabled', Demo: () => <Day disabled /> },
  ],
} satisfies Story

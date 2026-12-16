import { useState } from 'react'
import { FontPicker, type FontChoice } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
function Typography({
  bold = false,
  disabled = false,
}: {
  bold?: boolean
  disabled?: boolean
}) {
  const [value, set] = useState<FontChoice>(
    bold
      ? { family: 'Georgia', weight: 'bold', size: 18 }
      : { family: 'Arial', weight: 'regular', size: 14 }
  )
  return (
    <FontPicker
      value={value}
      onValueChange={set}
      families={disabled ? [] : ['Arial', 'Georgia', 'Menlo']}
    />
  )
}
const story: Story = {
  id: 'font-picker',
  name: 'FontPicker',
  summary: 'Preview a typeface, weight and size.',
  Preview: Typography,
  examples: [
    { title: 'Regular', Demo: Typography },
    { title: 'Bold serif', Demo: () => <Typography bold /> },
    { title: 'No families available', Demo: () => <Typography disabled /> },
  ],
}
export default story

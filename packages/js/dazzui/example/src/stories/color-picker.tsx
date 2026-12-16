import { useState } from 'react'
import { ColorWell, ColorPicker } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const swatches = [355, 25, 48, 158, 202, 250, 280, 325].map(h => ({
  h,
  s: 0.75,
  v: 0.9,
  a: 1,
}))
function Sample({
  well = false,
  alpha = true,
  mode = 'Hex',
  disabled = false,
}: {
  well?: boolean
  alpha?: boolean
  mode?: 'Hex' | 'RGB' | 'HSL'
  disabled?: boolean
}) {
  const [color, setColor] = useState({
    h: 250,
    s: 0.7,
    v: 0.95,
    a: alpha ? 0.75 : 1,
  })
  const props = {
    value: color,
    onValueChange: setColor,
    swatches,
    alpha,
    defaultMode: mode,
  }
  return well ? (
    <ColorWell {...props} disabled={disabled} />
  ) : (
    <ColorPicker {...props} />
  )
}
export default {
  id: 'color-picker',
  name: 'ColorPicker',
  summary: 'Edit the spectrum inline or open a picker from a ColorWell.',
  Preview: () => <Sample well />,
  examples: [
    { title: 'Hex and opacity', Demo: Sample },
    { title: 'RGB', Demo: () => <Sample mode="RGB" /> },
    { title: 'HSL', Demo: () => <Sample mode="HSL" /> },
    { title: 'Opaque', Demo: () => <Sample alpha={false} /> },
    { title: 'Disabled', Demo: () => <Sample well disabled /> },
  ],
} satisfies Story

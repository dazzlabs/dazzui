import { useState } from 'react'
import type { SystemIconName } from '../components/icon'

/** Keep the toggle's accessible action and its glyph in sync with the input. */
export function usePasswordVisibility(
  visible: boolean | undefined,
  defaultVisible: boolean,
  onChange?: (next: boolean) => void
) {
  const [local, setLocal] = useState(defaultVisible)
  const shown = visible ?? local
  const iconName: SystemIconName = shown ? 'eyeOff' : 'eye'
  return {
    shown,
    iconName,
    toggle() {
      if (visible === undefined) setLocal(!shown)
      onChange?.(!shown)
    },
  }
}

import { Eye20Regular, EyeOff20Regular } from '@fluentui/react-icons'
import { useState } from 'react'

/** Keep the toggle's accessible action and its glyph in sync with the input. */
export function usePasswordVisibility(
  visible: boolean | undefined,
  defaultVisible: boolean,
  onChange?: (next: boolean) => void
) {
  const [local, setLocal] = useState(defaultVisible)
  const shown = visible ?? local
  return {
    shown,
    glyph: shown ? EyeOff20Regular : Eye20Regular,
    toggle() {
      if (visible === undefined) setLocal(!shown)
      onChange?.(!shown)
    },
  }
}

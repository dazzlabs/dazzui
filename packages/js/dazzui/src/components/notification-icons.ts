import {
  ArrowSync16Regular,
  Broom16Regular,
  Checkmark16Regular,
  CheckmarkCircle16Filled,
  Dismiss12Regular,
  ErrorCircle16Filled,
  Info16Filled,
  Warning16Filled,
  SubtractCircle16Regular,
} from '@fluentui/react-icons'
import type { Tint } from '../lib/tint'
import type { IconGlyph } from './icon'

export const notificationIcons = {
  task: ArrowSync16Regular,
  read: Checkmark16Regular,
  clear: Broom16Regular,
  dismiss: Dismiss12Regular,
  history: {
    primary: Info16Filled,
    info: Info16Filled,
    neutral: SubtractCircle16Regular,
    success: CheckmarkCircle16Filled,
    warning: Warning16Filled,
    danger: ErrorCircle16Filled,
  } satisfies Record<Tint, IconGlyph>,
}

import type { Tint } from '../lib/tint'
import type { SystemIconName } from './icon'

export const notificationIconNames = {
  task: 'sync' as SystemIconName,
  read: 'check' as SystemIconName,
  clear: 'clearAll' as SystemIconName,
  dismiss: 'close' as SystemIconName,
  history: {
    primary: 'info',
    info: 'info',
    neutral: 'neutral',
    success: 'success',
    warning: 'warning',
    danger: 'danger',
  } satisfies Record<Tint, SystemIconName>,
}

import { Dismiss12Regular } from '@fluentui/react-icons'
import { useState } from 'react'
import { cx } from '../lib/cx'
import { Callout, type CalloutProps } from './callout'
import { IconButton } from './icon-button'

export interface BannerProps extends Omit<CalloutProps, 'size'> {
  dismissible?: boolean
  dismissLabel?: string
  /** When provided, the host owns visibility. */
  open?: boolean
  onDismiss?: () => void
}

/** A full-width notice at the edge of a panel or window. */
export function Banner({
  dismissible = false,
  dismissLabel = 'Dismiss',
  open,
  onDismiss,
  tint = 'neutral',
  action,
  className,
  ...props
}: BannerProps) {
  const [dismissed, setDismissed] = useState(false)
  if (!(open ?? !dismissed)) return null
  return (
    <Callout
      role={tint === 'danger' ? 'alert' : 'status'}
      {...props}
      className={cx('dz-banner', className)}
      tint={tint}
      size="small"
      action={
        action || dismissible ? (
          <>
            {action}
            {dismissible && (
              <IconButton
                label={dismissLabel}
                tint={tint}
                size="small"
                onClick={() => {
                  if (open === undefined) setDismissed(true)
                  onDismiss?.()
                }}
              >
                <Dismiss12Regular />
              </IconButton>
            )}
          </>
        ) : undefined
      }
    />
  )
}

import { Dismiss12Regular } from '@fluentui/react-icons'
import type { ComponentPropsWithoutRef, ReactNode } from 'react'
import { cx } from '../lib/cx'
import type { Tint } from '../lib/tint'
import { Badge } from './badge'
import { Button } from './button'
import { IconButton } from './icon-button'
import { Progress } from './progress'
import type { ToastAction, ToastOptions } from './toast'

export interface NotificationItem {
  id: string
  title: ReactNode
  timestamp: string
  severity: string
  tint?: Tint
  unread?: boolean
  progress?: number
  onCancel?: () => void
  action?: ToastAction
}
export interface NotificationCenterProps extends ComponentPropsWithoutRef<'section'> {
  items: readonly NotificationItem[]
  onItemsChange: (items: NotificationItem[]) => void
}

/** Opt one toast into the caller's history, preserving its original close callback. */
export function retainToast(
  options: ToastOptions & { id: string },
  severity: string,
  retain: (item: NotificationItem) => void
): ToastOptions {
  return {
    ...options,
    onClose() {
      options.onClose?.()
      retain({
        id: options.id,
        title: options.title,
        severity,
        tint: options.tint,
        action: options.action,
        unread: true,
        timestamp: new Date().toLocaleTimeString(),
      })
    },
  }
}

export function NotificationCenter({
  items,
  onItemsChange,
  className,
  ...props
}: NotificationCenterProps) {
  const count = items.filter(item => item.unread !== false).length
  return (
    <section
      aria-label="Notifications"
      {...props}
      className={cx('dz-notifications', className)}
    >
      <header>
        <strong>Notifications</strong>
        {count > 0 && (
          <Badge size="small" aria-live="polite" aria-label={count + ' unread'}>
            {count}
          </Badge>
        )}
        <span className="dz-notifications__space" />
        {count > 0 && (
          <Button
            size="small"
            variant="plain"
            tint="neutral"
            onClick={() =>
              onItemsChange(items.map(item => ({ ...item, unread: false })))
            }
          >
            Read all
          </Button>
        )}
        <Button
          size="small"
          variant="plain"
          tint="neutral"
          disabled={!items.length}
          onClick={() => onItemsChange([])}
        >
          Clear all
        </Button>
      </header>
      {!items.length ? (
        <p>No notifications</p>
      ) : (
        <ul>
          {items.map(item => (
            <li key={item.id}>
              <div>
                <Badge size="small" tint={item.tint ?? 'info'}>
                  {item.severity}
                </Badge>
                <span>{item.timestamp}</span>
                <span className="dz-notifications__space" />
                {item.unread !== false && (
                  <span
                    role="img"
                    aria-label="Unread"
                    className="dz-notifications__dot"
                  />
                )}
                <IconButton
                  size="small"
                  label={
                    'Clear ' +
                    (typeof item.title === 'string' ? item.title : item.id)
                  }
                  onClick={() =>
                    onItemsChange(items.filter(x => x.id !== item.id))
                  }
                >
                  <Dismiss12Regular />
                </IconButton>
              </div>
              <span>{item.title}</span>
              {item.progress !== undefined && (
                <Progress
                  size="small"
                  tint={item.tint ?? 'info'}
                  value={item.progress}
                  aria-label={
                    typeof item.title === 'string' ? item.title : item.id
                  }
                />
              )}
              {(item.action || item.onCancel) && (
                <footer>
                  {item.action && (
                    <Button
                      variant="tinted"
                      size="small"
                      onClick={item.action.onClick}
                    >
                      {item.action.label}
                    </Button>
                  )}
                  {item.onCancel && (
                    <Button
                      variant="plain"
                      tint="neutral"
                      size="small"
                      onClick={item.onCancel}
                    >
                      Cancel
                    </Button>
                  )}
                </footer>
              )}
            </li>
          ))}
        </ul>
      )}
    </section>
  )
}

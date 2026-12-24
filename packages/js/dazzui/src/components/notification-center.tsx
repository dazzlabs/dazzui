import type { ComponentPropsWithoutRef, ReactNode } from 'react'
import { cx } from '../lib/cx'
import type { Tint } from '../lib/tint'
import { Badge } from './badge'
import { Button } from './button'
import { Icon, SystemIcon, useIcon } from './icon'
import { IconButton } from './icon-button'
import { notificationIconNames as iconNames } from './notification-icons'
import { Progress } from './progress'
import { ScrollArea } from './scroll-area'
import type { ToastAction, ToastOptions } from './toast'

export interface NotificationItem {
  id: string
  title: ReactNode
  detail?: ReactNode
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

/** The host removes progress when a task becomes a history entry. */
function isTask(item: NotificationItem) {
  return item.progress !== undefined
}

function Row({ item, clear }: { item: NotificationItem; clear?: () => void }) {
  const { title, action, detail, progress, onCancel } = item
  const active = isTask(item)
  const tint = active ? 'primary' : (item.tint ?? 'info')
  const unread = !active && item.unread !== false
  const label = typeof title === 'string' ? title : item.id
  const RowGlyph = useIcon(active ? iconNames.task : iconNames.history[tint])
  return (
    <li className="dz-notifications__row" data-tint={tint}>
      <span role="img" aria-label={item.severity} title={item.severity}>
        <Icon icon={RowGlyph} />
      </span>
      <div>
        <div className="dz-notifications__line">
          <span
            className="dz-notifications__title"
            data-unread={unread || undefined}
          >
            {title}
          </span>
          {unread && (
            <span
              role="img"
              aria-label="Unread"
              className="dz-notifications__dot"
            />
          )}
          {active && onCancel && (
            <Button
              size="small"
              variant="plain"
              tint="neutral"
              onClick={onCancel}
            >
              Cancel
            </Button>
          )}
          {clear && (
            <span className="dz-notifications__end">
              <span>{item.timestamp}</span>
              <IconButton size="small" label={'Clear ' + label} onClick={clear}>
                <SystemIcon name={iconNames.dismiss} />
              </IconButton>
            </span>
          )}
        </div>
        {detail && <div className="dz-notifications__detail">{detail}</div>}
        {progress !== undefined && (
          <div className="dz-notifications__meter">
            <Progress size="small" value={progress} aria-label={label} />
            <span aria-hidden>
              {Math.round(Math.max(0, Math.min(progress, 100)))}%
            </span>
          </div>
        )}
        {action && (
          <Button
            size="small"
            variant="recessed"
            tint="neutral"
            onClick={action.onClick}
          >
            {action.label}
          </Button>
        )}
      </div>
    </li>
  )
}

export function NotificationCenter({
  items,
  onItemsChange,
  className,
  ...props
}: NotificationCenterProps) {
  const tasks = items.filter(isTask)
  const history = items.filter(item => !isTask(item))
  const count = history.filter(item => item.unread !== false).length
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
        <IconButton
          label="Read all"
          size="small"
          disabled={!count}
          onClick={() =>
            onItemsChange(
              items.map(item =>
                isTask(item) ? item : { ...item, unread: false }
              )
            )
          }
        >
          <SystemIcon name={iconNames.read} />
        </IconButton>
        <IconButton
          label="Clear history"
          size="small"
          disabled={!history.length}
          onClick={() => onItemsChange(tasks)}
        >
          <SystemIcon name={iconNames.clear} />
        </IconButton>
      </header>
      {tasks.length > 0 && (
        <ScrollArea className="dz-notifications__tasks">
          <ul aria-label="Running tasks">
            {tasks.map(item => (
              <Row key={item.id} item={item} />
            ))}
          </ul>
        </ScrollArea>
      )}
      {history.length > 0 && (
        <>
          {tasks.length > 0 && (
            <div className="dz-notifications__earlier">Earlier</div>
          )}
          <ScrollArea className="dz-notifications__history">
            <ul aria-label="Notification history">
              {history.map(item => (
                <Row
                  key={item.id}
                  item={item}
                  clear={() =>
                    onItemsChange(items.filter(entry => entry.id !== item.id))
                  }
                />
              ))}
            </ul>
          </ScrollArea>
        </>
      )}
      {!items.length && <p>No notifications</p>}
    </section>
  )
}

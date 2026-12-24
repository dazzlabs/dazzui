import { Toolbar } from '@base-ui/react/toolbar'
import {
  createContext,
  useContext,
  useMemo,
  useRef,
  type ReactNode,
} from 'react'
import { Badge } from './badge'
import { Icon, type IconGlyph } from './icon'
import { IconButton } from './icon-button'
import { TooltipProvider } from './tooltip'

export interface ActivityBarProps {
  value: string
  onValueChange: (value: string) => void
  label?: string
  children: ReactNode
  bottom?: ReactNode
}
const ActivityContext = createContext<Pick<
  ActivityBarProps,
  'value' | 'onValueChange'
> | null>(null)

export function ActivityBar({
  value,
  onValueChange,
  label = 'Views',
  children,
  bottom,
}: ActivityBarProps) {
  const moving = useRef(false)
  const context = useMemo(
    () => ({ value, onValueChange }),
    [value, onValueChange]
  )
  return (
    <ActivityContext.Provider value={context}>
      <TooltipProvider>
        <Toolbar.Root
          aria-label={label}
          orientation="vertical"
          className="dz-activity-bar"
          onKeyDownCapture={e => {
            moving.current = ['ArrowUp', 'ArrowDown', 'Home', 'End'].includes(
              e.key
            )
          }}
          onKeyUpCapture={() => {
            moving.current = false
          }}
          onPointerDownCapture={() => {
            moving.current = false
          }}
          onFocus={e => {
            if (moving.current) {
              const id = e.target.dataset.view
              if (id !== undefined && id !== value) onValueChange(id)
            }
          }}
        >
          <div className="dz-activity-bar__main">{children}</div>
          {bottom}
        </Toolbar.Root>
      </TooltipProvider>
    </ActivityContext.Provider>
  )
}

export interface ActivityBarItemProps {
  value: string
  label: string
  icon: IconGlyph
  unread?: number
  disabled?: boolean
}

export function ActivityBarItem({
  value,
  label,
  icon,
  unread = 0,
  disabled = false,
}: ActivityBarItemProps) {
  const bar = useContext(ActivityContext)
  if (!bar) throw new Error('ActivityBarItem requires an ActivityBar')
  const active = value === bar.value
  return (
    <div
      className="dz-activity-bar__item"
      data-tint="primary"
      data-active={active || undefined}
    >
      <Toolbar.Button
        data-view={value}
        disabled={disabled}
        focusableWhenDisabled={false}
        aria-pressed={active}
        aria-description={unread > 0 ? unread + ' unread' : undefined}
        onClick={() => {
          if (!active) bar.onValueChange(value)
        }}
        render={
          <IconButton
            label={label}
            size="large"
            tint={active ? 'primary' : 'neutral'}
          >
            <Icon icon={icon} />
          </IconButton>
        }
      />
      {unread > 0 && (
        <Badge aria-hidden size="small" variant="filled">
          {unread > 99 ? '99+' : unread}
        </Badge>
      )}
    </div>
  )
}

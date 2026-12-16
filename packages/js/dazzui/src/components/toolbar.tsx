import { Toolbar as Base } from '@base-ui/react/toolbar'
import { MoreHorizontalRegular } from '@fluentui/react-icons'
import { useLayoutEffect, useRef, useState } from 'react'
import { cx } from '../lib/cx'
import { Button } from './button'
import { Icon } from './icon'
import { IconButton } from './icon-button'
import { Menu, type MenuAction } from './menu'
import { TextField } from './text-field'

export interface ToolbarAction extends Pick<
  MenuAction,
  'label' | 'disabled' | 'onSelect'
> {
  id?: string
}

export interface ToolbarProps extends Omit<
  Base.Root.Props,
  'className' | 'render'
> {
  className?: string
  /** Low-priority commands travel together into the trailing menu. */
  secondary?: readonly ToolbarAction[]
  overflowLabel?: string
}

export function Toolbar({
  orientation = 'horizontal',
  secondary = [],
  overflowLabel = 'More actions',
  children,
  className,
  ...props
}: ToolbarProps) {
  const root = useRef<HTMLDivElement>(null)
  const primary = useRef<HTMLDivElement>(null)
  const ruler = useRef<HTMLDivElement>(null)
  const tail = useRef<HTMLDivElement>(null)
  const restoreFocus = useRef(false)
  const [compact, setCompact] = useState(false)
  const vertical = orientation === 'vertical'
  const hasActions = secondary.length > 0

  useLayoutEffect(() => {
    const bar = root.current,
      head = primary.current,
      measure = ruler.current
    if (!hasActions || !bar || !head || !measure) return
    const extent = (node: HTMLElement) =>
      node.getBoundingClientRect()[vertical ? 'height' : 'width']
    const update = () => {
      const style = getComputedStyle(bar)
      const gap = parseFloat(vertical ? style.rowGap : style.columnGap)
      const next = extent(head) + gap + extent(measure) > extent(bar)
      if (next !== compact) {
        restoreFocus.current = !!tail.current?.contains(document.activeElement)
        setCompact(next)
      }
    }
    const observer = new ResizeObserver(update)
    for (const node of [bar, head, measure]) observer.observe(node)
    update()
    return () => observer.disconnect()
  }, [vertical, hasActions, compact])

  useLayoutEffect(() => {
    // Base UI assigns composite indices in a layout effect. Focusing
    // before that pass records index -1 and loses the only tab stop.
    if (restoreFocus.current) {
      const target = tail.current?.querySelector('button')
      queueMicrotask(() => target?.focus())
    }
    restoreFocus.current = false
  }, [compact])

  return (
    <Base.Root
      {...props}
      ref={root}
      orientation={orientation}
      className={cx('dz-toolbar', className)}
    >
      <div ref={primary} className="dz-toolbar__run">
        {children}
      </div>
      {hasActions && (
        <>
          <div className="dz-toolbar__run" ref={tail}>
            {compact ? (
              <Menu
                items={[...secondary]}
                side={vertical ? 'right' : 'bottom'}
                trigger={
                  <Base.Button
                    render={
                      <IconButton label={overflowLabel}>
                        <Icon icon={MoreHorizontalRegular} />
                      </IconButton>
                    }
                  />
                }
              />
            ) : (
              secondary.map(item => (
                <Base.Button
                  key={item.id ?? item.label}
                  disabled={item.disabled}
                  onClick={item.onSelect}
                  render={<Button variant="plain" tint="neutral" />}
                >
                  {item.label}
                </Base.Button>
              ))
            )}
          </div>
          {/* Outside the tab order and the composite registry. Measure the same
          labels even when only the menu is on screen. */}
          <div
            className="dz-toolbar__run dz-toolbar__ruler"
            ref={ruler}
            aria-hidden
          >
            {secondary.map(item => (
              <Button
                key={item.id ?? item.label}
                variant="plain"
                tint="neutral"
                tabIndex={-1}
              >
                {item.label}
              </Button>
            ))}
          </div>
        </>
      )}
    </Base.Root>
  )
}

export const ToolbarButton = Base.Button
export function ToolbarGroup(props: Omit<Base.Group.Props, 'className'>) {
  return <Base.Group {...props} className="dz-toolbar__group" />
}
export function ToolbarSeparator() {
  return <Base.Separator className="dz-toolbar__separator" />
}
export function ToolbarInput(props: Omit<Base.Input.Props, 'render'>) {
  return <Base.Input {...props} render={<TextField fullWidth={false} />} />
}

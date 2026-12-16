import {
  ChevronRight12Regular,
  MoreHorizontalRegular,
} from '@fluentui/react-icons'
import {
  Fragment,
  type ReactNode,
  useLayoutEffect,
  useRef,
  useState,
} from 'react'
import { cx } from '../lib/cx'
import { Button } from './button'
import { Icon } from './icon'
import { IconButton } from './icon-button'
import { Menu } from './menu'
import { TextField } from './text-field'

export interface BreadcrumbItem {
  id: string
  label: string
  icon?: ReactNode
}

export interface BreadcrumbProps {
  items: readonly BreadcrumbItem[]
  onNavigate: (item: BreadcrumbItem) => void
  separator?: ReactNode
  /** A canonical path when display labels are not path segments. */
  path?: string
  /** Supplying this enables editing via the empty space or F2. */
  onPathSubmit?: (path: string) => void
  label?: string
  overflowLabel?: string
  editLabel?: string
  className?: string
}

export function Breadcrumb({
  items,
  onNavigate,
  separator,
  path,
  onPathSubmit,
  label = 'Breadcrumb',
  overflowLabel = 'Parent folders',
  editLabel = 'Edit path',
  className,
}: BreadcrumbProps) {
  const root = useRef<HTMLElement>(null)
  const ruler = useRef<HTMLDivElement>(null)
  const [compact, setCompact] = useState(false)
  const [draft, setDraft] = useState<string | null>(null)
  const editing = draft !== null
  const current = items.at(-1)

  useLayoutEffect(() => {
    const bar = root.current,
      measure = ruler.current
    if (!bar || !measure) return
    const fit = () =>
      setCompact(measure.getBoundingClientRect().width > bar.clientWidth)
    const observer = new ResizeObserver(fit)
    observer.observe(bar)
    observer.observe(measure)
    fit()
    return () => observer.disconnect()
  }, [])

  function edit() {
    if (onPathSubmit) setDraft(path ?? items.map(item => item.label).join('/'))
  }
  function finish(submit: boolean) {
    setDraft(null)
    if (submit && draft?.trim()) onPathSubmit?.(draft)
    root.current?.focus()
  }

  const divider = (
    <span className="dz-breadcrumb__separator" aria-hidden>
      {separator ?? <ChevronRight12Regular />}
    </span>
  )
  function segment(item: BreadcrumbItem, measure = false) {
    return (
      <Button
        variant="plain"
        tint="neutral"
        size="small"
        aria-current={item === current ? 'page' : undefined}
        tabIndex={measure ? -1 : undefined}
        onClick={measure ? undefined : () => onNavigate(item)}
      >
        {item.icon}
        <span className="dz-breadcrumb__label">{item.label}</span>
      </Button>
    )
  }
  function full(measure = false) {
    return items.map((item, index) => (
      <Fragment key={item.id}>
        {index > 0 && divider}
        {segment(item, measure)}
      </Fragment>
    ))
  }
  return (
    <nav
      aria-label={label}
      className={cx('dz-breadcrumb', className)}
      ref={root}
      tabIndex={-1}
      onKeyDown={event => {
        if (!editing && event.key === 'F2' && onPathSubmit) {
          event.preventDefault()
          edit()
        }
      }}
    >
      <div className="dz-breadcrumb__ruler" ref={ruler} aria-hidden>
        {full(true)}
      </div>
      {draft !== null ? (
        <TextField
          size="small"
          aria-label={editLabel}
          autoFocus
          value={draft}
          onChange={e => setDraft(e.currentTarget.value)}
          onBlur={() => setDraft(null)}
          onFocus={e => e.currentTarget.select()}
          onKeyDown={e => {
            if (
              e.nativeEvent.isComposing ||
              (e.key !== 'Enter' && e.key !== 'Escape')
            )
              return
            e.preventDefault()
            e.stopPropagation()
            finish(e.key === 'Enter')
          }}
        />
      ) : (
        <>
          {compact && items.length > 2 && current ? (
            <>
              {segment(items[0]!)}
              {divider}
              <Menu
                align="start"
                trigger={
                  <IconButton size="small" label={overflowLabel}>
                    <Icon icon={MoreHorizontalRegular} />
                  </IconButton>
                }
                items={items
                  .slice(1, -1)
                  .map(item => ({
                    label: item.label,
                    icon: item.icon,
                    onSelect: () => onNavigate(item),
                  }))}
              />
              {divider}
              {segment(current)}
            </>
          ) : (
            full()
          )}
          {onPathSubmit && (
            <button
              type="button"
              aria-label={editLabel}
              className="dz-breadcrumb__edit"
              onClick={edit}
            />
          )}
        </>
      )}
    </nav>
  )
}

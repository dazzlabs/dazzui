import {
  useId,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from 'react'
import type { Tint } from '../lib/tint'

export interface ListViewProps<T> {
  items: readonly T[]
  itemId: (item: T) => string
  renderItem: (item: T) => ReactNode
  /** Consecutive items with the same section share a sticky heading. */
  section?: (item: T) => string
  height: number
  itemHeight?: number
  multiple?: boolean
  selected?: readonly string[]
  onSelectedChange?: (selected: string[]) => void
  empty?: ReactNode
  loading?: ReactNode
  followTail?: boolean
  tint?: Tint
  'aria-label': string
}
export interface GridListProps<T> extends ListViewProps<T> {
  columns: number
}
export function ListView<T>(props: ListViewProps<T>) {
  return <GridList {...props} columns={1} />
}

// Base UI has no sectioned virtual listbox. One focus target survives
// recycling and addresses options by their absolute positions.
export function GridList<T>({
  items,
  itemId,
  renderItem,
  section,
  height,
  itemHeight = 32,
  multiple = false,
  selected,
  onSelectedChange,
  columns,
  empty,
  loading,
  followTail = false,
  tint = 'primary',
  'aria-label': label,
}: GridListProps<T>) {
  const ref = useRef<HTMLDivElement>(null)
  const prefix = useId()
  const [offset, scroll] = useState(0)
  const [focus, setFocus] = useState<string>()
  const [own, setOwn] = useState<string[]>([])
  const selection = useMemo(() => new Set(selected ?? own), [selected, own])
  const anchor = useRef<string | undefined>(undefined)
  const count = Math.max(1, Math.floor(columns))
  const step = Math.max(1, itemHeight)
  const header = section ? 28 : 0
  const layout = useMemo(() => {
    const groups: {
      title?: string
      start: number
      end: number
      top: number
      height: number
    }[] = []
    const ids = items.map(itemId)
    let total = 0
    for (let start = 0; start < items.length; ) {
      const title = section?.(items[start]!)
      let end = start + 1
      while (end < items.length && section?.(items[end]!) === title) end++
      const height = header + Math.ceil((end - start) / count) * step
      groups.push({ title, start, end, top: total, height })
      total += height
      start = end
    }
    return { groups, total, ids }
  }, [items, itemId, section, count, step, header])
  const { groups, total, ids } = layout
  const current = useMemo(
    () => Math.max(0, ids.indexOf(focus ?? ids[0] ?? '')),
    [ids, focus]
  )
  useEffect(() => {
    if (followTail && ref.current)
      ref.current.scrollTop = ref.current.scrollHeight
  }, [followTail, items.length, total, loading])
  function choose(i: number, range: boolean, toggle: boolean) {
    const id = ids[i]!
    const from =
      anchor.current === undefined ? current : ids.indexOf(anchor.current)
    const next = multiple && toggle ? new Set(selection) : new Set<string>()
    if (multiple && range && from >= 0) {
      anchor.current = ids[from]
      for (const item of ids.slice(Math.min(from, i), Math.max(from, i) + 1))
        next.add(item)
    } else {
      anchor.current = id
      if (next.has(id)) next.delete(id)
      else next.add(id)
    }
    const value = [...next]
    if (selected === undefined) setOwn(value)
    onSelectedChange?.(value)
    setFocus(id)
  }
  // A short last row must not let vertical navigation drift into the
  // wrong column in the next section.
  function adjacent(delta: number) {
    const index = groups.findIndex(g => g.end > current)
    const group = groups[index]!
    const column = (current - group.start) % count
    if (current + delta < group.start) {
      const prev = groups[index - 1]
      if (!prev) return current
      return Math.min(
        prev.end - 1,
        prev.start +
          Math.floor((prev.end - prev.start - 1) / count) * count +
          column
      )
    }
    if (current + delta >= group.end) {
      if (current - column + delta < group.end) return group.end - 1
      const next = groups[index + 1]
      return next ? Math.min(next.start + column, next.end - 1) : current
    }
    return current + delta
  }
  const visible = groups
    .filter(
      g => g.top + g.height > offset - step && g.top < offset + height + step
    )
    .map(g => {
      const skip = Math.max(0, Math.floor((offset - g.top - header) / step) - 1)
      const start = g.start + skip * count
      const end = Math.min(
        g.end,
        start + (Math.ceil(height / step) + 3) * count
      )
      return { g, start, end, skip }
    })
  return (
    <div
      className="dz-list-view"
      role="listbox"
      aria-label={label}
      aria-multiselectable={multiple}
      data-tint={tint}
      style={{ height }}
      ref={ref}
      tabIndex={0}
      onScroll={e => scroll(e.currentTarget.scrollTop)}
      aria-activedescendant={
        visible.some(({ start, end }) => current >= start && current < end)
          ? prefix + current
          : undefined
      }
      onKeyDown={e => {
        if (!items.length || e.target !== e.currentTarget) return
        const root = e.currentTarget
        let next = current
        switch (e.key) {
          case 'ArrowDown':
            next = adjacent(count)
            break
          case 'ArrowUp':
            next = adjacent(-count)
            break
          case 'ArrowLeft':
            next = Math.max(0, current - 1)
            break
          case 'ArrowRight':
            next = Math.min(items.length - 1, current + 1)
            break
          case 'Home':
            next = 0
            break
          case 'End':
            next = items.length - 1
            break
          case 'Enter':
          case ' ':
            choose(current, e.shiftKey, multiple)
            break
          default:
            return
        }
        e.preventDefault()
        if (next !== current) {
          setFocus(ids[next])
          if (e.shiftKey && multiple) choose(next, true, false)
        }
        const g = groups.find(g => g.end > next)!
        const top = g.top + Math.floor((next - g.start) / count) * step
        root.scrollTop = Math.min(
          top,
          Math.max(root.scrollTop, top + step + header - root.clientHeight)
        )
      }}
    >
      <div style={{ height: total, position: 'relative' }}>
        {visible.map(({ g, start, end, skip }) => (
          <div
            key={g.start}
            role={section ? 'group' : undefined}
            aria-label={g.title}
            style={{
              position: 'absolute',
              insetInline: 0,
              top: g.top,
              height: g.height,
            }}
          >
            {section && (
              <div
                aria-hidden
                className="dz-list-view__header"
                style={{ height: header }}
              >
                {g.title}
              </div>
            )}
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(' + count + ', minmax(0, 1fr))',
                paddingTop: skip * step,
              }}
            >
              {items.slice(start, end).map((item, k) => {
                const i = start + k
                return (
                  <div
                    role="option"
                    key={ids[i]}
                    id={prefix + i}
                    aria-selected={selection.has(ids[i]!)}
                    aria-posinset={i + 1}
                    aria-setsize={items.length}
                    data-current={current === i}
                    style={{ height: step }}
                    onClick={e => {
                      ref.current?.focus({ preventScroll: true })
                      choose(i, e.shiftKey, e.ctrlKey || e.metaKey)
                    }}
                  >
                    {renderItem(item)}
                  </div>
                )
              })}
            </div>
          </div>
        ))}
      </div>
      {(loading ?? (!items.length ? empty : null)) != null && (
        <div
          className="dz-list-view__status"
          role="status"
          style={{ height: step }}
        >
          {loading ?? empty}
        </div>
      )}
    </div>
  )
}

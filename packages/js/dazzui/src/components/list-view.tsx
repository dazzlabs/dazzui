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
  /**
   * Enables drag-and-drop and keyboard (`Alt+ArrowUp` / `Alt+ArrowDown`)
   * reordering. Receives the dragged/moved source item ID and target item ID.
   */
  onReorder?: (sourceId: string, targetId: string) => void
  /** Custom live-region announcement after an item is reordered. */
  reorderAnnouncement?: (
    sourceId: string,
    position: number,
    total: number
  ) => string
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
  onReorder,
  reorderAnnouncement,
  tint = 'primary',
  'aria-label': label,
}: GridListProps<T>) {
  const ref = useRef<HTMLDivElement>(null)
  const prefix = useId()
  const [offset, scroll] = useState(0)
  const lastWindowSig = useRef('')
  const [focus, setFocus] = useState<string>()
  const [own, setOwn] = useState<string[]>([])
  const [draggingId, setDraggingId] = useState<string | null>(null)
  const [overId, setOverId] = useState<string | null>(null)
  const [announcement, setAnnouncement] = useState('')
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
  const idToIndex = useMemo(() => {
    const map = new Map<string, number>()
    for (let i = 0; i < ids.length; i++) map.set(ids[i]!, i)
    return map
  }, [ids])
  const current = useMemo(
    () => Math.max(0, idToIndex.get(focus ?? ids[0] ?? '') ?? -1),
    [idToIndex, ids, focus]
  )
  useEffect(() => {
    if (followTail && ref.current)
      ref.current.scrollTop = ref.current.scrollHeight
  }, [followTail, items.length, total, loading])
  function choose(i: number, range: boolean, toggle: boolean) {
    const id = ids[i]!
    const from =
      anchor.current === undefined
        ? current
        : (idToIndex.get(anchor.current) ?? -1)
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
  function findGroupIndex(itemIndex: number) {
    let lo = 0
    let hi = groups.length - 1
    while (lo < hi) {
      const mid = (lo + hi) >>> 1
      if (groups[mid]!.end <= itemIndex) lo = mid + 1
      else hi = mid
    }
    return lo
  }
  function computeVisible(scrollTop: number) {
    const minY = scrollTop - step
    const maxY = scrollTop + height + step
    let lo = 0
    let hi = groups.length
    while (lo < hi) {
      const mid = (lo + hi) >>> 1
      const g = groups[mid]!
      if (g.top + g.height <= minY) lo = mid + 1
      else hi = mid
    }
    const result: {
      g: (typeof groups)[number]
      start: number
      end: number
      skip: number
    }[] = []
    const pageRows = Math.ceil(height / step) + 3
    for (let idx = lo; idx < groups.length; idx++) {
      const g = groups[idx]!
      if (g.top >= maxY) break
      const skip = Math.max(
        0,
        Math.floor((scrollTop - g.top - header) / step) - 1
      )
      const start = g.start + skip * count
      const end = Math.min(g.end, start + pageRows * count)
      result.push({ g, start, end, skip })
    }
    return result
  }
  // A short last row must not let vertical navigation drift into the
  // wrong column in the next section.
  function adjacent(delta: number) {
    const index = findGroupIndex(current)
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
  function announceReorder(sourceId: string, targetIndex: number) {
    const position = targetIndex + 1
    const message = reorderAnnouncement
      ? reorderAnnouncement(sourceId, position, ids.length)
      : `${sourceId} moved to position ${position} of ${ids.length}`
    setAnnouncement(message)
  }
  const overPosition = useMemo<'before' | 'after' | null>(() => {
    if (!draggingId || !overId || draggingId === overId) return null
    const from = idToIndex.get(draggingId) ?? -1
    const to = idToIndex.get(overId) ?? -1
    if (from < 0 || to < 0) return null
    return from < to ? 'after' : 'before'
  }, [draggingId, overId, idToIndex])
  const visible = computeVisible(offset)
  lastWindowSig.current = visible
    .map(v => `${v.g.start}:${v.start}:${v.end}`)
    .join(';')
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
      onScroll={e => {
        const nextOffset = e.currentTarget.scrollTop
        const nextSig = computeVisible(nextOffset)
          .map(v => `${v.g.start}:${v.start}:${v.end}`)
          .join(';')
        if (nextSig !== lastWindowSig.current) {
          lastWindowSig.current = nextSig
          scroll(nextOffset)
        }
      }}
      aria-activedescendant={
        visible.some(({ start, end }) => current >= start && current < end)
          ? prefix + current
          : undefined
      }
      onKeyDown={e => {
        if (!items.length || e.target !== e.currentTarget) return
        const root = e.currentTarget
        if (
          onReorder &&
          e.altKey &&
          (e.key === 'ArrowUp' || e.key === 'ArrowDown')
        ) {
          const delta = e.key === 'ArrowUp' ? -count : count
          const targetIndex = current + delta
          if (targetIndex >= 0 && targetIndex < items.length) {
            const sourceId = ids[current]!
            const targetId = ids[targetIndex]!
            e.preventDefault()
            onReorder(sourceId, targetId)
            setFocus(sourceId)
            announceReorder(sourceId, targetIndex)
          }
          return
        }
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
        const g = groups[findGroupIndex(next)]!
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
                const id = ids[i]!
                return (
                  <div
                    role="option"
                    key={id}
                    id={prefix + i}
                    aria-selected={selection.has(id)}
                    aria-posinset={i + 1}
                    aria-setsize={items.length}
                    data-current={current === i}
                    data-dragging={draggingId === id ? 'true' : undefined}
                    data-drop-position={
                      overId === id ? (overPosition ?? undefined) : undefined
                    }
                    draggable={onReorder ? true : undefined}
                    style={{ height: step }}
                    onDragStart={
                      onReorder
                        ? e => {
                            e.dataTransfer.effectAllowed = 'move'
                            e.dataTransfer.setData('text/plain', id)
                            setDraggingId(id)
                            setOverId(null)
                          }
                        : undefined
                    }
                    onDragOver={
                      onReorder
                        ? e => {
                            if (draggingId && draggingId !== id) {
                              e.preventDefault()
                              e.dataTransfer.dropEffect = 'move'
                              if (overId !== id) setOverId(id)
                            }
                          }
                        : undefined
                    }
                    onDragLeave={
                      onReorder
                        ? e => {
                            if (
                              overId === id &&
                              !e.currentTarget.contains(
                                e.relatedTarget as Node | null
                              )
                            ) {
                              setOverId(null)
                            }
                          }
                        : undefined
                    }
                    onDrop={
                      onReorder
                        ? e => {
                            e.preventDefault()
                            const sourceId =
                              draggingId || e.dataTransfer.getData('text/plain')
                            setDraggingId(null)
                            setOverId(null)
                            if (sourceId && sourceId !== id) {
                              onReorder(sourceId, id)
                              setFocus(sourceId)
                              announceReorder(sourceId, i)
                            }
                          }
                        : undefined
                    }
                    onDragEnd={
                      onReorder
                        ? () => {
                            setDraggingId(null)
                            setOverId(null)
                          }
                        : undefined
                    }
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
      {onReorder && (
        <span
          role="status"
          aria-live="polite"
          aria-atomic="true"
          className="dz-list-view__sr-only"
        >
          {announcement}
        </span>
      )}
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

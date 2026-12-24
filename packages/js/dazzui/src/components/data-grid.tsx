import { useId, useMemo, useRef, useState, type ReactNode } from 'react'
import { Checkbox } from './checkbox'
import type { Tint } from '../lib/tint'

export interface DataGridColumn<T> {
  id: string
  title: string
  width: number
  minWidth?: number
  align?: 'start' | 'end'
  cell: (row: T) => ReactNode
  /** Omit on columns that cannot be sorted. */
  compare?: (a: T, b: T) => number
}
export interface DataGridSort {
  column: string
  direction: 'ascending' | 'descending'
}
export interface DataGridProps<T> {
  rows: readonly T[]
  /** Unique, stable across inserts and sort changes. */
  rowId: (row: T) => string
  columns: readonly DataGridColumn<T>[]
  height: number
  rowHeight?: number
  stickyHeader?: boolean
  selected?: readonly string[]
  onSelectedChange?: (ids: string[]) => void
  sort?: DataGridSort | null
  onSortChange?: (sort: DataGridSort | null) => void
  onColumnResize?: (column: string, width: number) => void
  tint?: Tint
  'aria-label': string
}

// Base UI supplies the mixed and individual checks. The viewport owns
// focus because the row it refers to may leave the mounted window.
export function DataGrid<T>({
  rows,
  rowId,
  columns,
  height,
  rowHeight = 32,
  stickyHeader = true,
  selected,
  onSelectedChange,
  sort,
  onSortChange,
  onColumnResize,
  tint = 'primary',
  'aria-label': label,
}: DataGridProps<T>) {
  const root = useRef<HTMLDivElement>(null)
  const prefix = useId()
  const [scrollStart, setScrollStart] = useState(0)
  const [ownSort, setSort] = useState<DataGridSort | null>(null)
  const order = sort === undefined ? ownSort : sort
  const [widths, resize] = useState(new Map<string, number>())
  const drag = useRef<{ start: number; width: number } | null>(null)
  const [selection, setSelection] = useState<string[]>([])
  const chosen = useMemo(
    () => new Set(selected ?? selection),
    [selected, selection]
  )
  const [focus, setFocus] = useState<string>()
  const anchor = useRef<string | undefined>(undefined)
  const data = useMemo(() => {
    const compare = columns.find(c => c.id === order?.column)?.compare
    if (!order || !compare) return rows
    return [...rows].sort((a, b) =>
      order.direction === 'ascending' ? compare(a, b) : compare(b, a)
    )
  }, [rows, columns, order])
  const ids = useMemo(() => data.map(rowId), [data, rowId])
  const idToIndex = useMemo(() => {
    const map = new Map<string, number>()
    for (let i = 0; i < ids.length; i++) map.set(ids[i]!, i)
    return map
  }, [ids])
  const count = useMemo(
    () => ids.reduce((sum, id) => sum + Number(chosen.has(id)), 0),
    [ids, chosen]
  )
  const current = useMemo(
    () => Math.max(0, focus === undefined ? -1 : (idToIndex.get(focus) ?? -1)),
    [idToIndex, focus]
  )
  const step = Math.max(1, rowHeight)
  const visibleCount = Math.ceil(height / step)
  const maxStart = Math.max(0, ids.length - visibleCount)
  const start = Math.max(0, Math.min(maxStart, scrollStart))
  const end = Math.min(ids.length, start + visibleCount + 6)
  const set = (next: string[]) => {
    if (selected === undefined) setSelection(next)
    onSelectedChange?.(next)
  }
  function pick(i: number, range = false, toggle = false) {
    const id = ids[i]!
    const a =
      anchor.current === undefined
        ? current
        : (idToIndex.get(anchor.current) ?? -1)
    const next = toggle ? new Set(chosen) : new Set<string>()
    if (range && a >= 0) {
      if (anchor.current === undefined) anchor.current = ids[a]
      for (const item of ids.slice(Math.min(i, a), Math.max(i, a) + 1))
        next.add(item)
    } else {
      anchor.current = id
      if (next.has(id)) next.delete(id)
      else next.add(id)
    }
    setFocus(id)
    set([...next])
  }
  function cycle(id: string) {
    const next: DataGridSort | null =
      order?.column !== id
        ? { column: id, direction: 'ascending' }
        : order.direction === 'ascending'
          ? { column: id, direction: 'descending' }
          : null
    if (sort === undefined) setSort(next)
    onSortChange?.(next)
    if (root.current) root.current.scrollTop = 0
    setScrollStart(0)
  }
  const sizes = columns.map(c =>
    Math.max(c.minWidth ?? 56, widths.get(c.id) ?? c.width)
  )
  return (
    <div
      className="dz-data-grid"
      ref={root}
      role="grid"
      aria-label={label}
      aria-rowcount={rows.length + 1}
      aria-multiselectable
      tabIndex={0}
      data-tint={tint}
      aria-activedescendant={
        current >= start && current < end ? prefix + current : undefined
      }
      style={{ height }}
      onScroll={e => {
        const next = Math.max(
          0,
          Math.min(maxStart, Math.floor(e.currentTarget.scrollTop / step) - 3)
        )
        setScrollStart(prev => (prev === next ? prev : next))
      }}
      onKeyDown={e => {
        if (e.target !== e.currentTarget || !ids.length) return
        const i =
          e.key === 'Home'
            ? 0
            : e.key === 'End'
              ? ids.length - 1
              : e.key === 'ArrowUp'
                ? Math.max(0, current - 1)
                : e.key === 'ArrowDown'
                  ? Math.min(ids.length - 1, current + 1)
                  : current
        if (e.key === ' ' || e.key === 'Enter') pick(i, e.shiftKey, true)
        else if (['ArrowUp', 'ArrowDown', 'Home', 'End'].includes(e.key)) {
          if (e.shiftKey) pick(i, true)
          else setFocus(ids[i])
        } else return
        e.preventDefault()
        const viewport = e.currentTarget
        const top = i * step
        const bottom =
          top +
          step +
          (viewport.firstElementChild?.firstElementChild?.clientHeight ?? 0)
        if (top < viewport.scrollTop) viewport.scrollTop = top
        else if (bottom > viewport.scrollTop + viewport.clientHeight)
          viewport.scrollTop = bottom - viewport.clientHeight
      }}
    >
      <div style={{ width: 'max-content', minWidth: '100%' }}>
        <div
          role="row"
          aria-rowindex={1}
          className="dz-data-grid__head"
          data-sticky={stickyHeader}
        >
          <div role="columnheader">
            <Checkbox
              tint={tint}
              aria-label="Select all rows"
              disabled={!ids.length}
              checked={!!count && count === ids.length}
              indeterminate={!!count && count < ids.length}
              onCheckedChange={() => set(count === ids.length ? [] : ids)}
            />
          </div>
          {columns.map((c, j) => {
            const direction =
              order?.column === c.id ? order.direction : undefined
            const width = sizes[j]!
            function change(value: number) {
              const w = Math.max(c.minWidth ?? 56, Math.round(value))
              resize(old => new Map(old).set(c.id, w))
              onColumnResize?.(c.id, w)
            }
            return (
              <div
                key={c.id}
                role="columnheader"
                aria-sort={direction}
                style={{ width, textAlign: c.align }}
              >
                {c.compare ? (
                  <button type="button" onClick={() => cycle(c.id)}>
                    {c.title}
                    {direction === 'ascending' ? ' ↑' : direction ? ' ↓' : ''}
                  </button>
                ) : (
                  c.title
                )}
                <span
                  role="separator"
                  aria-label={c.title}
                  aria-orientation="vertical"
                  aria-valuenow={width}
                  aria-valuemin={c.minWidth ?? 56}
                  tabIndex={0}
                  onPointerDown={e => {
                    drag.current = { start: e.clientX, width }
                    e.currentTarget.setPointerCapture(e.pointerId)
                  }}
                  onPointerMove={e => {
                    if (
                      drag.current &&
                      e.currentTarget.hasPointerCapture(e.pointerId)
                    )
                      change(
                        drag.current.width + e.clientX - drag.current.start
                      )
                  }}
                  onLostPointerCapture={() => {
                    drag.current = null
                  }}
                  onKeyDown={e => {
                    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
                      e.preventDefault()
                      change(width + (e.key === 'ArrowRight' ? 8 : -8))
                    }
                  }}
                />
              </div>
            )
          })}
        </div>
        <div
          style={{
            height: ids.length * step,
            paddingTop: start * step,
            boxSizing: 'border-box',
          }}
        >
          {data.slice(start, end).map((row, index) => {
            const i = index + start,
              id = ids[i]!,
              active = chosen.has(id)
            return (
              <div
                role="row"
                key={id}
                id={prefix + i}
                data-current={current === i}
                aria-rowindex={i + 2}
                aria-selected={active}
                style={{ height: step }}
                onClick={e => {
                  root.current?.focus({ preventScroll: true })
                  pick(i, e.shiftKey, e.metaKey || e.ctrlKey)
                }}
              >
                <div role="gridcell" onClick={e => e.stopPropagation()}>
                  <Checkbox
                    aria-label={'Select row ' + (i + 1)}
                    tabIndex={-1}
                    checked={active}
                    tint={tint}
                    onCheckedChange={() => {
                      pick(i, false, true)
                      root.current?.focus({ preventScroll: true })
                    }}
                  />
                </div>
                {columns.map((c, j) => (
                  <div
                    key={c.id}
                    role="gridcell"
                    style={{ width: sizes[j], textAlign: c.align }}
                  >
                    {c.cell(row)}
                  </div>
                ))}
              </div>
            )
          })}
        </div>
      </div>
    </div>
  )
}

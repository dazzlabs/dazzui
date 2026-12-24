import { ChevronRight12Regular } from '@fluentui/react-icons'
import type { CSSProperties, KeyboardEvent, ReactNode } from 'react'
import { useId, useCallback, useMemo, useRef, useState } from 'react'

import { Checkbox } from './checkbox'
import type { TreeDataGridColumn } from './tree-data-grid'
import { cx } from '../lib/cx'
import type { Tint } from '../lib/tint'

export type TreeSize = 'small' | 'medium'

/** The tree's drawing: the default file tree, or the tighter sidebar tree. */
export type TreeVariant = 'default' | 'sidebar'

export interface TreeNode<T extends string = string> {
  id: T
  label: ReactNode
  /** A glyph before the label — a file's kind, a folder, a status. */
  icon?: ReactNode
  /** A trailing aside: a count, a change marker, a `Badge`. */
  meta?: ReactNode
  disabled?: boolean
  /** Show a placeholder while the caller fetches children after expansion. */
  loading?: boolean
  /**
   * Present at all — empty included — marks the node as a branch. An empty
   * array is how an empty folder still draws a twisty and still opens, which
   * is the difference between "nothing in here" and "not a folder".
   */
  children?: readonly TreeNode<T>[]
  /**
   * What type-ahead matches on, where the label is an element rather than a
   * string. A string label needs nothing.
   */
  text?: string
}

export interface TreeProps<T extends string = string> {
  items: readonly TreeNode<T>[]
  /** Controlled open branches. Pair with `onExpandedChange`. */
  expanded?: readonly T[]
  defaultExpanded?: readonly T[]
  onExpandedChange?: (expanded: T[]) => void
  /** A bounded viewport windows the fixed-height visible rows. */
  height?: number
  multiple?: boolean
  selection?: readonly T[]
  onSelectionChange?: (ids: T[]) => void
  /** Checked leaf IDs. Branches derive their mixed state from enabled leaves. */
  checked?: readonly T[]
  onCheckedChange?: (ids: T[]) => void
  onRename?: (id: T, label: string) => void
  onMove?: (id: T, target: T, position: 'before' | 'inside' | 'after') => void
  selected?: T | null
  onSelectedChange?: (id: T) => void
  size?: TreeSize
  /**
   * `sidebar` tightens the rows to the sidebar's 12px step, gives them a
   * hairline gap and drops the empty twisty a leaf would otherwise reserve.
   * The default keeps a file tree's columns aligned across leaves and branches.
   */
  variant?: TreeVariant
  /**
   * Which ramp the selected row is washed with. The hover comes off the
   * `normal` recipe either way — that one reads the theme's surface roles
   * rather than a ramp, which is what keeps a row's hover neutral while its
   * selection carries the accent.
   */
  tint?: Tint
  /** Names the tree for a reader who arrives at it out of context. */
  'aria-label'?: string
  className?: string
}

interface Row<T extends string> {
  node: TreeNode<T>
  level: number
  parent: T | undefined
  /** Position and count among its siblings, which a flat tree has to state. */
  index: number
  siblings: number
  branch: boolean
  open: boolean
}

function labelText<T extends string>(node: TreeNode<T>) {
  return (node.text ?? (typeof node.label === 'string' ? node.label : ''))
    .trim()
    .toLowerCase()
}

/**
 * The visible rows, in the order the eye reads them.
 *
 * A tree is nested and its keyboard is not: every arrow key moves between
 * rows that may be at any depth, so the flattening is not an implementation
 * shortcut but the model the navigation is actually written against.
 */
function flatten<T extends string>(
  items: readonly TreeNode<T>[],
  open: ReadonlySet<T>
): Row<T>[] {
  const out: Row<T>[] = []
  function walk(
    nodes: readonly TreeNode<T>[],
    level: number,
    parent: T | undefined
  ) {
    const siblings = nodes.length
    for (let index = 0; index < siblings; index++) {
      const node = nodes[index]!
      const branch = node.children !== undefined
      const isOpen = branch && open.has(node.id)
      out.push({
        node,
        level,
        parent,
        index,
        siblings,
        branch,
        open: isOpen,
      })
      if (isOpen && node.children?.length) {
        walk(node.children, level + 1, node.id)
      }
    }
  }
  walk(items, 1, undefined)
  return out
}

/**
 * A hierarchy the reader walks.
 *
 * This is the one component in the package with no Base UI part under it, and
 * it is worth saying why the behaviour is written out rather than borrowed: a
 * tree's keyboard is not a list's. `ArrowRight` opens a shut branch and
 * descends into an open one; `ArrowLeft` shuts an open branch and climbs out
 * of a leaf; the whole tree is one tab stop, so focus roves inside it rather
 * than tabbing through a hundred files. None of that falls out of a
 * `Collapsible` per node — a tree of disclosures is a hundred tab stops and
 * no way across them.
 *
 * A branch and a leaf answer a click differently on purpose. Clicking a
 * folder opens it *and* selects it, because in a file tree those are one
 * gesture; clicking the twisty alone opens it and leaves the selection where
 * it was, which is how a reader looks inside a folder without losing the file
 * they were reading.
 */
export function Tree<T extends string = string>(props: TreeProps<T>) {
  return <TreeSurface {...props} />
}

export interface TreeCheckCounts {
  leaves: number
  checked: number
}

export function computeTreeCheckCounts<T extends string>(
  items: readonly TreeNode<T>[],
  marks: ReadonlySet<T>
): Map<T, TreeCheckCounts> {
  const counts = new Map<T, TreeCheckCounts>()
  function visit(node: TreeNode<T>): TreeCheckCounts {
    let leaves = 0
    let checked = 0
    if (node.children?.length) {
      for (let i = 0; i < node.children.length; i++) {
        const child = visit(node.children[i]!)
        leaves += child.leaves
        checked += child.checked
      }
    } else {
      leaves = 1
      checked = marks.has(node.id) ? 1 : 0
    }
    const entry =
      node.disabled || node.loading
        ? { leaves: 0, checked: 0 }
        : { leaves, checked }
    counts.set(node.id, entry)
    return entry
  }
  for (let i = 0; i < items.length; i++) visit(items[i]!)
  return counts
}

function leafIds<T extends string>(node: TreeNode<T>): T[] {
  const out: T[] = []
  function collect(current: TreeNode<T>) {
    if (current.disabled || current.loading) return
    if (current.children?.length) {
      for (let i = 0; i < current.children.length; i++) {
        collect(current.children[i]!)
      }
      return
    }
    out.push(current.id)
  }
  collect(node)
  return out
}

export function TreeSurface<T extends string = string>({
  grid,
  height,
  multiple,
  selection,
  onSelectionChange,
  checked,
  onCheckedChange,
  onMove,
  onRename,
  items,
  expanded,
  defaultExpanded,
  onExpandedChange,
  selected,
  onSelectedChange,
  size = 'medium',
  variant = 'default',
  tint = 'primary',
  className,
  ...props
}: TreeProps<T> & {
  grid?: { columns: TreeDataGridColumn<T>[]; header: ReactNode; width: number }
}) {
  const [ownExpanded, setOwnExpanded] = useState<readonly T[]>(
    defaultExpanded ?? []
  )
  const open = useMemo(
    () => new Set(expanded ?? ownExpanded),
    [expanded, ownExpanded]
  )
  const rows = useMemo(() => flatten(items, open), [items, open])
  const idToIndex = useMemo(() => {
    const map = new Map<T, number>()
    for (let i = 0; i < rows.length; i++) map.set(rows[i]!.node.id, i)
    return map
  }, [rows])

  /* The roving tab stop. It starts on the selection so that tabbing into a
     tree lands where the reader left off rather than at the top of a file
     list they have already scrolled past. */
  const [active, setActive] = useState<T | undefined>(
    () => selected ?? items[0]?.id
  )
  const refs = useRef(new Map<T, HTMLDivElement | null>())
  const typed = useRef<{ prefix: string; at: number }>({ prefix: '', at: 0 })

  const prefix = useId()
  const viewport = useRef<HTMLDivElement>(null)
  const [scrollStart, setScrollStart] = useState(0)
  const [ownSelection, setSelection] = useState<T[]>([])
  const anchor = useRef<T | undefined>(undefined)
  const [editing, edit] = useState<T>()
  const drag = useRef<T | undefined>(undefined)
  const chosen = useMemo(
    () => new Set(selection ?? ownSelection),
    [selection, ownSelection]
  )
  const marks = useMemo(() => new Set(checked), [checked])
  const checkCounts = useMemo(
    () => (checked ? computeTreeCheckCounts(items, marks) : null),
    [checked, items, marks]
  )
  const step = size === 'small' ? 24 : 28
  const limit = height ? Math.ceil(height / step) + 6 : rows.length
  const maxStart = Math.max(0, rows.length - limit)
  const start = height ? Math.max(0, Math.min(maxStart, scrollStart)) : 0

  const focusRow = (id: T) => {
    setActive(id)
    const el = viewport.current
    if (height && el) {
      const top = at(id) * step
      el.scrollTop = Math.min(
        top,
        Math.max(el.scrollTop, top + step + (grid ? 32 : 0) - el.clientHeight)
      )
      el.focus({ preventScroll: true })
    } else refs.current.get(id)?.focus()
  }

  function pick(id: T, range: boolean, toggle: boolean) {
    if (!multiple) {
      onSelectedChange?.(id)
      return
    }
    const from = anchor.current === undefined ? -1 : at(anchor.current)
    const next = toggle ? new Set(chosen) : new Set<T>()
    if (range && from >= 0) {
      const to = at(id)
      for (const row of rows.slice(Math.min(from, to), Math.max(from, to) + 1))
        if (!row.node.disabled) next.add(row.node.id)
    } else {
      anchor.current = id
      if (next.has(id)) next.delete(id)
      else next.add(id)
    }
    if (selection === undefined) setSelection([...next])
    onSelectionChange?.([...next])
  }
  function check(ids: T[]) {
    const next = new Set(marks)
    const all = ids.every(id => marks.has(id))
    for (const id of ids)
      if (all) next.delete(id)
      else next.add(id)
    onCheckedChange?.([...next])
  }

  const setOpen = useCallback(
    (id: T, next: boolean) => {
      const value = new Set(open)
      if (next) value.add(id)
      else value.delete(id)
      const list = [...value]
      if (expanded === undefined) setOwnExpanded(list)
      onExpandedChange?.(list)
    },
    [expanded, onExpandedChange, open]
  )

  /* Shutting a folder can take the roving tab stop with it, and a tree with
     no `tabIndex={0}` anywhere cannot be tabbed into at all. So the stop
     falls back to the first row rather than to nothing. */
  const stop =
    active !== undefined && idToIndex.has(active) ? active : rows[0]?.node.id

  const at = (id: T) => idToIndex.get(id) ?? -1

  const move = (from: number, by: number) => {
    let index = from + by
    while (rows[index]?.node.disabled) index += by
    const next = rows[index]
    if (next) focusRow(next.node.id)
  }

  const onKeyDown = (row: Row<T>) => (event: KeyboardEvent<HTMLDivElement>) => {
    const here = at(row.node.id)
    if (event.key === 'F2' && onRename && !row.node.disabled) {
      event.preventDefault()
      edit(row.node.id)
      return
    }
    /* Only the keys the tree actually consumed are swallowed. Preventing the
       default on everything would take Escape away from a dialog the tree is
       inside, and ⌘A away from the page. */
    let handled = true
    switch (event.key) {
      case 'ArrowDown':
        move(here, 1)
        break
      case 'ArrowUp':
        move(here, -1)
        break
      case 'ArrowRight':
        /* Open, then descend — two presses rather than one, so a reader
           opening a folder does not also lose their place inside it. */
        if (row.branch && !row.open && !row.node.disabled)
          setOpen(row.node.id, true)
        else if (row.open && rows[here + 1]?.parent === row.node.id) {
          const child = rows
            .slice(here + 1)
            .find(
              candidate =>
                candidate.parent === row.node.id && !candidate.node.disabled
            )
          if (child) focusRow(child.node.id)
        }
        break
      case 'ArrowLeft':
        if (row.branch && row.open) setOpen(row.node.id, false)
        else if (row.parent !== undefined) focusRow(row.parent)
        break
      case 'Home':
        if (rows[0]) focusRow(rows[0].node.id)
        break
      case 'End': {
        const last = rows[rows.length - 1]
        if (last) focusRow(last.node.id)
        break
      }
      case 'Enter':
      case ' ':
        if (row.node.disabled) break
        if (event.key === ' ' && checked) {
          check(leafIds(row.node))
          break
        }
        pick(
          row.node.id,
          event.shiftKey,
          event.key === ' ' || event.metaKey || event.ctrlKey
        )
        if (row.branch && (!multiple || event.key === 'Enter'))
          setOpen(row.node.id, !row.open)
        break
      default: {
        /* Type-ahead over the *visible* rows only: a name inside a shut
           folder is not on screen, and jumping to something the reader
           cannot see is worse than not jumping. */
        if (event.key.length !== 1 || event.metaKey || event.ctrlKey) {
          handled = false
          break
        }
        const now = Date.now()
        const duration = getComputedStyle(event.currentTarget)
          .getPropertyValue('--tree-typeahead-window')
          .trim()
        const typeaheadWindow =
          parseFloat(duration) * (duration.endsWith('ms') ? 1 : 1000)
        const prefix =
          now - typed.current.at < typeaheadWindow
            ? typed.current.prefix + event.key.toLowerCase()
            : event.key.toLowerCase()
        typed.current = { prefix, at: now }
        const order = [...rows.slice(here + 1), ...rows.slice(0, here + 1)]
        const hit = order.find(
          candidate =>
            !candidate.node.disabled &&
            labelText(candidate.node).startsWith(prefix)
        )
        if (hit) focusRow(hit.node.id)
        break
      }
    }
    if (handled) event.preventDefault()
  }

  const visible = rows.slice(start, start + limit)
  const stopIndex = stop === undefined ? -1 : at(stop)
  const current = stopIndex >= 0 ? rows[stopIndex] : undefined
  return (
    <div
      role={grid ? 'treegrid' : 'tree'}
      ref={viewport}
      style={
        height
          ? { height, overflow: 'auto' }
          : grid
            ? { overflowX: 'auto' }
            : undefined
      }
      aria-rowcount={grid ? rows.length + 1 : undefined}
      aria-multiselectable={multiple}
      tabIndex={height ? 0 : undefined}
      aria-activedescendant={
        height && stopIndex >= start && stopIndex < start + limit
          ? prefix + stopIndex
          : undefined
      }
      onScroll={
        height
          ? e => {
              const next = Math.max(
                0,
                Math.min(
                  maxStart,
                  Math.floor(e.currentTarget.scrollTop / step) - 3
                )
              )
              setScrollStart(prev => (prev === next ? prev : next))
            }
          : undefined
      }
      onKeyDown={
        height && current
          ? e => {
              if (e.target === e.currentTarget) onKeyDown(current)(e)
            }
          : undefined
      }
      /* Every `--control-color-*` is declared inside `[data-tint]`, so the
         ramp has to be bound here or the rows would inherit a dead value.
         It is a prop rather than a constant for the reason `Sidebar`'s rows
         take one: a column of selectable rows is exactly where a window says
         which accent it runs on. */
      data-tint={tint}
      data-size={size}
      data-variant={variant}
      className={cx(
        'dz-tree',
        grid && 'dz-tree-grid',
        height ? 'dz-tree--virtual' : undefined,
        className
      )}
      {...props}
    >
      {grid?.header}
      {height && start > 0 ? (
        <div aria-hidden style={{ flex: 'none', height: start * step }} />
      ) : null}
      {visible.map((row, index) => {
        const id = row.node.id
        const selectedRow = multiple ? chosen.has(id) : selected === id
        const counts = checkCounts?.get(id)
        const leafCount = counts?.leaves ?? 0
        const count = counts?.checked ?? 0
        const label =
          row.node.text ??
          (typeof row.node.label === 'string' ? row.node.label : id)
        const contents = (
          <>
            <span
              aria-hidden
              className="dz-tree__twisty"
              onClick={event => {
                if (!row.branch || row.node.disabled) return
                /* The twisty is the one target that opens without selecting,
                   so it has to stop the row's own handler. */
                event.stopPropagation()
                setOpen(id, !row.open)
              }}
            >
              {row.branch ? <ChevronRight12Regular /> : null}
            </span>
            {row.node.icon ? (
              <span aria-hidden className="dz-tree__icon">
                {row.node.icon}
              </span>
            ) : null}
            {checked ? (
              <span
                onClick={e => e.stopPropagation()}
                onKeyDown={e => e.stopPropagation()}
              >
                <Checkbox
                  aria-label={label}
                  tint={tint}
                  size="small"
                  tabIndex={-1}
                  disabled={!leafCount}
                  checked={count > 0 && count === leafCount}
                  indeterminate={count > 0 && count < leafCount}
                  onCheckedChange={() => check(leafIds(row.node))}
                />
              </span>
            ) : null}
            {onRename && editing === id ? (
              <input
                className="dz-tree-grid__edit"
                aria-label="Rename"
                defaultValue={label}
                autoFocus
                onFocus={e => e.currentTarget.select()}
                onClick={e => e.stopPropagation()}
                onBlur={() => edit(undefined)}
                onKeyDown={e => {
                  e.stopPropagation()
                  if (e.key === 'Enter' || e.key === 'Escape') {
                    e.preventDefault()
                    const value = e.currentTarget.value.trim()
                    if (e.key === 'Enter' && value && value !== label)
                      onRename(id, value)
                    edit(undefined)
                    focusRow(id)
                  }
                }}
              />
            ) : (
              <span
                className="dz-tree__label"
                onDoubleClick={() => {
                  if (onRename && !row.node.disabled) edit(id)
                }}
              >
                {row.node.label}
              </span>
            )}
            {row.open && row.node.loading ? (
              <span role="status" className="dz-tree__meta">
                Loading…
              </span>
            ) : null}
            {!grid && row.node.meta ? (
              <span className="dz-tree__meta">{row.node.meta}</span>
            ) : null}
          </>
        )
        return (
          <div
            key={id}
            ref={element => {
              if (element) refs.current.set(id, element)
              else refs.current.delete(id)
            }}
            role={grid ? 'row' : 'treeitem'}
            aria-rowindex={grid ? start + index + 2 : undefined}
            id={height ? prefix + (start + index) : undefined}
            data-active={id === stop}
            draggable={
              onMove && !row.node.disabled && editing === undefined
                ? true
                : undefined
            }
            onDragStart={e => {
              if (!onMove || row.node.disabled) return
              drag.current = id
              e.dataTransfer.setData('text/plain', id)
            }}
            onDragEnd={() => {
              drag.current = undefined
            }}
            onDragOver={e => {
              if (onMove && drag.current !== undefined && !row.node.disabled)
                e.preventDefault()
            }}
            onDrop={e => {
              const source = drag.current
              if (!onMove || source === undefined || row.node.disabled) return
              e.preventDefault()
              for (
                let parent: T | undefined = id;
                parent !== undefined;
                parent = rows[at(parent)]?.parent
              )
                if (source === parent) return
              const box = e.currentTarget.getBoundingClientRect()
              const y = (e.clientY - box.top) / box.height
              onMove(
                source,
                id,
                row.branch && y > 0.25 && y < 0.75
                  ? 'inside'
                  : y < 0.5
                    ? 'before'
                    : 'after'
              )
            }}
            aria-level={row.level}
            aria-posinset={row.index + 1}
            aria-setsize={row.siblings}
            aria-expanded={row.branch ? row.open : undefined}
            aria-selected={selectedRow}
            aria-disabled={row.node.disabled || undefined}
            tabIndex={!height && id === stop ? 0 : -1}
            data-branch={row.branch}
            data-selected={selectedRow}
            className="dz-tree__item"
            /* Depth is a number the stylesheet multiplies by one step, so the
               indent is a decision made once rather than a length repeated
               per level. */
            style={
              {
                '--tree-depth': row.level - 1,
                width: grid?.width,
                ...(height ? { height: step, flex: 'none' } : {}),
              } as CSSProperties
            }
            onFocus={() => setActive(id)}
            onKeyDown={onKeyDown(row)}
            onClick={event => {
              if (row.node.disabled) return
              if (height) focusRow(id)
              pick(id, event.shiftKey, event.metaKey || event.ctrlKey)
              if (row.branch && !multiple) setOpen(id, !row.open)
            }}
          >
            {grid
              ? grid.columns.map((c, i) => (
                  <div
                    role="gridcell"
                    key={c.id}
                    style={{ width: c.width, textAlign: c.align }}
                  >
                    {i === 0 ? contents : c.cell?.(row.node)}
                  </div>
                ))
              : contents}
          </div>
        )
      })}
      {height && start + limit < rows.length ? (
        <div
          aria-hidden
          style={{ flex: 'none', height: (rows.length - start - limit) * step }}
        />
      ) : null}
    </div>
  )
}

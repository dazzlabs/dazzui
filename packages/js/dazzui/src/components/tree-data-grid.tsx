import { useMemo, useRef, useState, type ReactNode } from 'react'
import { TreeSurface, type TreeNode, type TreeProps } from './tree'

export interface TreeDataGridColumn<T extends string = string> {
  id: string
  title: string
  width: number
  align?: 'start' | 'end'
  /** The first column always shows the disclosure and node label. */
  cell?: (item: TreeNode<T>) => ReactNode
  compare?: (a: TreeNode<T>, b: TreeNode<T>) => number
}
export interface TreeDataGridProps<
  T extends string = string,
> extends TreeProps<T> {
  columns: readonly [TreeDataGridColumn<T>, ...TreeDataGridColumn<T>[]]
  onColumnResize?: (id: string, width: number) => void
}

/** Order each sibling list separately so a match cannot leave its parent. */
export function TreeDataGrid<T extends string = string>({
  items,
  columns,
  onColumnResize,
  ...props
}: TreeDataGridProps<T>) {
  const [sort, setSort] = useState<{ id: string; desc: boolean }>()
  const [widths, setWidths] = useState(new Map<string, number>())
  const drag = useRef<{ left: number; width: number } | null>(null)
  const ordered = useMemo(() => {
    const compare = columns.find(c => c.id === sort?.id)?.compare
    if (!compare || !sort) return items
    const order = (nodes: readonly TreeNode<T>[]): TreeNode<T>[] =>
      [...nodes]
        .sort((a, b) => (sort.desc ? compare(b, a) : compare(a, b)))
        .map(node =>
          node.children ? { ...node, children: order(node.children) } : node
        )
    return order(items)
  }, [items, sort, columns])
  const sized = columns.map(c => ({
    ...c,
    width: Math.max(64, widths.get(c.id) ?? c.width),
  }))
  const header = (
    <div className="dz-tree-grid__head" role="row" aria-rowindex={1}>
      {sized.map(({ id, title, width, align, compare }) => {
        const direction =
          id === sort?.id ? (sort.desc ? 'descending' : 'ascending') : undefined
        const resize = (value: number) => {
          const next = Math.max(64, Math.round(value))
          setWidths(old => new Map(old).set(id, next))
          onColumnResize?.(id, next)
        }
        return (
          <div
            key={id}
            role="columnheader"
            aria-sort={direction}
            style={{ width, textAlign: align }}
          >
            {compare ? (
              <button
                type="button"
                onClick={() =>
                  setSort(
                    !direction
                      ? { id, desc: false }
                      : direction === 'ascending'
                        ? { id, desc: true }
                        : undefined
                  )
                }
              >
                {title}
                {direction === 'descending' ? ' ↓' : direction ? ' ↑' : ''}
              </button>
            ) : (
              title
            )}
            <span
              role="separator"
              tabIndex={0}
              aria-label={title}
              aria-orientation="vertical"
              aria-valuemin={64}
              aria-valuenow={width}
              onPointerDown={e => {
                drag.current = { left: e.clientX, width }
                e.currentTarget.setPointerCapture(e.pointerId)
              }}
              onPointerMove={e => {
                if (
                  drag.current &&
                  e.currentTarget.hasPointerCapture(e.pointerId)
                )
                  resize(drag.current.width + e.clientX - drag.current.left)
              }}
              onLostPointerCapture={() => {
                drag.current = null
              }}
              onKeyDown={e => {
                if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
                  e.preventDefault()
                  resize(width + (e.key === 'ArrowRight' ? 8 : -8))
                }
              }}
            />
          </div>
        )
      })}
    </div>
  )
  return (
    <TreeSurface
      {...props}
      items={ordered}
      grid={{
        columns: sized,
        header,
        width: sized.reduce((sum, c) => sum + c.width, 0),
      }}
    />
  )
}

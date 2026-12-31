import { SystemIcon } from './icon'
import { useState, type ComponentPropsWithoutRef, type ReactNode } from 'react'
import { cx } from '../lib/cx'
import { Button } from './button'
import { IconButton } from './icon-button'

export interface PaginationLabels {
  /** Accessible name for the `<nav>` landmark. Defaults to `'Pagination'`. */
  navigation: string
  /** Accessible name and tooltip for the previous-page button. Defaults to `'Previous page'`. */
  previousPage: string
  /** Accessible name and tooltip for the next-page button. Defaults to `'Next page'`. */
  nextPage: string
  /** Accessible name for each page button. Defaults to ``page => `Page ${page}` ``. */
  page: (page: number) => string
  /** Formatter for the optional `total` summary. Defaults to ``total => `${total} results` ``. */
  total: (total: number) => ReactNode
  /** Formatter for the compact page readout. Defaults to ``(page, pageCount) => `${page} / ${pageCount}` ``. */
  compact: (page: number, pageCount: number) => ReactNode
}

const DEFAULT_LABELS: PaginationLabels = {
  navigation: 'Pagination',
  previousPage: 'Previous page',
  nextPage: 'Next page',
  page: value => `Page ${value}`,
  total: count => `${count} results`,
  compact: (current, last) => `${current} / ${last}`,
}

export interface PaginationProps extends ComponentPropsWithoutRef<'nav'> {
  pageCount: number
  page?: number
  defaultPage?: number
  onPageChange?: (page: number) => void
  total?: number
  compact?: boolean
  /** Localized strings and formatters for navigation, controls, and counts. */
  labels?: Partial<PaginationLabels>
}

function pages(last: number, current: number) {
  if (last <= 7) return Array.from({ length: last }, (_, i) => i + 1)
  const start = Math.min(last - 3, Math.max(2, current - 1))
  return [1, start, start + 1, start + 2, last]
}
export function Pagination({
  pageCount,
  page,
  defaultPage = 1,
  onPageChange,
  total,
  compact = false,
  labels,
  className,
  ...props
}: PaginationProps) {
  const [local, setLocal] = useState(defaultPage)
  const last = Math.max(1, Math.trunc(pageCount) || 1)
  const current = Math.min(last, Math.max(1, Math.trunc(page ?? local) || 1))
  const visible = pages(last, current)
  const resolvedLabels: PaginationLabels = labels
    ? { ...DEFAULT_LABELS, ...labels }
    : DEFAULT_LABELS
  function choose(value: number) {
    if (value === current) return
    if (page === undefined) setLocal(value)
    onPageChange?.(value)
  }
  return (
    <nav
      aria-label={resolvedLabels.navigation}
      {...props}
      className={cx('dz-pagination', className)}
    >
      {total !== undefined && <span>{resolvedLabels.total(total)}</span>}
      <IconButton
        size="small"
        label={resolvedLabels.previousPage}
        disabled={current === 1}
        onClick={() => choose(current - 1)}
      >
        <SystemIcon name="chevronLeft" />
      </IconButton>
      {compact ? (
        <span aria-live="polite">{resolvedLabels.compact(current, last)}</span>
      ) : (
        visible.map((value, index) => (
          <span key={value}>
            {(visible[index - 1] ?? 0) < value - 1 && (
              <span aria-hidden>…</span>
            )}
            <Button
              size="small"
              aria-label={resolvedLabels.page(value)}
              aria-current={current === value ? 'page' : undefined}
              variant={current === value ? 'tinted' : 'plain'}
              tint={current === value ? 'primary' : 'neutral'}
              onClick={() => choose(value)}
            >
              {value}
            </Button>
          </span>
        ))
      )}
      <IconButton
        size="small"
        label={resolvedLabels.nextPage}
        disabled={current === last}
        onClick={() => choose(current + 1)}
      >
        <SystemIcon name="chevronRight" />
      </IconButton>
    </nav>
  )
}

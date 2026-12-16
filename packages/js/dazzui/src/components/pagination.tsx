import {
  ChevronLeft16Regular,
  ChevronRight12Regular,
} from '@fluentui/react-icons'
import { useState, type ComponentPropsWithoutRef } from 'react'
import { cx } from '../lib/cx'
import { Button } from './button'
import { IconButton } from './icon-button'

export interface PaginationProps extends ComponentPropsWithoutRef<'nav'> {
  pageCount: number
  page?: number
  defaultPage?: number
  onPageChange?: (page: number) => void
  total?: number
  compact?: boolean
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
  className,
  ...props
}: PaginationProps) {
  const [local, setLocal] = useState(defaultPage)
  const last = Math.max(1, Math.trunc(pageCount) || 1)
  const current = Math.min(last, Math.max(1, Math.trunc(page ?? local) || 1))
  const visible = pages(last, current)
  function choose(value: number) {
    if (value === current) return
    if (page === undefined) setLocal(value)
    onPageChange?.(value)
  }
  return (
    <nav
      aria-label="Pagination"
      {...props}
      className={cx('dz-pagination', className)}
    >
      {total !== undefined && <span>{total} results</span>}
      <IconButton
        size="small"
        label="Previous page"
        disabled={current === 1}
        onClick={() => choose(current - 1)}
      >
        <ChevronLeft16Regular />
      </IconButton>
      {compact ? (
        <span aria-live="polite">
          {current} / {last}
        </span>
      ) : (
        visible.map((value, index) => (
          <span key={value}>
            {(visible[index - 1] ?? 0) < value - 1 && (
              <span aria-hidden>…</span>
            )}
            <Button
              size="small"
              aria-label={'Page ' + value}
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
        label="Next page"
        disabled={current === last}
        onClick={() => choose(current + 1)}
      >
        <ChevronRight12Regular />
      </IconButton>
    </nav>
  )
}

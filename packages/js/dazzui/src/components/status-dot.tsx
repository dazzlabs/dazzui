import type { ReactNode } from 'react'
import { cx } from '../lib/cx'
export type StatusTone =
  | 'neutral'
  | 'primary'
  | 'success'
  | 'warning'
  | 'danger'
export interface StatusDotProps {
  status?: StatusTone
  busy?: boolean
  label?: string
  className?: string
}
export function StatusDot({
  status = 'neutral',
  busy,
  label,
  className,
}: StatusDotProps) {
  return (
    <span
      className={cx('dz-status-dot', className)}
      data-status={status}
      data-busy={busy || undefined}
      role={label ? 'img' : undefined}
      aria-label={label}
      aria-hidden={label ? undefined : true}
    />
  )
}
export interface IndicatorProps extends StatusDotProps {
  children: ReactNode
}
export function Indicator({ children, className, ...props }: IndicatorProps) {
  return (
    <span className={cx('dz-indicator', className)}>
      {children}
      <StatusDot {...props} />
    </span>
  )
}

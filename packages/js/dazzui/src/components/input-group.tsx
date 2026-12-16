import type { ComponentPropsWithoutRef } from 'react'
import { cx } from '../lib/cx'

/** Compose fields and actions of the same size on a common border. */
export function InputGroup({
  className,
  ...props
}: ComponentPropsWithoutRef<'div'>) {
  return (
    <div
      role="group"
      data-tint="primary"
      className={cx('dz-input-group', className)}
      {...props}
    />
  )
}

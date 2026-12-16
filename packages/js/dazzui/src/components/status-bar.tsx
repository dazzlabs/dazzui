import type { ComponentProps, ComponentPropsWithoutRef } from 'react'
import { cx } from '../lib/cx'
import { Progress } from './progress'

export interface StatusBarProps extends ComponentPropsWithoutRef<'div'> {
  interactive?: boolean
}
export function StatusBar({
  interactive,
  className,
  ...props
}: StatusBarProps) {
  return (
    <div
      role="group"
      data-interactive={interactive || undefined}
      className={cx('dz-status-bar', className)}
      {...props}
    />
  )
}

export interface StatusBarSectionProps extends ComponentPropsWithoutRef<'div'> {
  align?: 'start' | 'center' | 'end'
}
export function StatusBarSection({
  align = 'start',
  className,
  ...props
}: StatusBarSectionProps) {
  return (
    <div
      data-align={align}
      className={cx('dz-status-bar__section', className)}
      {...props}
    />
  )
}

export interface StatusBarItemProps extends ComponentProps<'button'> {
  /** Render a button even when the enclosing menu supplies its action. */
  interactive?: boolean
  dot?: 'success' | 'warning' | 'danger'
  /** Completion in percent. */
  progress?: number
}
export function StatusBarItem({
  interactive,
  dot,
  progress,
  children,
  className,
  onClick,
  ref,
  ...props
}: StatusBarItemProps) {
  const content = (
    <>
      {dot && <span aria-hidden data-dot={dot} />}
      <span className="dz-status-bar__label">{children}</span>
      {progress !== undefined && (
        <Progress
          size="small"
          value={progress}
          aria-label={
            typeof children === 'string' ? children : props['aria-label']
          }
        />
      )}
    </>
  )
  const classes = cx('dz-status-bar__item', className)
  if (interactive || onClick || props.disabled)
    return (
      <button
        type="button"
        ref={ref}
        className={classes}
        onClick={onClick}
        {...props}
      >
        {content}
      </button>
    )
  return (
    <span className={classes} {...props}>
      {content}
    </span>
  )
}
export function StatusBarSeparator() {
  return <span aria-hidden className="dz-status-bar__separator" />
}

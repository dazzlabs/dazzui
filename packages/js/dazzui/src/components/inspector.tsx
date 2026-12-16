import type { ComponentPropsWithoutRef, ReactNode } from 'react'
import { cx } from '../lib/cx'
import { Sidebar, type SidebarProps } from './sidebar'
import { Collapsible, type CollapsibleProps } from './collapsible'

export interface InspectorProps extends Omit<
  SidebarProps,
  'side' | 'collapsed' | 'collapsible' | 'onCollapse'
> {
  open: boolean
  onOpenChange: (open: boolean) => void
}

/** Mount beside the content under SidebarProvider. Keep the primary sidebar independent. */
export function Inspector({
  open,
  onOpenChange,
  children,
  className,
  ...props
}: InspectorProps) {
  return (
    <Sidebar
      role="complementary"
      aria-label="Inspector"
      resizeLabel="Resize inspector"
      resizable
      minWidth={200}
      {...props}
      side="right"
      collapsed={!open}
      onCollapse={() => onOpenChange(false)}
      inert={!open}
      className={cx('dz-inspector', className)}
    >
      <div className="dz-inspector__body">{children}</div>
    </Sidebar>
  )
}

export function InspectorHeader({
  className,
  ...props
}: ComponentPropsWithoutRef<'div'>) {
  return <div className={cx('dz-inspector__header', className)} {...props} />
}

export function InspectorSection({ className, ...props }: CollapsibleProps) {
  return (
    <Collapsible
      defaultOpen
      keepMounted
      className={cx('dz-inspector__section', className)}
      {...props}
    />
  )
}

export interface InspectorRowProps extends ComponentPropsWithoutRef<'div'> {
  label: ReactNode
  mixed?: boolean
}

export function InspectorRow({
  label,
  mixed = false,
  className,
  children,
  ...props
}: InspectorRowProps) {
  return (
    <div className={cx('dz-inspector__row', className)} {...props}>
      <span>{label}</span>
      {mixed ? <em>Mixed</em> : children}
    </div>
  )
}

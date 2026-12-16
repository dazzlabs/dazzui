import { ChevronDown12Regular } from '@fluentui/react-icons'
import type { ComponentPropsWithoutRef } from 'react'
import { cx } from '../lib/cx'
import { Button, type ButtonProps } from './button'
import { IconButton } from './icon-button'
import { Menu, type MenuItem } from './menu'

export interface ButtonGroupProps extends ComponentPropsWithoutRef<'div'> {
  orientation?: 'horizontal' | 'vertical'
}

/** Adjacent actions retain their own activation and focus targets. */
export function ButtonGroup({
  orientation = 'horizontal',
  className,
  ...props
}: ButtonGroupProps) {
  return (
    <div
      role="group"
      data-orientation={orientation}
      className={cx('dz-button-group', className)}
      {...props}
    />
  )
}

export interface SplitButtonProps extends Omit<
  ButtonProps,
  'fullWidth' | 'render'
> {
  items: MenuItem[]
  menuLabel?: string
}

/** Native button props, including type and onClick, address the primary action. */
export function SplitButton({
  items,
  menuLabel = 'More actions',
  variant = 'filled',
  tint = 'primary',
  size = 'medium',
  disabled,
  loading,
  ...props
}: SplitButtonProps) {
  return (
    <ButtonGroup className="dz-split-button">
      <Button
        {...props}
        variant={variant}
        tint={tint}
        size={size}
        disabled={disabled}
        loading={loading}
      />
      <Menu
        items={items}
        trigger={
          <IconButton
            label={menuLabel}
            variant={variant}
            tint={tint}
            size={size}
            disabled={disabled || loading || !items.length}
          >
            <ChevronDown12Regular />
          </IconButton>
        }
      />
    </ButtonGroup>
  )
}

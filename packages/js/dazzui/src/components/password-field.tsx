import { useState } from 'react'
import { cx } from '../lib/cx'
import { usePasswordVisibility } from '../lib/password'
import { Icon, useIcon } from './icon'
import { IconButton } from './icon-button'
import { TextField, type TextFieldProps } from './text-field'

export interface PasswordFieldProps extends Omit<
  Extract<TextFieldProps, { multiline?: false }>,
  'type' | 'multiline' | 'trailing' | 'children'
> {
  visible?: boolean
  defaultVisible?: boolean
  onVisibleChange?: (visible: boolean) => void
  showLabel?: string
  hideLabel?: string
  /** Set to false to suppress the keyboard hint. */
  capsLockLabel?: string | false
}

export function PasswordField({
  visible,
  defaultVisible = false,
  onVisibleChange,
  showLabel = 'Show password',
  hideLabel = 'Hide password',
  capsLockLabel = 'Caps Lock',
  autoComplete = 'current-password',
  disabled,
  onKeyDown,
  onKeyUp,
  onBlur,
  className,
  ...props
}: PasswordFieldProps) {
  const { shown, toggle, iconName } = usePasswordVisibility(
    visible,
    defaultVisible,
    onVisibleChange
  )
  const glyph = useIcon(iconName)
  const [caps, setCaps] = useState(false)
  return (
    <TextField
      {...props}
      type={shown ? 'text' : 'password'}
      autoComplete={autoComplete}
      disabled={disabled}
      className={cx('dz-password-field', className)}
      onKeyDown={e => {
        setCaps(e.getModifierState('CapsLock'))
        onKeyDown?.(e)
      }}
      onKeyUp={e => {
        setCaps(e.getModifierState('CapsLock'))
        onKeyUp?.(e)
      }}
      onBlur={e => {
        setCaps(false)
        onBlur?.(e)
      }}
      trailing={
        <>
          {capsLockLabel && caps && !disabled && (
            <span role="status" className="dz-password-field__caps">
              {capsLockLabel}
            </span>
          )}
          <IconButton
            variant="plain"
            size="small"
            label={shown ? hideLabel : showLabel}
            disabled={disabled}
            onMouseDown={e => e.preventDefault()}
            onClick={toggle}
          >
            <Icon icon={glyph} />
          </IconButton>
        </>
      }
    />
  )
}

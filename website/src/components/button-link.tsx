import {
  Button,
  type ButtonSize,
  type ButtonVariant,
  type Tint,
} from '@dazzlabs/dazzui'
import type { ComponentProps } from 'react'

export interface ButtonLinkOptions {
  variant?: ButtonVariant
  size?: ButtonSize
  tint?: Tint
  fullWidth?: boolean
  className?: string
}

export function ButtonLink({
  variant = 'recessed',
  size = 'medium',
  tint = 'primary',
  fullWidth = false,
  className,
  children,
  ...props
}: ButtonLinkOptions & Omit<ComponentProps<'a'>, keyof ButtonLinkOptions>) {
  return (
    <Button
      variant={variant}
      size={size}
      tint={tint}
      fullWidth={fullWidth}
      className={className}
      render={<a {...props} />}
    >
      {children}
    </Button>
  )
}

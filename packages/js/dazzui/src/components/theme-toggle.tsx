import { type MouseEvent, type ReactNode, useEffect, useState } from 'react'

import { cx } from '../lib/cx'
import { SystemIcon } from './icon'
import { IconButton, type IconButtonProps } from './icon-button'
import { useTheme } from './theme-provider'

export interface ThemeToggleProps extends Omit<
  IconButtonProps,
  'label' | 'children'
> {
  /** Accessible name and tooltip label. Defaults to `'Toggle theme'`. */
  label?: string
  /** Icon shown while in light appearance (clicking switches to dark). Defaults to the `moon` system icon. */
  lightIcon?: ReactNode
  /** Icon shown while in dark appearance (clicking switches to light). Defaults to the `sun` system icon. */
  darkIcon?: ReactNode
}

/**
 * SSR-safe light/dark toggle backed by `useTheme`.
 *
 * Both icons stay in the DOM and swap via CSS (`[data-theme$='-dark']` before
 * hydration, then `data-appearance` from `useTheme()` after mount), so server
 * markup and hydrated client markup match without flashing the wrong glyph.
 */
export function ThemeToggle({
  label = 'Toggle theme',
  lightIcon,
  darkIcon,
  className,
  onClick,
  ...props
}: ThemeToggleProps) {
  const { appearance, setMode } = useTheme()
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
  }, [])

  function handleClick(event: MouseEvent<HTMLButtonElement>) {
    onClick?.(event)
    if (event.defaultPrevented) return
    setMode(appearance === 'dark' ? 'light' : 'dark')
  }

  return (
    <IconButton
      label={label}
      data-appearance={mounted ? appearance : undefined}
      className={cx('dz-theme-toggle', className)}
      onClick={handleClick}
      {...props}
    >
      <span
        aria-hidden
        className="dz-theme-toggle__icon dz-theme-toggle__icon--light"
      >
        {lightIcon ?? <SystemIcon name="moon" />}
      </span>
      <span
        aria-hidden
        className="dz-theme-toggle__icon dz-theme-toggle__icon--dark"
      >
        {darkIcon ?? <SystemIcon name="sun" />}
      </span>
    </IconButton>
  )
}

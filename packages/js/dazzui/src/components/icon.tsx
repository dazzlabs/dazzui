import {
  createContext,
  useContext,
  useMemo,
  type ComponentType,
  type ReactNode,
  type SVGAttributes,
} from 'react'

import { cx } from '../lib/cx'
import {
  DEFAULT_ICONS,
  type IconGlyph,
  type IconGlyphProps,
  type SystemIconName,
  type SystemIcons,
} from '../lib/default-icons'

export {
  DEFAULT_ICONS,
  type IconGlyph,
  type IconGlyphProps,
  type SystemIconName,
  type SystemIcons,
}

const IconContext = createContext<SystemIcons>(DEFAULT_ICONS)

export interface IconProviderProps {
  /** Override all or any subset of DazzUI's built-in chrome icons. */
  icons?: Partial<SystemIcons>
  children: ReactNode
}

/**
 * Supply host-chosen glyphs for DazzUI's built-in chrome icons (chevrons,
 * checkmarks, dismiss buttons, search, eye, status glyphs, etc.).
 *
 * Nested providers merge with their parent, so an app can install Lucide,
 * Phosphor, or Fluent globally and still swap an individual glyph locally.
 */
export function IconProvider({ icons, children }: IconProviderProps) {
  const parent = useContext(IconContext)
  const merged = useMemo<SystemIcons>(
    () => (icons ? { ...parent, ...icons } : parent),
    [parent, icons]
  )
  return <IconContext.Provider value={merged}>{children}</IconContext.Provider>
}

/** Read the full resolved table of built-in chrome icons in the current scope. */
export function useIcons(): SystemIcons {
  return useContext(IconContext)
}

/** Read one built-in chrome icon glyph from the nearest `IconProvider`. */
export function useIcon(name: SystemIconName): IconGlyph {
  return useContext(IconContext)[name]
}

export interface IconProps extends Omit<
  SVGAttributes<SVGElement>,
  'width' | 'height'
> {
  icon: IconGlyph
  /** Rendered edge length. Defaults to the enclosing component's size or the theme's medium icon. */
  size?: number | string
}

/** Draws a glyph at a given size, inheriting the surrounding text color. */
export function Icon({
  icon: Glyph,
  size = 'var(--dz-icon-size, var(--icon-medium))',
  className,
  style,
  ...props
}: IconProps) {
  const Component = Glyph as ComponentType<SVGAttributes<SVGElement>>
  return (
    <Component
      aria-hidden
      focusable="false"
      {...props}
      className={cx('dz-icon', className)}
      style={{ width: size, height: size, ...style }}
    />
  )
}

export interface SystemIconProps extends Omit<IconProps, 'icon'> {
  name: SystemIconName
}

/**
 * Renders one of DazzUI's semantic chrome icons from the nearest `IconProvider`.
 * When `size` is omitted, sizing is left to the enclosing component slot's CSS.
 */
export function SystemIcon({
  name,
  size,
  className,
  ...props
}: SystemIconProps) {
  const Glyph = useIcon(name)
  if (size !== undefined) {
    return <Icon icon={Glyph} size={size} className={className} {...props} />
  }
  const Component = Glyph as ComponentType<SVGAttributes<SVGElement>>
  return (
    <Component
      aria-hidden
      focusable="false"
      {...props}
      className={cx('dz-icon', className)}
    />
  )
}

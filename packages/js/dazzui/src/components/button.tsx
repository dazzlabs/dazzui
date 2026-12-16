import { Button as BaseButton } from '@base-ui/react/button'
import { Spinner } from './spinner'
import { useRender } from '@base-ui/react/use-render'
import {
  Children,
  type ComponentProps,
  isValidElement,
  type ReactNode,
} from 'react'

import { cx } from '../lib/cx'
import { Icon } from './icon'
import type { Tint } from '../lib/tint'

export type ButtonSize = 'small' | 'medium' | 'large'

/**
 * The `control.color.*` recipes, which is the whole set: `recessed` is the
 * workaday grey chip and the default, `filled` the one action a view points
 * at, `normal` the raised white neighbour, `tinted` a quiet accent chip,
 * `outlined` its drawn twin, and `plain` text alone.
 */
export type ButtonVariant =
  | 'recessed'
  | 'normal'
  | 'filled'
  | 'tinted'
  | 'outlined'
  | 'plain'

export interface ButtonProps extends ComponentProps<'button'> {
  size?: ButtonSize
  variant?: ButtonVariant
  /**
   * Which ramp the recipe resolves against. The neutral recipes —
   * `recessed` and `normal` — read the theme's surface and ink roles rather
   * than a ramp, so it does nothing to them.
   */
  tint?: Tint
  fullWidth?: boolean
  loading?: boolean
  /** Keep a disabled native button in the tab order for explanatory hints. */
  focusableWhenDisabled?: boolean
  /** Trailing hint — the key that also triggers this action. */
  shortcut?: ReactNode
  /** Render as another element — an `<a>` or router `<Link>` where the button navigates. */
  render?: useRender.RenderProp
}

/** Whether a child is a glyph: the kit's `Icon`, or a bare `<svg>`. */
const isGlyph = (node: ReactNode) =>
  isValidElement(node) && (node.type === Icon || node.type === 'svg')

/**
 * Which end of the label a glyph sits at, if either. A glyph carries its own
 * whitespace inside its frame, so the end it sits at reads wider than the
 * bare-text end at the same padding; the stylesheet takes that back.
 */
function glyphEnds(children: ReactNode) {
  const nodes = Children.toArray(children)
  if (nodes.length < 2) return undefined
  const leading = isGlyph(nodes[0])
  const trailing = isGlyph(nodes[nodes.length - 1])
  if (leading && trailing) return 'both'
  if (leading) return 'leading'
  if (trailing) return 'trailing'
  return undefined
}

export function Button({
  size = 'medium',
  variant = 'recessed',
  tint = 'primary',
  fullWidth = false,
  loading = false,
  focusableWhenDisabled = false,
  disabled,
  shortcut,
  render,
  ref,
  className,
  children,
  type,
  ...props
}: ButtonProps) {
  const resolvedChildren =
    children ??
    (isValidElement<{ children?: ReactNode }>(render)
      ? render.props.children
      : undefined)
  const content = shortcut ? (
    <>
      {children}
      <span className="dz-button__shortcut">{shortcut}</span>
    </>
  ) : (
    children
  )

  const blocked = loading || disabled
  return useRender({
    render: render ?? (
      <BaseButton focusableWhenDisabled={focusableWhenDisabled} />
    ),
    ref,
    defaultTagName: 'button',
    props: {
      type: render ? type : (type ?? 'button'),
      'data-control': '',
      'data-full-width': fullWidth,
      'data-icon': glyphEnds(resolvedChildren),
      'data-size': size,
      'data-tint': tint,
      'data-variant': variant,
      className: cx('dz-button', className),
      ...(content !== undefined ? { children: content } : {}),
      ...props,
      disabled: blocked,
      ...(loading && {
        'aria-busy': true,
        'data-loading': '',
        children: (
          <>
            {content ?? resolvedChildren}
            <Spinner size="small" tint={tint} aria-hidden />
          </>
        ),
      }),
      ...(render &&
        blocked && {
          'aria-disabled': true,
          tabIndex: focusableWhenDisabled ? 0 : -1,
          onClick: (event: React.MouseEvent) => event.preventDefault(),
        }),
    },
  })
}

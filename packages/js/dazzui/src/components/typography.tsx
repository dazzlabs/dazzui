import type { ComponentPropsWithoutRef } from 'react'
import { cx } from '../lib/cx'

export interface TextProps extends ComponentPropsWithoutRef<'span'> {
  size?: 'small' | 'medium' | 'large'
  tone?: 'default' | 'secondary' | 'muted' | 'danger'
  truncate?: boolean
  lineClamp?: number
  tabularNums?: boolean
}
export interface HeadingProps extends TextProps {
  level?: 1 | 2 | 3 | 4 | 5 | 6
}

function typeProps(
  {
    size = 'medium',
    tone = 'default',
    truncate,
    lineClamp,
    tabularNums,
    className,
    style,
    ...props
  }: TextProps,
  heading: boolean
) {
  const lines = truncate ? 1 : lineClamp && Math.max(1, Math.floor(lineClamp))
  return {
    ...props,
    className: cx('dz-typography', className),
    'data-face': (heading ? 'headline-' : 'body-') + size,
    'data-tone': tone,
    'data-tabular': tabularNums || undefined,
    'data-truncate': lines === 1 || undefined,
    'data-clamp': (lines && lines > 1) || undefined,
    style: { ...style, WebkitLineClamp: lines },
  }
}
export function Text(props: TextProps) {
  return <span {...typeProps(props, false)} />
}
export function Heading({ level = 2, ...props }: HeadingProps) {
  const Tag = `h${level}` as const
  return <Tag {...typeProps(props, true)} />
}

import { ChevronLeft16Regular } from '@fluentui/react-icons'
import {
  type ComponentPropsWithoutRef,
  type CSSProperties,
  type ReactNode,
  useLayoutEffect,
  useRef,
  useState,
} from 'react'

import { cx } from '../lib/cx'
import type { Tint } from '../lib/tint'
import { Divider, type DividerProps } from './divider'
import { SectionLabel } from './section-label'
import { Tooltip } from './tooltip'

export interface PreferencesProps extends ComponentPropsWithoutRef<'div'> {}

/**
 * The settings column, and the root the rest of this file sits in.
 *
 * It owns the two things no group or section can: the run between groups,
 * which is the widest step of the spacing ladder this column climbs, and the
 * width. The column is capped rather than filling its pane — a row puts its
 * label on one edge and its control on the other, and past `preferences.width`
 * the two stop reading as one line.
 */
export function Preferences({ className, ...props }: PreferencesProps) {
  return <div className={cx('dz-preferences', className)} {...props} />
}

export type PreferenceSectionVariant = 'plain' | 'card'

export interface PreferenceSectionProps extends Omit<
  ComponentPropsWithoutRef<'div'>,
  'title'
> {
  /** The heading over the rows. Omit for an unlabelled run. */
  label?: ReactNode
  /** A control on the heading line, pushed to the trailing edge. */
  action?: ReactNode
  /** A muted note under the rows, for what the section cannot fit. */
  footer?: ReactNode
  /** `'card'` wraps the rows in a bordered inset surface, suited for dialogs. */
  variant?: PreferenceSectionVariant
}

/** A labelled run of preference rows. */
export function PreferenceSection({
  label,
  action,
  footer,
  variant = 'plain',
  className,
  children,
  ...props
}: PreferenceSectionProps) {
  return (
    <div
      data-variant={variant === 'card' ? 'card' : undefined}
      className={cx('dz-preference-section', className)}
      {...props}
    >
      {label || action ? (
        <div className="dz-preference-section__heading">
          {label ? <SectionLabel>{label}</SectionLabel> : <span />}
          {action ? (
            <span className="dz-preference__heading-action">{action}</span>
          ) : null}
        </div>
      ) : null}
      <div className="dz-preference-section__rows">{children}</div>
      {footer ? (
        <span className="dz-preference-section__footer">{footer}</span>
      ) : null}
    </div>
  )
}

export interface PreferenceDividerProps extends DividerProps {}

/** A hairline rule separating preference sections or groups. */
export function PreferenceDivider(props: PreferenceDividerProps) {
  return <Divider {...props} />
}

export interface PreferenceBackButtonProps extends ComponentPropsWithoutRef<'button'> {
  /** The page name it returns to (e.g. `"General"`). */
  children: ReactNode
}

/** The way back out of a pushed preference sub-page. */
export function PreferenceBackButton({
  className,
  children,
  type = 'button',
  ...props
}: PreferenceBackButtonProps) {
  return (
    <button
      type={type}
      className={cx('dz-preference-back', className)}
      {...props}
    >
      <ChevronLeft16Regular
        aria-hidden
        className="dz-preference-back__chevron"
      />
      <span>{children}</span>
    </button>
  )
}

export interface PreferenceGroupProps extends Omit<
  ComponentPropsWithoutRef<'div'>,
  'title'
> {
  title: ReactNode
  /** The line under the title, for what the group is for. */
  description?: ReactNode
  action?: ReactNode
}

/**
 * A titled run of sections, for a page whose sections come in bunches.
 *
 * Sections stay one size everywhere; the level above them is a title that
 * outranks them, not a section shrunk to fit underneath one. A heading then
 * means the same thing wherever it is met.
 */
export function PreferenceGroup({
  title,
  description,
  action,
  className,
  children,
  ...props
}: PreferenceGroupProps) {
  return (
    <div className={cx('dz-preference-group', className)} {...props}>
      <div className="dz-preference-group__heading">
        <div className="dz-preference-group__titles">
          <span className="dz-preference-group__title">{title}</span>
          {description ? (
            <span className="dz-preference-group__description">
              {description}
            </span>
          ) : null}
        </div>
        {action ? (
          <span className="dz-preference__heading-action">{action}</span>
        ) : null}
      </div>
      <div className="dz-preference-group__sections">{children}</div>
    </div>
  )
}

export type PreferenceRowAlign = 'center' | 'top'

export interface PreferenceRowProps extends Omit<
  ComponentPropsWithoutRef<'div'>,
  'title' | 'onClick'
> {
  title: ReactNode
  /** The second line, for what the title cannot say in three words. */
  subtitle?: ReactNode
  /** A glyph or avatar before the title, for rows that name a thing. */
  icon?: ReactNode
  /** Vertical alignment of the leading, text, and trailing columns. */
  align?: PreferenceRowAlign
  /** Renders the row as an interactive link with a trailing disclosure chevron. */
  href?: string
  /** Link target when `href` is set. */
  target?: string
  /** Link rel when `href` is set. */
  rel?: string
  /**
   * Makes the row open something. It becomes a button and grows the hover wash
   * that says so; rows that only carry a control leave this off and stay inert.
   */
  onOpen?: () => void
  tint?: Tint
}

/** One preference row: title and optional subtitle left, control right. */
export function PreferenceRow({
  title,
  subtitle,
  icon,
  align = 'center',
  href,
  target,
  rel,
  onOpen,
  tint = 'neutral',
  className,
  children,
  ...props
}: PreferenceRowProps) {
  const interactive = Boolean(onOpen || href)
  const body = (
    <>
      {icon ? <span className="dz-preference-row__icon">{icon}</span> : null}
      <div className="dz-preference-row__text">
        <span className="dz-preference-row__title">{title}</span>
        {subtitle ? (
          <span className="dz-preference-row__subtitle">{subtitle}</span>
        ) : null}
      </div>
      {children || interactive ? (
        <div className="dz-preference-row__trailing">
          {children}
          {interactive ? <span aria-hidden>›</span> : null}
        </div>
      ) : null}
    </>
  )

  if (href) {
    return (
      <a
        href={href}
        target={target}
        rel={rel}
        data-align={align === 'top' ? 'top' : undefined}
        data-interactive="true"
        data-tint={tint}
        className={cx('dz-preference-row', className)}
        onClick={onOpen}
      >
        {body}
      </a>
    )
  }

  if (onOpen) {
    return (
      <button
        type="button"
        data-align={align === 'top' ? 'top' : undefined}
        data-interactive="true"
        data-tint={tint}
        className={cx('dz-preference-row', className)}
        onClick={onOpen}
      >
        {body}
      </button>
    )
  }

  return (
    <div
      data-align={align === 'top' ? 'top' : undefined}
      data-interactive="false"
      data-tint={tint}
      className={cx('dz-preference-row', className)}
      {...props}
    >
      {body}
    </div>
  )
}

export interface PreferenceThemeOption<T extends string = string> {
  value: T
  /** The theme's name, in the tooltip and to a screen reader. */
  label: string
  /**
   * The `data-theme` the swatch is drawn in; `value` when left out. An empty
   * string is the theme `:root` holds, which has no selector of its own.
   */
  theme?: string
}

export interface PreferenceThemeSwatchesProps<
  T extends string = string,
> extends Omit<
  ComponentPropsWithoutRef<'div'>,
  'defaultValue' | 'onChange' | 'children'
> {
  options: readonly PreferenceThemeOption<T>[]
  value?: T
  defaultValue?: T
  onValueChange?: (value: T) => void
}

/**
 * The theme, as a row's control: a run of swatches at the trailing edge of a
 * `PreferenceRow`, each a window in miniature drawn in that theme's own
 * colours — its column, its paper, a line of its ink and its accent. The
 * name is the tooltip's, so a row of six stays the width of a control.
 *
 * A swatch takes its theme by nesting that theme's `data-theme`, which is
 * all a token sheet selects on. The one theme that cannot be asked for that
 * way is the one `:root` holds; its values are read once, off the document
 * with its own theme taken off, and laid on the swatch directly.
 */
export function PreferenceThemeSwatches<T extends string = string>({
  options,
  value,
  defaultValue,
  onValueChange,
  className,
  ...props
}: PreferenceThemeSwatchesProps<T>) {
  const [own, setOwn] = useState(defaultValue)
  const current = value ?? own
  const run = useRef<HTMLDivElement>(null)
  useLayoutEffect(() => {
    const list = run.current!
    const container = list.parentElement!
    const buttons = Array.from(list.querySelectorAll('[role="radio"]'))
    // Observe the available width independently of the capped run, so it
    // can expand again on resize. Mixed-size previews keep natural wrapping.
    function balance() {
      const width = container.getBoundingClientRect().width
      const size = buttons[0]?.getBoundingClientRect().width
      const gap = parseFloat(getComputedStyle(list).columnGap)
      let limit = ''
      if (
        size &&
        buttons.every(b => b.getBoundingClientRect().width === size)
      ) {
        const capacity = Math.max(1, Math.floor((width + gap) / (size + gap)))
        const rows = Math.ceil(buttons.length / capacity)
        if (rows > 1) {
          const columns = Math.ceil(buttons.length / rows)
          limit = (size + gap) * columns - gap + 'px'
        }
      }
      list.style.maxWidth = limit
    }
    balance()
    const observer = new ResizeObserver(balance)
    observer.observe(container)
    buttons.forEach(button => observer.observe(button))
    return () => observer.disconnect()
  }, [options])
  return (
    <div
      role="radiogroup"
      className={cx('dz-preference-themes', className)}
      {...props}
    >
      <div ref={run} className="dz-preference-themes__options">
        {options.map(option => {
          const theme = option.theme ?? option.value
          const atRoot = theme === ''
          return (
            <Tooltip key={option.value} label={option.label}>
              <button
                type="button"
                role="radio"
                aria-checked={option.value === current}
                aria-label={option.label}
                className="dz-preference-themes__swatch"
                onClick={() => {
                  setOwn(option.value)
                  onValueChange?.(option.value)
                }}
              >
                <span
                  className="dz-preference-themes__window"
                  data-theme={atRoot ? undefined : theme}
                  style={atRoot ? readRootTheme() : undefined}
                  aria-hidden
                >
                  <span className="dz-preference-themes__column" />
                  <span className="dz-preference-themes__paper">
                    <span className="dz-preference-themes__ink" />
                    <span className="dz-preference-themes__accent" />
                  </span>
                </span>
              </button>
            </Tooltip>
          )
        })}
      </div>
    </div>
  )
}

/** What a swatch draws with. */
const DRAWN = [
  '--color-surface',
  '--color-surface-column',
  '--color-border-strong',
  '--color-content',
  '--color-primary-500',
] as const

let rootTheme: CSSProperties | undefined

/** The values `:root` holds under no `data-theme`, read once. */
function readRootTheme(): CSSProperties {
  if (rootTheme) return rootTheme
  const root = document.documentElement
  const applied = root.getAttribute('data-theme')
  root.removeAttribute('data-theme')
  const computed = getComputedStyle(root)
  rootTheme = Object.fromEntries(
    DRAWN.map(name => [name, computed.getPropertyValue(name)])
  ) as CSSProperties
  if (applied !== null) root.setAttribute('data-theme', applied)
  return rootTheme
}

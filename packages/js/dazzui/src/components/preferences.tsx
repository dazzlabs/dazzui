import { SystemIcon } from './icon'
import {
  type ComponentPropsWithoutRef,
  type ReactNode,
  useLayoutEffect,
  useRef,
  useState,
} from 'react'

import { cx } from '../lib/cx'
import { DEFAULT_THEME, isThemeFamily, resolveThemeName } from '../lib/theme'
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

export type PreferenceSectionVariant = 'auto' | 'plain' | 'grouped'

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
  /** Both auto and grouped join rows with inset separators. */
  variant?: PreferenceSectionVariant
}

/** A labelled run of preference rows. */
export function PreferenceSection({
  label,
  action,
  footer,
  variant = 'auto',
  className,
  children,
  ...props
}: PreferenceSectionProps) {
  return (
    <div
      data-variant={variant}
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
      <SystemIcon
        name="chevronLeft"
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

export type PreferenceRowLayout = 'auto' | 'row' | 'stack'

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
  /**
   * Controls how trailing form controls arrange relative to the text block:
   * `'auto'` (default) keeps them inline and stacks wide form controls below
   * the text inside narrow sections, `'row'` always stays horizontal, and
   * `'stack'` always places the trailing slot below the text.
   */
  layout?: PreferenceRowLayout
  /** Allows long or localized titles to wrap onto multiple lines instead of ellipsizing. */
  wrapTitle?: boolean
  /** Renders the row as an interactive link with a trailing disclosure chevron. */
  href?: string
  /** Link target when `href` is set. */
  target?: string
  /** Link rel when `href` is set. */
  rel?: string
  /**
   * Makes the row open something. A dedicated primary `<button>` / `<a>`
   * trigger handles the row action while keeping trailing interactive controls
   * (`Switch`, `IconButton`, etc.) as valid siblings with zero nested buttons.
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
  layout = 'auto',
  wrapTitle = false,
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
  const lead = (
    <>
      {icon ? <span className="dz-preference-row__icon">{icon}</span> : null}
      <div className="dz-preference-row__text">
        <span className="dz-preference-row__title">{title}</span>
        {subtitle ? (
          <span className="dz-preference-row__subtitle">{subtitle}</span>
        ) : null}
      </div>
    </>
  )

  return (
    <div
      data-align={align === 'top' ? 'top' : undefined}
      data-layout={layout === 'auto' ? undefined : layout}
      data-wrap-title={wrapTitle ? 'true' : undefined}
      data-interactive={interactive ? 'true' : 'false'}
      data-tint={tint}
      className={cx('dz-preference-row', className)}
      {...props}
    >
      {href ? (
        <a
          href={href}
          target={target}
          rel={rel}
          className="dz-preference-row__action"
          onClick={onOpen}
        >
          {lead}
        </a>
      ) : onOpen ? (
        <button
          type="button"
          className="dz-preference-row__action"
          onClick={onOpen}
        >
          {lead}
        </button>
      ) : (
        lead
      )}
      {children || interactive ? (
        <div className="dz-preference-row__trailing">
          {children}
          {interactive ? (
            <span className="dz-preference-row__chevron" aria-hidden>
              ›
            </span>
          ) : null}
        </div>
      ) : null}
    </div>
  )
}

export interface PreferenceThemeOption<T extends string = string> {
  value: T
  /** The theme's name, in the tooltip and to a screen reader. */
  label: string
  /**
   * The theme family or concrete `data-theme` the swatch is drawn in; `value`
   * when left out. A family name (such as `'lime'` or `'cobalt'`) adapts to
   * the surrounding light/dark theme; a concrete theme name (`'nocturne-dark'`)
   * or empty string (`:root`) stays pinned.
   */
  theme?: string
}

function readHostDark(element: Element | null): boolean {
  const themed = element?.closest('[data-theme]')
  const name = themed?.getAttribute('data-theme')
  if (name) {
    if (name.endsWith('-dark')) return true
    if (name.endsWith('-light')) return false
  }
  if (element && typeof getComputedStyle === 'function') {
    return getComputedStyle(element).colorScheme === 'dark'
  }
  return false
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
  const rootRef = useRef<HTMLDivElement>(null)
  const run = useRef<HTMLDivElement>(null)
  const [hostDark, setHostDark] = useState(() =>
    typeof document !== 'undefined'
      ? readHostDark(document.documentElement)
      : false
  )
  useLayoutEffect(() => {
    const root = rootRef.current
    if (!root) return
    const sync = () => setHostDark(readHostDark(root))
    sync()
    const observer = new MutationObserver(sync)
    for (let node: Element | null = root; node; node = node.parentElement) {
      observer.observe(node, {
        attributes: true,
        attributeFilter: ['data-theme'],
      })
    }
    return () => observer.disconnect()
  }, [])
  useLayoutEffect(() => {
    const list = run.current
    const container = list?.parentElement
    if (!list || !container) return
    const buttons = Array.from(list.querySelectorAll('[role="radio"]'))
    let lastLimit = list.style.maxWidth
    let lastWidth = -1
    let lastSize = -1
    // Observe the available width independently of the capped run, so it
    // can expand again on resize. Mixed-size previews keep natural wrapping.
    function balance() {
      const width = container!.getBoundingClientRect().width
      const size = buttons[0]?.getBoundingClientRect().width ?? 0
      if (width === lastWidth && size === lastSize) return
      lastWidth = width
      lastSize = size
      const gap = parseFloat(getComputedStyle(list!).columnGap)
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
      if (limit !== lastLimit) {
        lastLimit = limit
        list!.style.maxWidth = limit
      }
    }
    balance()
    const observer = new ResizeObserver(balance)
    observer.observe(container)
    buttons.forEach(button => observer.observe(button))
    return () => observer.disconnect()
  }, [options])
  return (
    <div
      ref={rootRef}
      role="radiogroup"
      className={cx('dz-preference-themes', className)}
      {...props}
    >
      <div ref={run} className="dz-preference-themes__options">
        {options.map(option => {
          const raw = option.theme ?? option.value
          const family = isThemeFamily(raw)
          const resolved = family
            ? resolveThemeName(raw, hostDark ? 'dark' : 'light')
            : raw
          const atRoot = raw === '' || (family && resolved === DEFAULT_THEME)
          const dataTheme = atRoot ? '' : resolved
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
                  data-theme={dataTheme}
                  data-theme-preview={atRoot ? '' : undefined}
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

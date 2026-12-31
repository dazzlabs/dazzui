import { useRender } from '@base-ui/react/use-render'
import {
  type ComponentPropsWithoutRef,
  type CSSProperties,
  createContext,
  type KeyboardEvent as ReactKeyboardEvent,
  type PointerEvent as ReactPointerEvent,
  type ReactElement,
  type ReactNode,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
} from 'react'

import {
  SPLITTER_KEY_COARSE_STEP,
  SPLITTER_KEY_STEP,
} from '../generated/runtime'
import { cx } from '../lib/cx'
import type { Tint } from '../lib/tint'
import { Divider, type DividerProps } from './divider'
import { Icon, useIcon } from './icon'
import { IconButton, type IconButtonProps } from './icon-button'
import { SectionLabel } from './section-label'
import { Skeleton } from './skeleton'
import { TextField, type TextFieldProps } from './text-field'
import { Tooltip, TooltipProvider } from './tooltip'

/*
 * The sidebar, after shadcn's: one column and the parts it is built from,
 * rather than a component per place a column can stand. A second navigation
 * column is a second `Sidebar` with `collapsible="none"` (or a narrower
 * `width`); the information column on the far edge is a `Sidebar` with
 * `side="right"`. What differs between them is what is put inside, not the
 * column.
 *
 * The mobile `Sheet` is omitted because this is a desktop kit.
 */

/** ⌘B, as every editor with a sidebar has it. */
const KEYBOARD_SHORTCUT = 'b'

export type SidebarSide = 'left' | 'right'

export type SidebarVariant = 'sidebar' | 'floating' | 'inset' | 'plain'

function collapseQuery(breakpoint: number | string | undefined): string | null {
  if (breakpoint === undefined) return null
  if (typeof breakpoint === 'number') {
    return breakpoint > 0 ? `(width < ${breakpoint}px)` : null
  }
  const trimmed = breakpoint.trim()
  return trimmed ? `(width < ${trimmed})` : null
}

export type SidebarCollapsible = 'offcanvas' | 'icon' | 'none'

/** How tightly the column packs its rows. */
export type SidebarDensity = 'default' | 'comfortable'

interface SidebarContextValue {
  state: 'expanded' | 'collapsed'
  open: boolean
  setOpen: (open: boolean) => void
  toggleSidebar: () => void
}

const SidebarContext = createContext<SidebarContextValue | null>(null)
const SidebarResizeContext = createContext<
  ((resizing: boolean) => void) | null
>(null)

export function useSidebar(): SidebarContextValue {
  const context = useContext(SidebarContext)
  if (!context) {
    throw new Error('useSidebar must be used within a SidebarProvider.')
  }
  return context
}

export interface SidebarProviderProps extends ComponentPropsWithoutRef<'div'> {
  defaultOpen?: boolean
  /** Controlled: whether the collapsible sidebar inside is open. */
  open?: boolean
  onOpenChange?: (open: boolean) => void
  /**
   * Optional viewport breakpoint (number in px or CSS length such as `'48rem'`)
   * below which the sidebar automatically collapses and above which it expands.
   */
  collapseBelow?: number | string
}

/**
 * The window. It holds whether the sidebar is open, binds ⌘B to it, and is
 * the flex row every column and the inset sit in — which is also where the
 * column widths are declared, so a nested sidebar can re-point one.
 */
export function SidebarProvider({
  defaultOpen = true,
  open: openProp,
  onOpenChange,
  collapseBelow,
  className,
  children,
  ...props
}: SidebarProviderProps) {
  const [ownOpen, setOwnOpen] = useState(defaultOpen)
  const [resizing, setResizing] = useState(false)
  const wrapperRef = useRef<HTMLDivElement>(null)
  const open = openProp ?? ownOpen

  const setOpen = useCallback(
    (next: boolean) => {
      if (openProp === undefined) setOwnOpen(next)
      onOpenChange?.(next)
    },
    [openProp, onOpenChange]
  )

  const setOpenRef = useRef(setOpen)
  setOpenRef.current = setOpen

  useEffect(() => {
    const query = collapseQuery(collapseBelow)
    if (
      !query ||
      typeof window === 'undefined' ||
      typeof window.matchMedia !== 'function'
    ) {
      return
    }
    const media = window.matchMedia(query)
    if (media.matches) setOpenRef.current(false)
    const onChange = (event: MediaQueryListEvent) => {
      setOpenRef.current(!event.matches)
    }
    media.addEventListener('change', onChange)
    return () => media.removeEventListener('change', onChange)
  }, [collapseBelow])

  const toggleSidebar = useCallback(() => setOpen(!open), [open, setOpen])

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (!wrapperRef.current?.isConnected) return
      if (event.defaultPrevented || event.altKey || event.shiftKey) return
      if (event.key.toLowerCase() !== KEYBOARD_SHORTCUT) return
      if (!event.metaKey && !event.ctrlKey) return
      event.preventDefault()
      toggleSidebar()
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [toggleSidebar])

  const value = useMemo<SidebarContextValue>(
    () => ({
      state: open ? 'expanded' : 'collapsed',
      open,
      setOpen,
      toggleSidebar,
    }),
    [open, setOpen, toggleSidebar]
  )

  return (
    <SidebarContext.Provider value={value}>
      <SidebarResizeContext.Provider value={setResizing}>
        {/* One delay for every tooltip in the window, so moving down a column
            of icons opens each one at once after the first. */}
        <TooltipProvider delay={0}>
          <div
            ref={wrapperRef}
            data-resizing={resizing || undefined}
            className={cx('dz-sidebar-wrapper', className)}
            {...props}
          >
            {children}
          </div>
        </TooltipProvider>
      </SidebarResizeContext.Provider>
    </SidebarContext.Provider>
  )
}

/** How far past `minWidth` a pointer drag travels before collapsing the column. */
const SIDEBAR_COLLAPSE_THRESHOLD = 64

export interface SidebarProps extends ComponentPropsWithoutRef<'div'> {
  side?: SidebarSide
  /**
   * `sidebar` runs the window's full height with a hairline on its inner
   * edge; `floating` is a card set in from the edge; `inset` is the ground
   * the content sits raised on; `plain` is transparent and borderless for
   * embedding directly inside a page or documentation layout.
   */
  variant?: SidebarVariant
  /**
   * Optional viewport breakpoint (number in px or CSS length such as `'48rem'`)
   * below which the sidebar automatically collapses and above which it expands.
   * Ignored when `collapsed` is controlled or `collapsible === 'none'`.
   */
  collapseBelow?: number | string
  /**
   * How it leaves. `offcanvas` slides out; `icon` narrows to a column of
   * glyphs, with the labels in tooltips; `none` stays — the second column
   * and the information column are always `none`.
   */
  collapsible?: SidebarCollapsible
  /**
   * Whether the column is put away, for one that is driven by a control of
   * its own — the trailing column's titlebar button — rather than by the
   * window's ⌘B. Given, it outranks the provider; left out, the column
   * follows the window and its trigger does the toggling.
   */
  collapsed?: boolean
  /**
   * The width the column has of its own, written into `--sidebar-width` on
   * the element. Pass a number (px) for controlled resizing, or a CSS length.
   */
  width?: string | number
  /** Enables pointer and keyboard resizing along the column's inner edge. */
  resizable?: boolean
  /** Initial pixel width (and double-click reset target) when `resizable` is set. */
  defaultWidth?: number
  /** Narrowest width in px when `resizable` is set. */
  minWidth?: number
  /** Widest width in px when `resizable` is set. */
  maxWidth?: number
  /** Called with the new width in px while resizing. */
  onWidthChange?: (width: number) => void
  /** Called when a drag past `minWidth` collapses the column. Defaults to closing the provider. */
  onCollapse?: () => void
  /** Pixels past `minWidth` a drag must pass to collapse; set `0` to disable drag-to-collapse. */
  collapseThreshold?: number
  /** Accessible name of the resize handle. */
  resizeLabel?: string
  /**
   * The row and gutter density. `comfortable` is the 32px workspace column:
   * 8px gutters, 32px rows and a 32px icon rail. `default` keeps the control
   * scale the rest of the kit uses.
   */
  density?: SidebarDensity
}

/** The column. */
export function Sidebar({
  side = 'left',
  variant = 'sidebar',
  collapsible = 'offcanvas',
  collapsed,
  collapseBelow,
  width,
  resizable = false,
  defaultWidth,
  minWidth = 180,
  maxWidth = 400,
  onWidthChange,
  onCollapse,
  collapseThreshold = SIDEBAR_COLLAPSE_THRESHOLD,
  resizeLabel = 'Resize sidebar',
  density = 'default',
  className,
  style: styleProp,
  children,
  ...props
}: SidebarProps) {
  const sidebar = useSidebar()
  const setProviderResizing = useContext(SidebarResizeContext)
  const rootRef = useRef<HTMLDivElement>(null)
  const drag = useRef<{ x: number; width: number } | null>(null)
  const initialMeasured = useRef<number | undefined>(defaultWidth)
  const [ownWidth, setOwnWidth] = useState<number | undefined>(defaultWidth)
  const [resizing, setResizing] = useState(false)
  const sidebarSetOpenRef = useRef(sidebar.setOpen)
  sidebarSetOpenRef.current = sidebar.setOpen

  useEffect(() => () => setProviderResizing?.(false), [setProviderResizing])

  useEffect(() => {
    if (collapsed !== undefined || collapsible === 'none') return
    const query = collapseQuery(collapseBelow)
    if (
      !query ||
      typeof window === 'undefined' ||
      typeof window.matchMedia !== 'function'
    ) {
      return
    }
    const media = window.matchMedia(query)
    if (media.matches) sidebarSetOpenRef.current(false)
    const onChange = (event: MediaQueryListEvent) => {
      sidebarSetOpenRef.current(!event.matches)
    }
    media.addEventListener('change', onChange)
    return () => media.removeEventListener('change', onChange)
  }, [collapseBelow, collapsed, collapsible])

  const state =
    collapsed === undefined
      ? sidebar.state
      : collapsed
        ? 'collapsed'
        : 'expanded'

  const scopedSidebar = useMemo<SidebarContextValue | null>(
    () =>
      collapsed === undefined
        ? null
        : {
            ...sidebar,
            state,
            open: !collapsed,
          },
    [collapsed, sidebar, state]
  )
  const content = scopedSidebar ? (
    <SidebarContext.Provider value={scopedSidebar}>
      {children}
    </SidebarContext.Provider>
  ) : (
    children
  )

  const controlledPx = typeof width === 'number' ? width : undefined
  const currentWidth = controlledPx ?? ownWidth
  const resolvedWidth =
    typeof width === 'string'
      ? width
      : currentWidth !== undefined
        ? `${currentWidth}px`
        : undefined

  /* The width belongs to the column's own element, not to whatever holds it:
     a trailing column's width is set by the frame's token unless the column
     says otherwise, and an inherited value would never reach it. */
  const widthStyle = resolvedWidth
    ? ({ '--sidebar-width': resolvedWidth } as CSSProperties)
    : undefined

  const clamp = (value: number) =>
    Math.round(Math.min(maxWidth, Math.max(minWidth, value)))

  const measureWidth = () => {
    if (currentWidth !== undefined) return currentWidth
    const measured = rootRef.current?.offsetWidth
    if (measured && measured > 0) {
      initialMeasured.current ??= measured
      return measured
    }
    return defaultWidth ?? minWidth
  }

  const commitWidth = (next: number) => {
    if (controlledPx === undefined) setOwnWidth(next)
    onWidthChange?.(next)
  }

  const updateResizing = (next: boolean) => {
    setResizing(next)
    setProviderResizing?.(next)
  }

  const handlePointerDown = (event: ReactPointerEvent<HTMLDivElement>) => {
    if (event.button !== 0) return
    event.preventDefault()
    const startWidth = measureWidth()
    drag.current = { x: event.clientX, width: startWidth }
    event.currentTarget.setPointerCapture(event.pointerId)
    updateResizing(true)
  }

  const handlePointerMove = (event: ReactPointerEvent<HTMLDivElement>) => {
    const origin = drag.current
    if (!origin) return
    const delta =
      side === 'left' ? event.clientX - origin.x : origin.x - event.clientX
    const raw = origin.width + delta
    if (
      collapsible !== 'none' &&
      collapseThreshold > 0 &&
      raw < minWidth - collapseThreshold
    ) {
      drag.current = null
      if (event.currentTarget.hasPointerCapture(event.pointerId)) {
        event.currentTarget.releasePointerCapture(event.pointerId)
      }
      updateResizing(false)
      commitWidth(origin.width)
      if (onCollapse) onCollapse()
      else sidebar.setOpen(false)
      return
    }
    commitWidth(clamp(raw))
  }

  const endDrag = (event: ReactPointerEvent<HTMLDivElement>) => {
    if (!drag.current) return
    drag.current = null
    if (event.currentTarget.hasPointerCapture(event.pointerId)) {
      event.currentTarget.releasePointerCapture(event.pointerId)
    }
    updateResizing(false)
  }

  const handleDoubleClick = () => {
    const reset = defaultWidth ?? initialMeasured.current
    if (reset !== undefined) {
      commitWidth(clamp(reset))
    } else if (controlledPx === undefined) {
      setOwnWidth(undefined)
    }
  }

  const handleKeyDown = (event: ReactKeyboardEvent<HTMLDivElement>) => {
    const step = event.shiftKey ? SPLITTER_KEY_COARSE_STEP : SPLITTER_KEY_STEP
    const base = measureWidth()
    const shrink = side === 'left' ? 'ArrowLeft' : 'ArrowRight'
    const grow = side === 'left' ? 'ArrowRight' : 'ArrowLeft'
    if (event.key === shrink) commitWidth(clamp(base - step))
    else if (event.key === grow) commitWidth(clamp(base + step))
    else if (event.key === 'Home') commitWidth(minWidth)
    else if (event.key === 'End') commitWidth(maxWidth)
    else return
    event.preventDefault()
  }

  const resizer =
    resizable && state !== 'collapsed' ? (
      <div
        role="separator"
        tabIndex={0}
        aria-orientation="vertical"
        aria-label={resizeLabel}
        aria-valuenow={
          currentWidth !== undefined ? Math.round(currentWidth) : undefined
        }
        aria-valuemin={minWidth}
        aria-valuemax={maxWidth}
        data-tint="primary"
        data-dragging={resizing || undefined}
        className="dz-sidebar__resizer"
        onPointerDown={handlePointerDown}
        onPointerMove={handlePointerMove}
        onPointerUp={endDrag}
        onPointerCancel={endDrag}
        onLostPointerCapture={endDrag}
        onDoubleClick={handleDoubleClick}
        onKeyDown={handleKeyDown}
      >
        <span aria-hidden className="dz-sidebar__resizer-grip" />
      </div>
    ) : null

  if (collapsible === 'none') {
    return (
      <div
        ref={rootRef}
        data-side={side}
        data-variant={variant}
        data-collapsible="none"
        data-density={density}
        data-resizing={resizing || undefined}
        style={widthStyle ? { ...widthStyle, ...styleProp } : styleProp}
        className={cx('dz-sidebar', className)}
        {...props}
      >
        {content}
        {resizer}
      </div>
    )
  }

  // The root is the space the column takes in the row; the container is the
  // column itself, positioned over it so it can slide without reflowing
  // what it holds. Collapsing narrows the root and moves the container.
  //
  // A column that has slid away is no longer a column: its rows are off the
  // frame, so they leave the accessibility tree with it. The stylesheet takes
  // them out of the pointer and the tab order once the slide ends — not
  // before, or the sweep would draw nothing — which is what `aria-hidden`
  // cannot do on its own. Collapsed to icons the column is still there, and
  // every row is still a destination.
  const away = state === 'collapsed' && collapsible === 'offcanvas'

  return (
    <div
      ref={rootRef}
      data-state={state}
      data-icon-rail={collapsible === 'icon' || undefined}
      data-collapsible={state === 'collapsed' ? collapsible : ''}
      data-variant={variant}
      data-side={side}
      data-density={density}
      data-resizing={resizing || undefined}
      style={widthStyle}
      className="dz-sidebar"
    >
      <div
        aria-hidden={away || undefined}
        style={styleProp}
        className={cx('dz-sidebar__container', className)}
        {...props}
      >
        <div className="dz-sidebar__inner">{content}</div>
        {resizer}
      </div>
    </div>
  )
}

export interface SidebarTriggerProps extends Omit<
  IconButtonProps,
  'label' | 'children'
> {
  label?: string
  /** The glyph; a panel by default. */
  children?: ReactNode
}

/** The toolbar button that opens and closes the sidebar. */
export function SidebarTrigger({
  label = 'Toggle sidebar',
  className,
  children,
  onClick,
  ...props
}: SidebarTriggerProps) {
  const { open, toggleSidebar } = useSidebar()
  const panelLeft = useIcon('panelLeft')

  return (
    <IconButton
      label={label}
      /* The trigger already knows, so no caller has to tell it. It is
         `aria-expanded` rather than a pressed state: this button discloses the
         column beside it, and a reader is told whether that column is showing
         rather than whether the button is held down. */
      aria-expanded={open}
      className={cx('dz-sidebar__trigger', className)}
      onClick={event => {
        onClick?.(event)
        toggleSidebar()
      }}
      {...props}
    >
      {children ?? <Icon icon={panelLeft} />}
    </IconButton>
  )
}

export interface SidebarRailProps extends ComponentPropsWithoutRef<'button'> {
  label?: string
}

/**
 * The strip along the sidebar's edge that toggles it on click — what a
 * split view's divider does on double-click. Out of the tab order, since the
 * trigger already reaches the keyboard.
 */
export function SidebarRail({
  label = 'Toggle sidebar',
  className,
  ...props
}: SidebarRailProps) {
  const { toggleSidebar } = useSidebar()

  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      tabIndex={-1}
      className={cx('dz-sidebar__rail', className)}
      onClick={toggleSidebar}
      {...props}
    />
  )
}

/** The content beside the sidebar. With `variant="inset"` it is the raised sheet. */
export function SidebarInset({
  className,
  ...props
}: ComponentPropsWithoutRef<'main'>) {
  return <main className={cx('dz-sidebar-inset', className)} {...props} />
}

/** A field at the sidebar's own scale. */
export function SidebarInput({ className, ...props }: TextFieldProps) {
  return (
    <TextField
      {...(props as TextFieldProps)}
      className={cx('dz-sidebar__input', className)}
    />
  )
}

/**
 * The strip above the rows, held at the titlebar's height so it lines up
 * with the toolbar in the pane beside it — and, in a window with its
 * titlebar hidden, is where the system's own controls land.
 */
export function SidebarHeader({
  className,
  ...props
}: ComponentPropsWithoutRef<'div'>) {
  return <div className={cx('dz-sidebar__header', className)} {...props} />
}

/** Pinned to the foot, whatever the content above it does. */
export function SidebarFooter({
  className,
  ...props
}: ComponentPropsWithoutRef<'div'>) {
  return <div className={cx('dz-sidebar__footer', className)} {...props} />
}

export function SidebarSeparator({ className, ...props }: DividerProps) {
  return (
    <Divider className={cx('dz-sidebar__separator', className)} {...props} />
  )
}

/** The part that scrolls. */
export function SidebarContent({
  className,
  ...props
}: ComponentPropsWithoutRef<'div'>) {
  return <div className={cx('dz-sidebar__content', className)} {...props} />
}

/**
 * A run of rows, and the label that names it. The first run usually goes
 * unlabelled — it is what the column is already about — and the gap between
 * groups does most of the work.
 */
export function SidebarGroup({
  className,
  ...props
}: ComponentPropsWithoutRef<'div'>) {
  return <div className={cx('dz-sidebar__group', className)} {...props} />
}

export function SidebarGroupLabel({
  className,
  ...props
}: ComponentPropsWithoutRef<'span'>) {
  return (
    <SectionLabel
      faint
      className={cx('dz-sidebar__group-label', className)}
      {...props}
    />
  )
}

/** The small button on a group's label — "add", "collapse". */
export function SidebarGroupAction({ className, ...props }: IconButtonProps) {
  return (
    <IconButton
      className={cx('dz-sidebar__group-action', className)}
      {...props}
    />
  )
}

export function SidebarGroupContent({
  className,
  ...props
}: ComponentPropsWithoutRef<'div'>) {
  return (
    <div className={cx('dz-sidebar__group-content', className)} {...props} />
  )
}

export function SidebarMenu({
  className,
  ...props
}: ComponentPropsWithoutRef<'ul'>) {
  return <ul className={cx('dz-sidebar__menu', className)} {...props} />
}

export function SidebarMenuItem({
  className,
  ...props
}: ComponentPropsWithoutRef<'li'>) {
  return <li className={cx('dz-sidebar__menu-item', className)} {...props} />
}

export type SidebarMenuButtonSize = 'small' | 'medium' | 'large'

/**
 * The `control.color.*` recipes, named as Button and Badge name them — but a
 * row spends them differently, because a row idles transparent rather than
 * as a chip. What the variant decides is how the row marks itself as the
 * **current page**, and its hover follows from that: a row that selects with
 * a fill can afford an accent hover, since there is a long way between an 8%
 * wash and a solid one; a row that selects with a wash cannot, and hovers
 * neutral instead.
 *
 * `filled` is the destination row a window navigates by. `tinted` marks the
 * page more quietly, for a column whose selection is one of many. `outlined`
 * rings it instead of washing it, where the rows carry colour of their own.
 * `recessed` selects in grey, for a list whose selection is a cursor rather
 * than a destination — a file, a branch, a suite. `normal` is the raised row
 * a workspace switcher or an account takes, and is never a page. `plain` is
 * printed in the ramp rather than filled with it, for the row that adds
 * rather than selects — "New", "Add a provider".
 */
export type SidebarMenuButtonVariant =
  | 'filled'
  | 'tinted'
  | 'outlined'
  | 'recessed'
  | 'normal'
  | 'plain'

export interface SidebarMenuButtonProps extends ComponentPropsWithoutRef<'button'> {
  /** Marks this row as the page or pane currently shown. */
  active?: boolean
  /** Leading glyph. It follows the row's colour, so it tints with selection. */
  icon?: ReactNode
  /** `medium` in a sidebar, `small` in a narrower second column, `large` for a two-line row. */
  size?: SidebarMenuButtonSize
  variant?: SidebarMenuButtonVariant
  tint?: Tint
  /**
   * What the row says once the sidebar has collapsed to its icons. Shown
   * only then: an expanded row has its label.
   */
  tooltip?: ReactNode
  /** Render as another element — an `<a>` where the row is a link. */
  render?: ReactElement
}

/** One row of the column. */
export function SidebarMenuButton({
  active = false,
  icon,
  size = 'medium',
  variant = 'filled',
  tint = 'primary',
  tooltip,
  render,
  className,
  children,
  type = 'button',
  ...props
}: SidebarMenuButtonProps) {
  // Read directly rather than through `useSidebar`, so a row can be drawn on
  // its own — in a gallery, or a list that is not a sidebar.
  const sidebar = useContext(SidebarContext)

  const button = useRender({
    render,
    defaultTagName: 'button',
    props: {
      type: render ? undefined : type,
      'aria-current': active ? 'page' : undefined,
      'data-size': size,
      'data-tint': tint,
      'data-variant': variant,
      className: cx('dz-sidebar__menu-button', className),
      children: (
        <>
          {icon ? (
            <span aria-hidden className="dz-sidebar__menu-icon">
              {icon}
            </span>
          ) : null}
          <span className="dz-sidebar__menu-label">{children}</span>
        </>
      ),
      ...props,
    },
  })

  if (tooltip === undefined) return button

  return (
    <Tooltip
      label={tooltip}
      side="right"
      disabled={sidebar?.state !== 'collapsed'}
    >
      {button as ReactElement<Record<string, unknown>>}
    </Tooltip>
  )
}

export interface SidebarMenuActionProps extends IconButtonProps {
  /** Keep it out of sight until the row is hovered or focused. */
  showOnHover?: boolean
}

/** The small button on a row's trailing edge — "more", "close". */
export function SidebarMenuAction({
  showOnHover = false,
  className,
  ...props
}: SidebarMenuActionProps) {
  return (
    <IconButton
      data-show-on-hover={showOnHover || undefined}
      className={cx('dz-sidebar__menu-action', className)}
      {...props}
    />
  )
}

export interface SidebarMenuBadgeProps extends ComponentPropsWithoutRef<'span'> {
  /**
   * Which ramp the selected row's ink comes off. It is stated here as well
   * as on the row because the count is the row's *sibling* — the ramp a
   * `data-tint` binds reaches a row's children, not the box beside it — so
   * a row given a tint of its own passes the same one here.
   */
  tint?: Tint
}

/** A count on a row's trailing edge, in the row's own colour. */
export function SidebarMenuBadge({
  tint = 'primary',
  className,
  ...props
}: SidebarMenuBadgeProps) {
  return (
    <span
      data-tint={tint}
      className={cx('dz-sidebar__menu-badge', className)}
      {...props}
    />
  )
}

/** The rows under a row, set in by a hairline. */
export function SidebarMenuSub({
  className,
  ...props
}: ComponentPropsWithoutRef<'ul'>) {
  return <ul className={cx('dz-sidebar__menu-sub', className)} {...props} />
}

export function SidebarMenuSubItem({
  className,
  ...props
}: ComponentPropsWithoutRef<'li'>) {
  return (
    <li className={cx('dz-sidebar__menu-sub-item', className)} {...props} />
  )
}

export interface SidebarMenuSubButtonProps extends Omit<
  SidebarMenuButtonProps,
  'size' | 'tooltip'
> {
  size?: 'small' | 'medium'
}

/** A nested menu row. Pass `render` to use a link. */
export function SidebarMenuSubButton({
  size = 'medium',
  className,
  ...props
}: SidebarMenuSubButtonProps) {
  return (
    <SidebarMenuButton
      size={size}
      className={cx('dz-sidebar__menu-sub-button', className)}
      {...props}
    />
  )
}

export interface SidebarMenuSkeletonProps extends ComponentPropsWithoutRef<'div'> {
  /** Reserve a leading icon placeholder beside the label bar. */
  showIcon?: boolean
  /** Width of the text bar; defaults to a deterministic width. */
  barWidth?: string | number
}

/** Loading placeholder for a sidebar menu row. */
export function SidebarMenuSkeleton({
  showIcon = false,
  barWidth = '70%',
  className,
  ...props
}: SidebarMenuSkeletonProps) {
  return (
    <div className={cx('dz-sidebar__menu-skeleton', className)} {...props}>
      {showIcon ? (
        <Skeleton shape="rect" className="dz-sidebar__menu-skeleton-icon" />
      ) : null}
      <Skeleton
        shape="text"
        width={barWidth}
        className="dz-sidebar__menu-skeleton-text"
      />
    </div>
  )
}

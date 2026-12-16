import { Dialog as Base } from '@base-ui/react/dialog'
import { useEffect, useId, useRef, useState, type ReactNode } from 'react'
import { Dialog, type DialogProps } from './dialog'
import { KeyCap } from './key-cap'
import { Spinner } from './spinner'

export interface CommandItem {
  /** Stable within this level. */
  id: string
  label: string
  group?: string
  detail?: string
  icon?: ReactNode
  shortcut?: string
  items?: CommandItem[]
  onSelect?: () => void
}

export interface CommandPaletteProps extends Pick<
  DialogProps,
  'trigger' | 'container' | 'contained' | 'width'
> {
  open: boolean
  onOpenChange: (open: boolean) => void
  items: CommandItem[]
  placeholder?: string
  /** Supply externally filtered results with filter={false}. */
  filter?: false | ((item: CommandItem, query: string) => boolean)
  onQueryChange?: (query: string) => void
  loading?: boolean
  empty?: ReactNode
  footer?: ReactNode
}

function matches(item: CommandItem, query: string) {
  return [item.label, item.detail, item.group].some(text =>
    text?.toLocaleLowerCase().includes(query.toLocaleLowerCase())
  )
}

/** Focus stays in the search box while the active descendant moves. */
export function CommandPalette({
  open,
  onOpenChange,
  items,
  placeholder = 'Search commands…',
  filter = matches,
  onQueryChange,
  loading = false,
  empty = 'No commands found',
  footer,
  ...props
}: CommandPaletteProps) {
  const id = useId()
  const input = useRef<HTMLInputElement>(null)
  const [query, setQuery] = useState('')
  const [path, setPath] = useState<string[]>([])
  const [highlight, setHighlight] = useState<string>()
  let level = items
  let title = placeholder
  for (const key of path) {
    const parent = level.find(item => item.id === key)
    if (!parent?.items) break
    title = parent.label
    level = parent.items
  }
  const groups = new Map<string, CommandItem[]>()
  if (!loading)
    for (const item of level) {
      if (filter && query.trim() && !filter(item, query.trim())) continue
      const group = item.group ?? ''
      if (!groups.has(group)) groups.set(group, [])
      groups.get(group)!.push(item)
    }
  const rows = [...groups.values()].flat()
  const active = rows.find(item => item.id === highlight) ?? rows[0]
  const rowId = (item: CommandItem) => id + '-' + encodeURIComponent(item.id)
  const selected = active && rowId(active)
  useEffect(() => {
    if (open && selected)
      document.getElementById(selected)?.scrollIntoView({ block: 'nearest' })
  }, [open, selected, query, items])
  useEffect(() => {
    if (!open) {
      if (query) onQueryChange?.('')
      setPath([])
      setQuery('')
      setHighlight(undefined)
    }
  }, [open, query, onQueryChange])
  function search(text: string) {
    setQuery(text)
    setHighlight(undefined)
    onQueryChange?.(text)
  }
  function choose(item: CommandItem) {
    if (item.items) {
      setPath([...path, item.id])
      search('')
      input.current?.focus()
    } else {
      onOpenChange(false)
      item.onSelect?.()
    }
  }
  return (
    <Dialog
      {...props}
      open={open}
      onOpenChange={onOpenChange}
      initialFocus={input}
      className="dz-command-palette"
    >
      <Base.Title className="dz-command-palette__title">{title}</Base.Title>
      <input
        ref={input}
        className="dz-command-palette__search"
        role="combobox"
        autoComplete="off"
        aria-label={title}
        aria-autocomplete="list"
        aria-expanded
        aria-controls={id}
        aria-activedescendant={selected}
        placeholder={title}
        value={query}
        onChange={event => search(event.currentTarget.value)}
        onKeyDown={event => {
          if (event.nativeEvent.isComposing) return
          if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
            event.preventDefault()
            if (active)
              setHighlight(
                rows[
                  (rows.indexOf(active) +
                    (event.key === 'ArrowDown' ? 1 : -1) +
                    rows.length) %
                    rows.length
                ]!.id
              )
          } else if (event.key === 'Enter' && active) {
            event.preventDefault()
            choose(active)
          } else if (event.key === 'Backspace' && !query && path.length) {
            event.preventDefault()
            setHighlight(path.at(-1))
            setPath(path.slice(0, -1))
          }
        }}
      />
      <div
        role="listbox"
        data-tint="neutral"
        aria-label={title}
        id={id}
        aria-busy={loading}
        className="dz-command-palette__list"
      >
        {[...groups].map(([name, entries]) => (
          <div
            key={name}
            role={name ? 'group' : undefined}
            aria-label={name || undefined}
          >
            {name && <div className="dz-command-palette__group">{name}</div>}
            {entries.map(item => (
              <div
                role="option"
                key={item.id}
                id={rowId(item)}
                aria-selected={item === active}
                className="dz-popup__item"
                data-highlighted={item === active || undefined}
                onPointerMove={() => setHighlight(item.id)}
                onMouseDown={e => e.preventDefault()}
                onClick={() => choose(item)}
              >
                {item.icon}
                <span className="dz-command-palette__label">
                  {item.label}
                  {item.detail && <span>{item.detail}</span>}
                </span>
                {item.shortcut && <KeyCap>{item.shortcut}</KeyCap>}
                {item.items && <span aria-hidden>›</span>}
              </div>
            ))}
          </div>
        ))}
      </div>
      {!rows.length && (
        <div role="status" className="dz-command-palette__status">
          {loading ? <Spinner size="small" aria-label="Loading" /> : empty}
        </div>
      )}
      {footer && <div className="dz-command-palette__footer">{footer}</div>}
    </Dialog>
  )
}

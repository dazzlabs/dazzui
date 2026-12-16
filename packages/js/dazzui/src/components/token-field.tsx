import { Combobox as Base } from '@base-ui/react/combobox'
import { Checkmark12Filled, Dismiss12Regular } from '@fluentui/react-icons'
import { useState } from 'react'
import { cx } from '../lib/cx'
import type { Tint } from '../lib/tint'
import { type TextFieldSize, type TextFieldState, tintFor } from './text-field'

export interface TokenFieldProps {
  options?: readonly string[]
  value?: readonly string[]
  defaultValue?: readonly string[]
  onValueChange?: (values: string[]) => void
  /** Allow labels outside the options, including delimited clipboard text. */
  creatable?: boolean
  /** Collapse excess chips until the field takes focus. */
  maxVisible?: number
  placeholder?: string
  label?: string
  empty?: string
  disabled?: boolean
  required?: boolean
  name?: string
  id?: string
  size?: TextFieldSize
  state?: TextFieldState
  tint?: Tint
  className?: string
}

const separators = /[,;\n\r\t，；]+/u

export function TokenField({
  options = [],
  value,
  defaultValue = [],
  onValueChange,
  creatable = false,
  maxVisible,
  placeholder,
  label,
  empty = 'No matches',
  disabled,
  required,
  name,
  id,
  size = 'medium',
  state = 'default',
  tint = 'primary',
  className,
}: TokenFieldProps) {
  const [local, setLocal] = useState(defaultValue)
  const [query, setQuery] = useState('')
  const tokens = [...new Set(value ?? local)]
  const limit =
    maxVisible === undefined
      ? tokens.length
      : Math.max(0, Math.floor(maxVisible))
  const candidate = query.trim()
  const items = [...new Set(options)]
  if (
    creatable &&
    candidate &&
    !items.includes(candidate) &&
    !tokens.includes(candidate)
  ) {
    items.unshift(candidate)
  }

  function change(values: string[]) {
    if (disabled) return
    if (value === undefined) setLocal(values)
    onValueChange?.(values)
    setQuery('')
  }

  function append(text: string) {
    const additions = text
      .split(separators)
      .map(s => s.trim())
      .filter(s => s && (creatable || options.includes(s)))
    const next = [...new Set([...tokens, ...additions])]
    if (next.length !== tokens.length) change(next)
    else if (additions.length) setQuery('')
  }

  return (
    <Base.Root<string, true>
      multiple
      autoHighlight
      items={items}
      value={tokens}
      inputValue={query}
      onInputValueChange={setQuery}
      onValueChange={change}
      name={name}
      required={required}
      disabled={disabled}
    >
      <Base.InputGroup
        className={cx('dz-combobox__group', 'dz-token-field', className)}
        data-size={size}
        data-tint={tintFor(state, tint)}
      >
        <Base.Chips className="dz-token-field__chips">
          {tokens.map((token, index) => (
            <Base.Chip
              key={token}
              className="dz-tag"
              data-variant="tinted"
              data-size="small"
              data-removable="true"
              data-tint={tint}
              data-excess={index >= limit || undefined}
            >
              <span className="dz-tag__label">{token}</span>
              <Base.ChipRemove
                className="dz-tag__remove"
                aria-label={'Remove ' + token}
              >
                <Dismiss12Regular />
              </Base.ChipRemove>
            </Base.Chip>
          ))}
          {tokens.length > limit && (
            <span className="dz-token-field__count">
              +{tokens.length - limit}
            </span>
          )}
          <Base.Input
            id={id}
            aria-label={label}
            aria-invalid={state === 'error' || undefined}
            className="dz-combobox__input"
            placeholder={tokens.length ? undefined : placeholder}
            onKeyDown={event => {
              if (
                disabled ||
                event.nativeEvent.isComposing ||
                !creatable ||
                !separators.test(event.key)
              )
                return
              event.preventDefault()
              append(query)
            }}
            onPaste={event => {
              const text = event.clipboardData.getData('text')
              if (disabled || !separators.test(text)) return
              event.preventDefault()
              const input = event.currentTarget
              append(
                query.slice(0, input.selectionStart ?? 0) +
                  text +
                  query.slice(input.selectionEnd ?? query.length)
              )
            }}
          />
        </Base.Chips>
      </Base.InputGroup>
      <Base.Portal>
        <Base.Positioner data-tint={tint} className="dz-popup-positioner">
          <Base.Popup className="dz-popup dz-combobox__popup">
            <Base.Empty className="dz-popup__empty">{empty}</Base.Empty>
            <Base.List className="dz-popup__list">
              {(item: string) => (
                <Base.Item key={item} value={item} className="dz-popup__item">
                  <span aria-hidden className="dz-popup__check">
                    <Checkmark12Filled />
                  </span>
                  <span className="dz-popup__label">{item}</span>
                </Base.Item>
              )}
            </Base.List>
          </Base.Popup>
        </Base.Positioner>
      </Base.Portal>
    </Base.Root>
  )
}

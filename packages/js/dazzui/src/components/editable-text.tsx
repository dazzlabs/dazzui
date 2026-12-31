import { useEffect, useRef, useState } from 'react'
import { SystemIcon } from './icon'
import { TextField } from './text-field'

export interface EditableTextProps {
  value: string
  onValueChange: (value: string) => void
  doubleClick?: boolean
  commitOnBlur?: boolean
  disabled?: boolean
  label?: string
  showEditIcon?: boolean
}

/** The draft stays local until the host receives a commit. */
export function EditableText({
  value,
  onValueChange,
  doubleClick = false,
  commitOnBlur = true,
  disabled = false,
  label = 'Rename',
  showEditIcon = false,
}: EditableTextProps) {
  const [draft, setDraft] = useState<string | null>(null)
  const active = useRef(false)
  useEffect(() => {
    if (disabled) {
      active.current = false
      setDraft(null)
    }
  }, [disabled])

  const begin = () => {
    active.current = true
    setDraft(value)
  }
  const finish = (commit: boolean) => {
    if (!active.current) return
    active.current = false
    if (commit && !disabled && draft !== null && draft !== value)
      onValueChange(draft)
    setDraft(null)
  }
  return (
    <div className="dz-editable-text" data-size="medium">
      {draft === null ? (
        <button
          type="button"
          aria-label={label + ' ' + value}
          disabled={disabled}
          onDoubleClick={doubleClick ? begin : undefined}
          onClick={e => {
            if (!doubleClick || e.detail === 0) begin()
          }}
        >
          <span className="dz-editable-text__value">{value}</span>
          {showEditIcon ? (
            <SystemIcon name="edit" className="dz-editable-text__icon" />
          ) : null}
        </button>
      ) : (
        <TextField
          aria-label={label}
          autoFocus
          disabled={disabled}
          value={draft}
          onChange={e => setDraft(e.target.value)}
          onFocus={e => e.target.select()}
          onBlur={() => finish(commitOnBlur)}
          onKeyDown={e => {
            if (e.nativeEvent.isComposing) return
            if (e.key === 'Enter' || e.key === 'Escape') {
              e.preventDefault()
              e.stopPropagation()
              finish(e.key === 'Enter')
            }
          }}
        />
      )}
    </div>
  )
}

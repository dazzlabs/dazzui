import { useRef } from 'react'
import type { Tint } from '../lib/tint'

export interface RatingProps {
  value: number
  onValueChange?: (value: number) => void
  maximum?: number
  half?: boolean
  readOnly?: boolean
  disabled?: boolean
  tint?: Tint
  'aria-label': string
}

// A native range supplies the keyboard and accessibility model. Pointer
// hits select a whole interval instead of snapping to its nearest edge.
export function Rating({
  value,
  onValueChange,
  maximum = 5,
  half = false,
  readOnly = false,
  disabled = false,
  tint = 'primary',
  'aria-label': label,
}: RatingProps) {
  const input = useRef<HTMLInputElement>(null)
  const count = Math.max(1, Math.floor(maximum))
  const step = half ? 0.5 : 1
  const clamp = (v: number) => Math.min(count, Math.max(0, v))
  const rating = clamp(Math.round(value / step) * step)
  const text = rating + ' of ' + count
  function choose(root: HTMLSpanElement, x: number) {
    const rect = root.getBoundingClientRect()
    const distance =
      getComputedStyle(root).direction === 'rtl'
        ? rect.right - x
        : x - rect.left
    onValueChange?.(
      clamp(Math.ceil(((distance / rect.width) * count) / step) * step)
    )
  }
  return (
    <span
      className="dz-rating"
      data-tint={tint}
      data-disabled={disabled || undefined}
      data-readonly={readOnly || undefined}
      role={readOnly ? 'img' : undefined}
      aria-label={readOnly ? label + ': ' + text : undefined}
      onPointerDown={e => {
        if (readOnly || disabled || e.button !== 0) return
        input.current?.focus({ preventScroll: true })
        e.currentTarget.setPointerCapture(e.pointerId)
        choose(e.currentTarget, e.clientX)
      }}
      onPointerMove={e => {
        if (
          !readOnly &&
          !disabled &&
          e.currentTarget.hasPointerCapture(e.pointerId)
        )
          choose(e.currentTarget, e.clientX)
      }}
    >
      {!readOnly && (
        <input
          type="range"
          ref={input}
          aria-label={label}
          aria-valuetext={text}
          min={0}
          max={count}
          step={step}
          value={rating}
          disabled={disabled}
          onChange={e => onValueChange?.(e.currentTarget.valueAsNumber)}
        />
      )}
      {Array.from({ length: count }, (_, i) => (
        <span aria-hidden key={i} className="dz-rating__star">
          ★
          <span
            style={{ width: Math.min(1, Math.max(0, rating - i)) * 100 + '%' }}
          />
        </span>
      ))}
    </span>
  )
}

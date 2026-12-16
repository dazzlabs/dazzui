import { useState, type ReactNode } from 'react'
import { Popover } from './popover'
import { Button } from './button'
import { TextField } from './text-field'
import { SegmentedControl } from './segmented-control'

/** Hue in degrees. Saturation, brightness and alpha are fractions. */
export interface PickerColor {
  h: number
  s: number
  v: number
  a: number
}
type Mode = 'Hex' | 'RGB' | 'HSL'
export interface ColorPickerProps {
  value: PickerColor
  onValueChange: (color: PickerColor) => void
  alpha?: boolean
  swatches?: PickerColor[]
  defaultMode?: Mode
}
export interface ColorWellProps extends ColorPickerProps {
  label?: string
  showHex?: boolean
  disabled?: boolean
  /** A host with a native picker can take over presentation. */
  onPickNative?: (value: PickerColor) => void
}

const clamp = (x: number, max = 1) => Math.min(max, Math.max(0, x))
const byte = (x: number) => Math.round(clamp(x) * 255)
function rgb({ h, s, v }: PickerColor) {
  const channel = (n: number) => {
    const k = (n + h / 60) % 6
    return byte(v - v * s * clamp(Math.min(k, 4 - k)))
  }
  return [channel(5), channel(3), channel(1)] as const
}
function fromRGB(
  r: number,
  g: number,
  b: number,
  base: PickerColor
): PickerColor {
  const top = Math.max(r, g, b),
    d = top - Math.min(r, g, b)
  const h =
    d === 0
      ? base.h
      : ((top === r
          ? (g - b) / d
          : top === g
            ? (b - r) / d + 2
            : (r - g) / d + 4) *
          60 +
          360) %
        360
  return { h, s: top ? d / top : 0, v: top / 255, a: base.a }
}
function hex(c: PickerColor, alpha: boolean) {
  const parts = [...rgb(c)]
  if (alpha) parts.push(byte(c.a))
  return (
    '#' +
    parts
      .map(n => n.toString(16).padStart(2, '0'))
      .join('')
      .toUpperCase()
  )
}
function hsl({ h, s, v }: PickerColor) {
  const l = v * (1 - s / 2)
  return [
    Math.round(h),
    Math.round((l === 0 || l === 1 ? 0 : (v - l) / Math.min(l, 1 - l)) * 100),
    Math.round(l * 100),
  ] as const
}
function fromHSL(h: number, s: number, l: number, a: number) {
  const light = l / 100,
    v = light + (s / 100) * Math.min(light, 1 - light)
  return { h, s: v ? 2 * (1 - light / v) : 0, v, a }
}

function Swatch({ value }: { value: PickerColor }) {
  return (
    <span className="dz-color-swatch dz-color-checker">
      <span style={{ background: hex(value, true) }} />
    </span>
  )
}
export function ColorWell({
  showHex = true,
  label = 'Choose color',
  disabled,
  onPickNative,
  ...props
}: ColorWellProps) {
  const trigger = (
    <Button
      disabled={disabled}
      aria-label={label}
      variant="normal"
      tint="neutral"
      onClick={onPickNative ? () => onPickNative(props.value) : undefined}
    >
      <Swatch value={props.value} />
      {showHex && hex(props.value, !!props.alpha)}
    </Button>
  )
  return onPickNative ? (
    trigger
  ) : (
    <Popover trigger={trigger}>
      <ColorPicker {...props} />
    </Popover>
  )
}
function Channel({
  label,
  value,
  commit,
}: {
  label: string
  value: string
  commit: (value: string) => void
}) {
  const [draft, setDraft] = useState<string>()
  const finish = () => {
    if (draft !== undefined) commit(draft)
    setDraft(undefined)
  }
  return (
    <TextField
      size="small"
      mono
      aria-label={label}
      value={draft ?? value}
      onChange={e => setDraft(e.currentTarget.value)}
      onBlur={finish}
      onKeyDown={e => {
        if (e.key === 'Enter') {
          e.preventDefault()
          finish()
        }
        if (e.key === 'Escape') {
          e.stopPropagation()
          setDraft(undefined)
        }
      }}
    />
  )
}
function Spectrum({
  label,
  value,
  max,
  change,
  children,
}: {
  label: string
  value: number
  max: number
  change: (v: number) => void
  children?: ReactNode
}) {
  return (
    <div className="dz-color-track dz-color-checker">
      {children ?? <span className="dz-color-hue" />}
      <span
        className="dz-color-cursor"
        style={{ left: (value / max) * 100 + '%', top: '50%' }}
      />
      <input
        type="range"
        aria-label={label}
        value={value}
        min={0}
        max={max}
        onChange={e => change(e.currentTarget.valueAsNumber)}
      />
    </div>
  )
}
export function ColorPicker({
  value: c,
  onValueChange,
  alpha = false,
  swatches = [],
  defaultMode = 'Hex',
}: ColorPickerProps) {
  const [mode, setMode] = useState<Mode>(defaultMode)
  const update = (change: Partial<PickerColor>) =>
    onValueChange({ ...c, ...change })
  function point(e: React.PointerEvent<HTMLDivElement>) {
    const r = e.currentTarget.getBoundingClientRect()
    update({
      s: clamp((e.clientX - r.left) / r.width),
      v: clamp(1 - (e.clientY - r.top) / r.height),
    })
  }
  const channels = mode === 'RGB' ? rgb(c) : hsl(c)
  return (
    <div className="dz-color-picker">
      <div
        className="dz-color-area"
        tabIndex={0}
        role="slider"
        aria-label="Saturation and brightness"
        aria-valuenow={Math.round(c.s * 100)}
        aria-valuetext={
          Math.round(c.s * 100) +
          '% saturation, ' +
          Math.round(c.v * 100) +
          '% brightness'
        }
        aria-description="Left and right adjust saturation. Up and down adjust brightness."
        style={{ backgroundColor: 'hsl(' + c.h + ' 100% 50%)' }}
        onPointerDown={e => {
          e.currentTarget.setPointerCapture(e.pointerId)
          point(e)
        }}
        onPointerMove={e => {
          if (e.currentTarget.hasPointerCapture(e.pointerId)) point(e)
        }}
        onKeyDown={e => {
          const step = e.shiftKey ? 0.1 : 0.01
          switch (e.key) {
            case 'ArrowUp':
              update({ v: clamp(c.v + step) })
              break
            case 'ArrowDown':
              update({ v: clamp(c.v - step) })
              break
            case 'ArrowLeft':
              update({ s: clamp(c.s - step) })
              break
            case 'ArrowRight':
              update({ s: clamp(c.s + step) })
              break
            default:
              return
          }
          e.preventDefault()
        }}
      >
        <span
          className="dz-color-cursor"
          style={{
            left: c.s * 100 + '%',
            top: (1 - c.v) * 100 + '%',
            background: hex(c, false),
          }}
        />
      </div>
      <Spectrum label="Hue" value={c.h} max={360} change={h => update({ h })} />
      {alpha && (
        <Spectrum
          label="Opacity"
          value={Math.round(c.a * 100)}
          max={100}
          change={p => update({ a: p / 100 })}
        >
          <span
            style={{
              background:
                'linear-gradient(to right, transparent, ' + hex(c, false) + ')',
            }}
          />
        </Spectrum>
      )}
      <SegmentedControl
        size="small"
        stretch
        value={mode}
        onValueChange={setMode}
        items={(['Hex', 'RGB', 'HSL'] as const).map(value => ({
          value,
          label: value,
        }))}
      />
      <div className="dz-color-fields">
        {mode === 'Hex' ? (
          <Channel
            label="Hex"
            value={hex(c, alpha)}
            commit={text => {
              const raw = text.trim().replace(/^#/, '')
              if (
                !/^[0-9a-f]{6}([0-9a-f]{2})?$/i.test(raw) ||
                (!alpha && raw.length !== 6)
              )
                return
              const part = (i: number) => parseInt(raw.slice(i, i + 2), 16)
              update({
                ...fromRGB(part(0), part(2), part(4), c),
                a: raw.length === 8 ? part(6) / 255 : c.a,
              })
            }}
          />
        ) : (
          channels.map((component, i) => (
            <Channel
              key={mode + i}
              label={mode[i]!}
              value={String(component)}
              commit={text => {
                const n = Number(text)
                if (!text.trim() || !Number.isFinite(n)) return
                const parts: [number, number, number] = [...channels]
                parts[i] = clamp(
                  Math.round(n),
                  mode === 'RGB' ? 255 : i === 0 ? 360 : 100
                )
                update(
                  mode === 'RGB' ? fromRGB(...parts, c) : fromHSL(...parts, c.a)
                )
              }}
            />
          ))
        )}
      </div>
      {swatches.length > 0 && (
        <div className="dz-color-swatches">
          {swatches.map((color, i) => (
            <button
              type="button"
              key={i}
              aria-label={hex(color, alpha)}
              onClick={() => update({ ...color, a: alpha ? color.a : c.a })}
            >
              <Swatch value={color} />
            </button>
          ))}
        </div>
      )}
    </div>
  )
}

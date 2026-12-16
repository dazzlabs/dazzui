import { useRef, useState, type ReactNode } from 'react'
import {
  CalendarLtr16Regular,
  ChevronDown12Regular,
} from '@fluentui/react-icons'
import { Calendar } from './calendar'
import { IconButton } from './icon-button'
import { Popover } from './popover'
import { Menu } from './menu'
import { cx } from '../lib/cx'

interface PickerProps {
  value: Date
  onValueChange: (next: Date) => void
  disabled?: boolean
  className?: string
}
export interface DatePickerProps extends PickerProps {
  locale?: string
  hasEvent?: (day: Date) => boolean
}
export interface TimePickerProps extends PickerProps {
  seconds?: boolean
  hour12?: boolean
  /** Quick picks, in minutes from midnight. */
  choices?: number[]
}

const pad = (n: number, length = 2) => String(n).padStart(length, '0')
interface SegmentProps {
  name: string
  value: number
  min?: number
  max: number
  change: (n: number) => void
}
function Segment({ name, value, min = 0, max, change }: SegmentProps) {
  const [draft, setDraft] = useState<string>()
  const digits = String(max).length
  function commit(text?: string) {
    const n = Number(text)
    if (text && n >= min && n <= max) change(n)
    setDraft(undefined)
  }
  return (
    <input
      aria-label={name}
      role="spinbutton"
      aria-valuemin={min}
      aria-valuemax={max}
      aria-valuenow={value}
      inputMode="numeric"
      autoComplete="off"
      maxLength={digits}
      size={digits}
      data-digits={digits}
      value={draft ?? pad(value, digits)}
      onFocus={e => e.currentTarget.select()}
      onClick={e => e.currentTarget.select()}
      onChange={event => {
        const text = event.currentTarget.value
        if (!/^\d*$/.test(text)) return
        if (text.length === digits) {
          commit(text)
          event.currentTarget.select()
        } else setDraft(text)
      }}
      onBlur={() => commit(draft)}
      onKeyDown={e => {
        if (e.key === 'Enter') {
          e.preventDefault()
          commit(draft)
        }
        if (e.key === 'Escape') setDraft(undefined)
        if (e.key === 'ArrowUp' || e.key === 'ArrowDown') {
          e.preventDefault()
          const next =
            (draft ? Number(draft) : value) + (e.key === 'ArrowUp' ? 1 : -1)
          change(next > max ? min : next < min ? max : next)
          setDraft(undefined)
          e.currentTarget.select()
        }
      }}
    />
  )
}

function Box({
  children,
  disabled,
  className,
  label,
}: Pick<PickerProps, 'disabled' | 'className'> & {
  label: string
  children: ReactNode
}) {
  return (
    <fieldset
      aria-label={label}
      data-disabled={disabled ? '' : undefined}
      disabled={disabled}
      data-size="medium"
      data-tint="primary"
      data-full-width="false"
      className={cx('dz-text-field__group', 'dz-date-picker', className)}
    >
      {children}
    </fieldset>
  )
}

function days(year: number, month: number) {
  return new Date(year, month, 0).getDate()
}

export function DatePicker({
  value,
  onValueChange,
  locale,
  disabled,
  hasEvent,
  className,
}: DatePickerProps) {
  const grid = useRef<HTMLDivElement>(null)
  const [open, setOpen] = useState(false)
  const year = value.getFullYear(),
    month = value.getMonth() + 1,
    day = value.getDate()
  function set(y: number, m: number, d: number) {
    const next = new Date(value)
    next.setFullYear(y, m - 1, Math.min(days(y, m), d))
    onValueChange(next)
  }
  return (
    <Box disabled={disabled} label="Date" className={className}>
      <Segment
        name="Year"
        min={1000}
        max={9999}
        value={year}
        change={y => set(y, month, day)}
      />
      /
      <Segment
        name="Month"
        min={1}
        max={12}
        value={month}
        change={m => set(year, m, day)}
      />
      /
      <Segment
        name="Day"
        min={1}
        max={days(year, month)}
        value={day}
        change={d => set(year, month, d)}
      />
      <Popover
        initialFocus={() =>
          grid.current?.querySelector<HTMLButtonElement>(
            '[data-day][tabindex="0"]'
          ) ?? true
        }
        open={open && !disabled}
        onOpenChange={setOpen}
        align="end"
        trigger={
          <IconButton disabled={disabled} label="Choose date" size="small">
            <CalendarLtr16Regular />
          </IconButton>
        }
      >
        <div ref={grid}>
          <Calendar
            value={value}
            locale={locale}
            hasEvent={hasEvent}
            onValueChange={date => {
              set(date.getFullYear(), date.getMonth() + 1, date.getDate())
              setOpen(false)
            }}
          />
        </div>
      </Popover>
    </Box>
  )
}

export function TimePicker({
  value,
  onValueChange,
  disabled,
  seconds,
  hour12,
  choices,
  className,
}: TimePickerProps) {
  const hour = value.getHours(),
    minute = value.getMinutes(),
    second = value.getSeconds()
  const display = (h: number) => (hour12 ? h % 12 || 12 : h)
  const period = (h: number) => (h >= 12 ? 'PM' : 'AM')
  function set(h: number, m = minute, s = second) {
    const next = new Date(value)
    next.setHours(h, m, s)
    onValueChange(next)
  }
  const options = [...new Set(choices)].filter(
    n => Number.isInteger(n) && n >= 0 && n < 1440
  )
  return (
    <Box disabled={disabled} label="Time" className={className}>
      <Segment
        name="Hours"
        min={hour12 ? 1 : 0}
        max={hour12 ? 12 : 23}
        value={display(hour)}
        change={h => set(hour12 ? (h % 12) + (hour >= 12 ? 12 : 0) : h)}
      />
      :
      <Segment
        name="Minutes"
        max={59}
        value={minute}
        change={m => set(hour, m)}
      />
      {seconds && (
        <>
          :
          <Segment
            name="Seconds"
            max={59}
            value={second}
            change={s => set(hour, minute, s)}
          />
        </>
      )}
      {hour12 && (
        <button
          className="dz-date-picker__period"
          type="button"
          onClick={() => set((hour + 12) % 24)}
        >
          {period(hour)}
        </button>
      )}
      {options.length > 0 && (
        <Menu
          trigger={
            <IconButton disabled={disabled} label="Choose time" size="small">
              <ChevronDown12Regular />
            </IconButton>
          }
          items={options.map(n => {
            const h = Math.floor(n / 60),
              m = n % 60
            return {
              label:
                pad(display(h)) +
                ':' +
                pad(m) +
                (hour12 ? ' ' + period(h) : ''),
              checked: h === hour && m === minute,
              onSelect: () => set(h, m, 0),
            }
          })}
        />
      )}
    </Box>
  )
}

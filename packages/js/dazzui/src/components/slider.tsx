import { Slider as Base } from '@base-ui/react/slider'
import type { ReactNode } from 'react'

import { cx } from '../lib/cx'
import type { Tint } from '../lib/tint'

export type SliderSize = 'small' | 'medium' | 'large'

export interface SliderProps extends Omit<
  Base.Root.Props<number | readonly number[]>,
  'className' | 'render' | 'children'
> {
  size?: SliderSize
  tint?: Tint
  /**
   * Prints the current value at the trailing edge of the row. A slider whose
   * value the reader has to be able to say — a font size, a threshold — needs
   * it; a slider they only have to feel — a volume — does not.
   */
  marks?: readonly number[]
  valueTooltip?: boolean
  showValue?: boolean
  /** Replaces the printed value, for a unit the format options cannot give. */
  formatValue?: (values: readonly number[]) => ReactNode
  className?: string
}

/**
 * A value picked along a range.
 *
 * Base UI owns everything that makes one usable rather than merely draggable:
 * the arrow keys and their large step, the press on the track that jumps the
 * nearest thumb, the hidden inputs a form reads, and — for a range — which
 * thumb the pointer actually grabbed when the two are on top of each other.
 *
 * A range is the same component: pass an array and it draws a thumb per
 * value. There is no second component, because everything but the number of
 * thumbs is identical.
 */
export function Slider({
  size = 'medium',
  tint = 'primary',
  showValue = false,
  marks = [],
  valueTooltip = false,
  formatValue,
  className,
  value,
  defaultValue,
  ...props
}: SliderProps) {
  const { min = 0, max = 100, orientation } = props
  const current = value ?? defaultValue
  const thumbs = Array.isArray(current) ? current.length : 1

  return (
    <Base.Root
      value={value}
      defaultValue={defaultValue}
      data-size={size}
      data-tint={tint}
      className={cx('dz-slider', className)}
      {...props}
    >
      <div className="dz-slider__row">
        <Base.Control className="dz-slider__control">
          <Base.Track className="dz-slider__track">
            <Base.Indicator className="dz-slider__indicator" />
            {marks.map((mark, index) => {
              if (mark < min || mark > max || max <= min) return null
              const offset = ((mark - min) / (max - min)) * 100 + '%'
              return (
                <span
                  key={index}
                  className="dz-slider__mark"
                  aria-hidden
                  style={
                    orientation === 'vertical'
                      ? { bottom: offset }
                      : { insetInlineStart: offset }
                  }
                />
              )
            })}
            {Array.from({ length: thumbs }, (_, index) => (
              <Base.Thumb key={index} className="dz-slider__thumb">
                {valueTooltip && (
                  <Base.Value
                    aria-hidden
                    className={state =>
                      state.dragging && state.activeThumbIndex === index
                        ? 'dz-slider__tip'
                        : 'dz-slider__tip-hidden'
                    }
                  >
                    {formatted => formatted[index]}
                  </Base.Value>
                )}
              </Base.Thumb>
            ))}
          </Base.Track>
        </Base.Control>
        {showValue ? (
          <Base.Value className="dz-slider__value">
            {formatValue
              ? (_formatted: readonly string[], values: readonly number[]) =>
                  formatValue(values)
              : undefined}
          </Base.Value>
        ) : null}
      </div>
    </Base.Root>
  )
}

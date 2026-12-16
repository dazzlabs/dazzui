import { Button } from './button'
import { Menu } from './menu'
import { Popover } from './popover'

export interface FontChoice {
  family: string
  size: number
  weight: 'regular' | 'bold'
}
export interface FontPickerProps {
  value: FontChoice
  onValueChange: (value: FontChoice) => void
  /** Family names available to the application. */
  families: readonly string[]
  sizes?: readonly number[]
}

export function FontPicker({
  value,
  onValueChange,
  families,
  sizes = [12, 14, 16, 18, 20, 24],
}: FontPickerProps) {
  const options = sizes.filter(size => size > 0)
  const weightLabel = (weight: FontChoice['weight']) =>
    weight === 'regular' ? 'Regular' : 'Bold'
  const sizeLabel = value.size + ' pt'
  return (
    <Popover
      align="start"
      className="dz-font-picker__panel"
      trigger={
        <Button
          variant="outlined"
          tint="neutral"
          disabled={!families.length}
          className="dz-font-picker"
        >
          <span className="dz-font-picker__preview">
            <span
              aria-hidden
              style={{
                fontFamily: value.family,
                fontSize: Math.min(20, Math.max(1, value.size)),
                fontWeight: value.weight === 'bold' ? 700 : 400,
              }}
            >
              Aa
            </span>
            <span>{value.family}</span>
            <span>{weightLabel(value.weight)}</span>
            <span>{sizeLabel}</span>
          </span>
        </Button>
      }
    >
      {families.map(family => {
        const active = family === value.family
        return (
          <Button
            key={family}
            size="small"
            aria-pressed={active}
            variant={active ? 'tinted' : 'plain'}
            tint={active ? 'primary' : 'neutral'}
            onClick={() => onValueChange({ ...value, family })}
          >
            <span style={{ fontFamily: family }}>{family}</span>
          </Button>
        )
      })}
      <div className="dz-font-picker__settings">
        {(['regular', 'bold'] as const).map(weight => {
          const active = weight === value.weight
          return (
            <Button
              key={weight}
              size="small"
              aria-pressed={active}
              variant={active ? 'tinted' : 'plain'}
              tint={active ? 'primary' : 'neutral'}
              onClick={() => onValueChange({ ...value, weight })}
            >
              {weightLabel(weight)}
            </Button>
          )
        })}
        <Menu
          trigger={
            <Button size="small" disabled={!options.length}>
              {sizeLabel}
            </Button>
          }
          items={options.map(size => ({
            label: String(size),
            checked: value.size === size,
            onSelect: () => onValueChange({ ...value, size }),
          }))}
        />
      </div>
    </Popover>
  )
}

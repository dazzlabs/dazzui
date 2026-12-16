import { Dismiss12Regular } from '@fluentui/react-icons'
import { Button } from './button'
import { IconButton } from './icon-button'
import { Menu } from './menu'

/** Names identify fields. Only fields with a finite, nonempty domain can be added. */
export interface FilterField {
  name: string
  values: readonly string[]
  operators?: readonly string[]
}
export interface FilterCondition {
  id: string
  field: string
  operation: string
  value: string
}
export interface FilterBarProps {
  fields: readonly FilterField[]
  filters: readonly FilterCondition[]
  onFiltersChange: (filters: FilterCondition[]) => void
}
const defaults = ['is', 'is not']
export function FilterBar({
  fields,
  filters,
  onFiltersChange,
}: FilterBarProps) {
  const available = fields.filter(
    f => f.values.length && (f.operators ?? defaults).length
  )
  function change(id: string, patch: Partial<Omit<FilterCondition, 'id'>>) {
    onFiltersChange(filters.map(f => (f.id === id ? { ...f, ...patch } : f)))
  }
  function choose(name: string, current?: FilterCondition) {
    const field = available.find(f => f.name === name)
    if (!field || current?.field === name) return
    const first = {
      field: name,
      operation: (field.operators ?? defaults)[0]!,
      value: field.values[0]!,
    }
    if (current) change(current.id, first)
    else onFiltersChange([...filters, { ...first, id: crypto.randomUUID() }])
  }
  function part(
    label: string,
    value: string,
    options: readonly string[],
    select: (value: string) => void
  ) {
    return (
      <Menu
        align="start"
        trigger={
          <Button
            aria-label={label + ': ' + value}
            variant="plain"
            tint="neutral"
            size="small"
            disabled={!options.length}
          >
            {value}
          </Button>
        }
        items={options.map(option => ({
          label: option,
          checked: option === value,
          onSelect: () => select(option),
        }))}
      />
    )
  }
  return (
    <div className="dz-filter-bar" role="group" aria-label="Filters">
      {filters.map(filter => {
        const field = available.find(f => f.name === filter.field)
        return (
          <div
            key={filter.id}
            className="dz-filter-bar__chip"
            role="group"
            aria-label={filter.field}
          >
            {part(
              'Field',
              filter.field,
              available.map(f => f.name),
              name => choose(name, filter)
            )}
            <span aria-hidden>·</span>
            {part(
              'Operator',
              filter.operation,
              field ? (field.operators ?? defaults) : [],
              operation => change(filter.id, { operation })
            )}
            <span aria-hidden>·</span>
            {part('Value', filter.value, field?.values ?? [], value =>
              change(filter.id, { value })
            )}
            <IconButton
              label={'Remove ' + filter.field}
              size="small"
              onClick={() =>
                onFiltersChange(filters.filter(f => f.id !== filter.id))
              }
            >
              <Dismiss12Regular />
            </IconButton>
          </div>
        )
      })}
      <Menu
        align="start"
        items={available.map(f => ({
          label: f.name,
          onSelect: () => choose(f.name),
        }))}
        trigger={
          <Button
            size="small"
            variant="outlined"
            tint="neutral"
            disabled={!available.length}
          >
            + Filter
          </Button>
        }
      />
    </div>
  )
}

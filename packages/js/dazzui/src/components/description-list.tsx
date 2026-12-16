import { Checkmark16Regular, Copy16Regular } from '@fluentui/react-icons'
import { useEffect, useState, type ComponentPropsWithoutRef } from 'react'
import { cx } from '../lib/cx'
import { CODE_COPY_FEEDBACK_MS } from '../generated/runtime'
import { IconButton } from './icon-button'

export interface DescriptionItem {
  label: string
  value: string
  mono?: boolean
  copyable?: boolean
}
export interface DescriptionListProps extends ComponentPropsWithoutRef<'dl'> {
  items: readonly DescriptionItem[]
  columns?: number
  vertical?: boolean
  bordered?: boolean
}
function CopyValue({ label, value }: DescriptionItem) {
  const [tick, setTick] = useState(0)
  useEffect(() => {
    if (!tick) return
    const timer = setTimeout(() => setTick(0), CODE_COPY_FEEDBACK_MS)
    return () => clearTimeout(timer)
  }, [tick])
  return (
    <IconButton
      size="small"
      label={tick ? 'Copied' : 'Copy ' + label}
      onClick={async () => {
        try {
          if (!navigator.clipboard) return
          await navigator.clipboard.writeText(value)
          setTick(n => n + 1)
        } catch {
          /* Keep the value selectable when clipboard permission is denied. */
        }
      }}
    >
      {tick ? <Checkmark16Regular /> : <Copy16Regular />}
    </IconButton>
  )
}
export function DescriptionList({
  items,
  columns = 1,
  vertical = false,
  bordered = false,
  className,
  style,
  ...props
}: DescriptionListProps) {
  const count = Math.min(
    Math.max(1, Math.trunc(columns) || 1),
    items.length || 1
  )
  return (
    <dl
      {...props}
      className={cx('dz-description-list', className)}
      data-vertical={vertical}
      data-bordered={bordered}
      style={{
        gridTemplateColumns: 'repeat(' + count + ', minmax(0, 1fr))',
        ...style,
      }}
    >
      {items.map((item, index) => (
        <div key={index}>
          <dt>{item.label}</dt>
          <dd data-mono={item.mono}>
            <span>{item.value}</span>
            {item.copyable && <CopyValue key={item.value} {...item} />}
          </dd>
        </div>
      ))}
    </dl>
  )
}

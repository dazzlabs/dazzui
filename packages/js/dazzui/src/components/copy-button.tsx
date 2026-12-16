import { Checkmark16Regular, Copy16Regular } from '@fluentui/react-icons'
import { useEffect, useState } from 'react'
import { CODE_COPY_FEEDBACK_MS } from '../generated/runtime'
import { Button } from './button'
import { Icon } from './icon'
import { IconButton } from './icon-button'

export interface CopyButtonProps {
  value: string
  showLabel?: boolean
  disabled?: boolean
  /** A host clipboard bridge can replace the web API. Reject to decline. */
  writeText?: (text: string) => Promise<void>
  onCopyError?: (error: unknown) => void
}
export function CopyButton({
  value,
  showLabel,
  disabled,
  writeText,
  onCopyError,
}: CopyButtonProps) {
  const [receipt, setReceipt] = useState<{ value: string }>()
  useEffect(() => {
    if (!receipt) return
    const timer = setTimeout(() => setReceipt(undefined), CODE_COPY_FEEDBACK_MS)
    return () => clearTimeout(timer)
  }, [receipt])
  async function copy() {
    try {
      if (writeText) await writeText(value)
      else await navigator.clipboard.writeText(value)
      setReceipt({ value })
    } catch (error) {
      setReceipt(undefined)
      onCopyError?.(error)
    }
  }
  const copied = receipt?.value === value
  const label = copied ? 'Copied' : 'Copy'
  const Glyph = copied ? Checkmark16Regular : Copy16Regular
  return showLabel ? (
    <Button disabled={disabled} onClick={copy}>
      <Icon icon={Glyph} />
      {label}
    </Button>
  ) : (
    <IconButton disabled={disabled} label={label} onClick={copy}>
      <Glyph />
    </IconButton>
  )
}

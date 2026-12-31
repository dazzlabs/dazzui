import { useEffect, useState } from 'react'
import { CODE_COPY_FEEDBACK_MS } from '../generated/runtime'
import { Button } from './button'
import { Icon, useIcon } from './icon'
import { IconButton } from './icon-button'

export interface CopyButtonLabels {
  /** Idle label and tooltip before copying. Defaults to `'Copy'`. */
  copy: string
  /** Feedback label and tooltip after copying. Defaults to `'Copied'`. */
  copied: string
}

export interface CopyButtonProps {
  value: string
  showLabel?: boolean
  disabled?: boolean
  /** Idle label and tooltip. Overrides `labels.copy`; defaults to `'Copy'`. */
  label?: string
  /** Feedback label and tooltip after copying. Overrides `labels.copied`; defaults to `'Copied'`. */
  copiedLabel?: string
  /** Localized idle and copied labels. */
  labels?: Partial<CopyButtonLabels>
  /** A host clipboard bridge can replace the web API. Reject to decline. */
  writeText?: (text: string) => Promise<void>
  onCopyError?: (error: unknown) => void
}
export function CopyButton({
  value,
  showLabel,
  disabled,
  label: labelProp,
  copiedLabel: copiedLabelProp,
  labels,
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
  const copyText = labelProp ?? labels?.copy ?? 'Copy'
  const copiedText = copiedLabelProp ?? labels?.copied ?? 'Copied'
  const label = copied ? copiedText : copyText
  const Glyph = useIcon(copied ? 'check' : 'copy')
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

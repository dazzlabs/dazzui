import { Dismiss12Regular } from '@fluentui/react-icons'
import { useRef, useState, type ReactNode } from 'react'
import { Button } from './button'
import { Icon, type IconGlyph } from './icon'
import { IconButton } from './icon-button'
import { Progress } from './progress'

export interface FilePickerProps {
  multiple?: boolean
  extensions?: readonly string[]
  disabled?: boolean
  onSelect: (files: File[]) => void | Promise<void>
}
export interface FileTriggerProps extends FilePickerProps {
  directory?: boolean
  children: ReactNode
}

/** The same post-selection filter applies to drops and panel results. */
function usePicker(
  { multiple, extensions = [], disabled, onSelect }: FilePickerProps,
  directory = false
) {
  const input = useRef<HTMLInputElement>(null)
  const allowed = extensions
    .map(ext => ext.trim().replace(/^\./, '').toLowerCase())
    .filter(Boolean)
  const select = (files: File[]) => {
    if (disabled) return
    const accepted = files.filter(
      file =>
        !allowed.length ||
        allowed.some(ext => file.name.toLowerCase().endsWith('.' + ext))
    )
    if (accepted.length)
      void onSelect(multiple || directory ? accepted : accepted.slice(0, 1))
  }
  return {
    open: () => input.current?.click(),
    select,
    input: (
      <input
        type="file"
        hidden
        ref={input}
        disabled={disabled}
        multiple={multiple}
        {...(directory ? { webkitdirectory: '' } : {})}
        accept={allowed.map(ext => '.' + ext).join(',') || undefined}
        onChange={e => {
          const files = Array.from(e.currentTarget.files ?? [])
          e.currentTarget.value = ''
          select(files)
        }}
      />
    ),
  }
}

export function FileTrigger({
  children,
  directory,
  ...props
}: FileTriggerProps) {
  const picker = usePicker(props, directory)
  return (
    <>
      {picker.input}
      <Button type="button" disabled={props.disabled} onClick={picker.open}>
        {children}
      </Button>
    </>
  )
}

export interface FileDropzoneProps extends FilePickerProps {
  icon?: IconGlyph
  label?: string
  detail?: string
}

export function FileDropzone({
  label = 'Drop files or click to choose',
  detail,
  icon,
  ...props
}: FileDropzoneProps) {
  const picker = usePicker(props)
  const [targeted, setTargeted] = useState(false)
  return (
    <>
      {picker.input}
      <button
        type="button"
        data-tint="primary"
        className="dz-file-dropzone"
        data-targeted={(!props.disabled && targeted) || undefined}
        disabled={props.disabled}
        onClick={picker.open}
        onDragOver={e => {
          if (!e.dataTransfer.types.includes('Files')) return
          e.preventDefault()
          e.dataTransfer.dropEffect = props.disabled ? 'none' : 'copy'
          setTargeted(!props.disabled)
        }}
        onDragLeave={() => setTargeted(false)}
        onDrop={e => {
          e.preventDefault()
          setTargeted(false)
          const files = Array.from(e.dataTransfer.items).flatMap(item => {
            if (item.kind !== 'file' || item.webkitGetAsEntry?.()?.isDirectory)
              return []
            const file = item.getAsFile()
            return file ? [file] : []
          })
          picker.select(files)
        }}
      >
        {icon && <Icon icon={icon} size="var(--icon-large)" />}
        <span>{label}</span>
        {detail && <small>{detail}</small>}
      </button>
    </>
  )
}

export interface FileItemProps {
  /** Choose a document glyph for the attachment type. */
  icon: IconGlyph
  name: string
  /** Localized, formatted size. */
  size: string
  /** Percentage in the range 0–100. Omit when complete. */
  progress?: number
  onRemove?: () => void
}

export function FileItem({
  icon,
  name,
  size,
  progress,
  onRemove,
}: FileItemProps) {
  return (
    <div className="dz-file-item">
      <Icon icon={icon} />
      <div>
        <div className="dz-file-item__metadata">
          <span title={name}>{name}</span>
          <span>{size}</span>
        </div>
        {progress !== undefined && (
          <Progress size="small" value={progress} aria-label={name} />
        )}
      </div>
      {onRemove && (
        <IconButton size="small" label={'Remove ' + name} onClick={onRemove}>
          <Dismiss12Regular />
        </IconButton>
      )}
    </div>
  )
}

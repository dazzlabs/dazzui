import { useState, type ReactNode } from 'react'
import { Button } from './button'
import {
  Dialog,
  DialogBody,
  DialogClose,
  DialogHeader,
  DialogFooter,
  type DialogProps,
} from './dialog'
import { KeyCap } from './key-cap'
import { Popover, type PopoverProps } from './popover'
import { Spinner } from './spinner'
import { Step, StepList } from './step-list'
import { TextField } from './text-field'

export interface PopconfirmProps {
  trigger: PopoverProps['trigger']
  title: string
  description?: string
  confirmLabel?: string
  onConfirm: () => void
}
export function Popconfirm({
  trigger,
  title,
  description,
  confirmLabel = 'Confirm',
  onConfirm,
}: PopconfirmProps) {
  const [open, setOpen] = useState(false)
  return (
    <Popover
      open={open}
      onOpenChange={setOpen}
      trigger={trigger}
      title={title}
      description={description}
      width={268}
    >
      <div className="dz-guidance-actions">
        <Button onClick={() => setOpen(false)}>Cancel</Button>
        <Button
          variant="filled"
          tint="danger"
          onClick={() => {
            setOpen(false)
            onConfirm()
          }}
        >
          {confirmLabel}
        </Button>
      </div>
    </Popover>
  )
}

export interface TeachingTipProps {
  trigger: PopoverProps['trigger']
  steps: readonly { title: string; description: string }[]
  onSkip?: () => void
  onFinish?: () => void
}
export function TeachingTip({
  trigger,
  steps,
  onSkip,
  onFinish,
}: TeachingTipProps) {
  const [open, setOpen] = useState(false)
  const [index, setIndex] = useState(0)
  const page = steps[index]
  if (!page) return trigger
  const last = index === steps.length - 1
  return (
    <Popover
      trigger={trigger}
      title={page.title}
      description={page.description}
      width={272}
      className="dz-teaching-tip"
      open={open}
      onOpenChange={next => {
        if (next) setIndex(0)
        setOpen(next)
      }}
    >
      <div className="dz-guidance-actions">
        <span aria-live="polite">
          {index + 1} / {steps.length}
        </span>
        <Button
          variant="plain"
          onClick={() => {
            setOpen(false)
            onSkip?.()
          }}
        >
          Skip
        </Button>
        <Button
          variant="filled"
          onClick={() => {
            if (last) {
              setOpen(false)
              onFinish?.()
            } else setIndex(index + 1)
          }}
        >
          {last ? 'Done' : 'Next'}
        </Button>
      </div>
    </Popover>
  )
}

export interface WizardProps {
  steps: readonly {
    label: string
    content: ReactNode
    validate?: () => string | undefined
  }[]
  onFinish: () => void
}
export function Wizard({ steps, onFinish }: WizardProps) {
  const [index, setIndex] = useState(0)
  const [error, setError] = useState<string>()
  const page = steps[index]
  if (!page) return null
  const last = index === steps.length - 1
  return (
    <section className="dz-wizard">
      <StepList>
        {steps.map(({ label }, i) => (
          <Step
            key={i}
            label={label}
            status={i === index ? 'active' : i < index ? 'done' : 'idle'}
          />
        ))}
      </StepList>
      <div key={index}>{page.content}</div>
      {error && <div role="alert">{error}</div>}
      <div className="dz-guidance-actions">
        <Button
          disabled={!index}
          onClick={() => {
            setError(undefined)
            setIndex(index - 1)
          }}
        >
          Back
        </Button>
        <Button
          variant="filled"
          onClick={() => {
            const message = page.validate?.()
            setError(message)
            if (!message) {
              if (last) onFinish()
              else setIndex(index + 1)
            }
          }}
        >
          {last ? 'Finish' : 'Next'}
        </Button>
      </div>
    </section>
  )
}

export interface LoadingOverlayProps {
  busy: boolean
  label?: string
  children: ReactNode
}
export function LoadingOverlay({
  busy,
  label = 'Loading',
  children,
}: LoadingOverlayProps) {
  return (
    <div className="dz-loading-overlay">
      <div
        ref={node => {
          if (node) node.inert = busy
        }}
        aria-busy={busy}
      >
        {children}
      </div>
      {busy && (
        <div role="status">
          <span>
            <Spinner label={label} />
            {label}
          </span>
        </div>
      )}
    </div>
  )
}

export interface ShortcutGroup {
  title: string
  items: readonly { label: string; keys: readonly string[] }[]
}
export interface ShortcutsDialogProps extends Pick<
  DialogProps,
  'trigger' | 'open' | 'onOpenChange'
> {
  groups: readonly ShortcutGroup[]
}
export function ShortcutsDialog({
  groups,
  trigger,
  open,
  onOpenChange,
}: ShortcutsDialogProps) {
  const [query, setQuery] = useState('')
  const [visible, setVisible] = useState(false)
  const results = groups
    .map(({ title, items }) => ({
      title,
      items: items.filter(({ label, keys }) =>
        [title, label, ...keys]
          .join(' ')
          .toLowerCase()
          .includes(query.trim().toLowerCase())
      ),
    }))
    .filter(g => g.items.length)
  return (
    <Dialog
      width={380}
      trigger={trigger}
      open={open ?? visible}
      onOpenChange={(next, event) => {
        setVisible(next)
        if (next) setQuery('')
        onOpenChange?.(next, event)
      }}
    >
      <DialogHeader title="Keyboard shortcuts" />
      <DialogBody>
        <div className="dz-shortcuts">
          <TextField
            aria-label="Search shortcuts"
            placeholder="Search shortcuts"
            value={query}
            onChange={e => setQuery(e.currentTarget.value)}
          />
          <div>
            {results.map(({ title, items }) => (
              <section key={title}>
                <strong>{title}</strong>
                {items.map(({ label, keys }) => (
                  <div key={label}>
                    <span>{label}</span>
                    {keys.map((key, i) => (
                      <KeyCap key={i}>{key}</KeyCap>
                    ))}
                  </div>
                ))}
              </section>
            ))}
            {!results.length && <span role="status">No shortcuts found</span>}
          </div>
        </div>
      </DialogBody>
      <DialogFooter>
        <DialogClose render={<Button>Done</Button>} />
      </DialogFooter>
    </Dialog>
  )
}

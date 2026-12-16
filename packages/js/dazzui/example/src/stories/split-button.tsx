import { useState } from 'react'
import {
  Button,
  ButtonGroup,
  type ButtonVariant,
  SplitButton,
  Tooltip,
} from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'

export const portable = false
const variants: ButtonVariant[] = [
  'filled',
  'normal',
  'outlined',
  'tinted',
  'recessed',
  'plain',
]
function Send({
  variant,
  disabled = false,
}: {
  variant?: ButtonVariant
  disabled?: boolean
}) {
  const [action, setAction] = useState('Send')
  return (
    <SplitButton
      variant={variant}
      disabled={disabled}
      onClick={() => setAction('Sent')}
      items={[
        { label: 'Send later', onSelect: () => setAction('Scheduled') },
        { label: 'Save draft', onSelect: () => setAction('Saved') },
      ]}
    >
      {action}
    </SplitButton>
  )
}
function Busy() {
  const [loading, setLoading] = useState(false)
  return (
    <ButtonGroup>
      <Button loading={loading} onClick={() => setLoading(true)}>
        Synchronize
      </Button>
      <Button onClick={() => setLoading(false)}>Cancel</Button>
    </ButtonGroup>
  )
}
function Commands({ vertical = false }) {
  return (
    <ButtonGroup
      aria-label="Repository"
      orientation={vertical ? 'vertical' : 'horizontal'}
    >
      {['Pull', 'Push', 'Fetch'].map(label => (
        <Button key={label} variant="normal">
          {label}
        </Button>
      ))}
    </ButtonGroup>
  )
}
export default {
  id: 'split-button',
  name: 'SplitButton',
  summary: 'Pair a primary command with a menu or join related actions.',
  Preview: () => <Send />,
  examples: [
    {
      title: 'Variants',
      Demo: () => (
        <div
          style={{ display: 'flex', gap: 'var(--spacing-3)', flexWrap: 'wrap' }}
        >
          {variants.map(v => (
            <Send key={v} variant={v} />
          ))}
        </div>
      ),
    },
    { title: 'Disabled', Demo: () => <Send disabled /> },
    { title: 'Horizontal', Demo: () => <Commands /> },
    { title: 'Vertical', Demo: () => <Commands vertical /> },
    { title: 'Loading', Demo: Busy },
    {
      title: 'Focusable when disabled',
      Demo: () => (
        <Tooltip label="Connect to continue">
          <Button disabled focusableWhenDisabled>
            Publish
          </Button>
        </Tooltip>
      ),
    },
  ],
} satisfies Story

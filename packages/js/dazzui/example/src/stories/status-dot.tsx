import { Avatar, Indicator, StatusDot } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const story: Story = {
  id: 'status-dot',
  name: 'StatusDot',
  summary: 'Indicate status without resizing the host.',
  Preview: () => (
    <Indicator status="success" label="Online">
      <Avatar name="Mira Chen" />
    </Indicator>
  ),
  examples: [
    {
      title: 'Semantic colors',
      Demo: () => (
        <div style={{ display: 'flex', gap: 'var(--spacing-3)' }}>
          {(
            ['neutral', 'primary', 'success', 'warning', 'danger'] as const
          ).map(status => (
            <StatusDot key={status} status={status} label={status} />
          ))}
        </div>
      ),
    },
    {
      title: 'Busy',
      Demo: () => (
        <Indicator status="primary" label="Busy" busy>
          <Avatar name="Mira Chen" />
        </Indicator>
      ),
    },
  ],
}
export default story

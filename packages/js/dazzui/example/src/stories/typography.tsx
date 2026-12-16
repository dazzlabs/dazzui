import { Heading, Text } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const message = 'Changes are saved locally until the connection is restored.'
const story: Story = {
  id: 'typography',
  name: 'Typography',
  summary: 'Use the theme’s body and headline styles.',
  Preview: () => <Heading>Workspace</Heading>,
  examples: [
    {
      title: 'Body sizes and tones',
      Demo: () => (
        <div style={{ display: 'grid', gap: 'var(--spacing-1)' }}>
          <Text size="large">Local changes</Text>
          <Text tone="secondary">Last saved today</Text>
          <Text size="small" tone="muted">
            Pending sync
          </Text>
          <Text tone="danger">Connection lost</Text>
        </div>
      ),
    },
    {
      title: 'Tabular numbers',
      Demo: () => <Text tabularNums>01:34:27 • 12,480</Text>,
    },
    {
      title: 'Truncate',
      Demo: () => (
        <Text truncate style={{ width: 160 }}>
          {message}
        </Text>
      ),
    },
    {
      title: 'Two lines',
      Demo: () => (
        <Text lineClamp={2} style={{ width: 160 }}>
          {message}
        </Text>
      ),
    },
    {
      title: 'Large heading',
      Demo: () => (
        <Heading size="large" level={1}>
          Workspace
        </Heading>
      ),
    },
    {
      title: 'Small heading',
      Demo: () => (
        <Heading size="small" level={3}>
          Workspace
        </Heading>
      ),
    },
  ],
}
export default story

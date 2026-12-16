import { CopyButton } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const story: Story = {
  id: 'copy-button',
  name: 'CopyButton',
  summary: 'Confirm clipboard writes for a short time.',
  Preview: () => <CopyButton value="atlas" />,
  examples: [
    { title: 'Labeled', Demo: () => <CopyButton value="atlas" showLabel /> },
    {
      title: 'Unavailable',
      Demo: () => <CopyButton value="atlas" showLabel disabled />,
    },
  ],
}
export default story

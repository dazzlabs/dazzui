import { DescriptionList } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const items = [
  { label: 'Project', value: 'Atlas' },
  { label: 'Branch', value: 'main', mono: true },
  { label: 'Revision', value: '8df2b03', mono: true, copyable: true },
  { label: 'Author', value: 'Mira Chen' },
]
const story: Story = {
  id: 'description-list',
  name: 'DescriptionList',
  summary: 'Read and copy metadata from a detail pane.',
  Preview: () => (
    <DescriptionList style={{ width: 280 }} items={items} bordered />
  ),
  examples: [
    {
      title: 'Unframed',
      Demo: () => <DescriptionList style={{ width: 280 }} items={items} />,
    },
    {
      title: 'Stacked labels in two columns',
      Demo: () => (
        <DescriptionList
          style={{ width: 320 }}
          items={items}
          bordered
          vertical
          columns={2}
        />
      ),
    },
  ],
}
export default story

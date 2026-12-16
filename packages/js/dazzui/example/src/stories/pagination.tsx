import { Pagination } from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'
export const portable = false
function Results() {
  const [page, setPage] = useState(7)
  return (
    <Pagination total={356} pageCount={18} page={page} onPageChange={setPage} />
  )
}
const story: Story = {
  id: 'pagination',
  name: 'Pagination',
  summary: 'Move through a paged query result.',
  Preview: Results,
  examples: [
    { title: 'First page', Demo: () => <Pagination pageCount={18} /> },
    {
      title: 'Last page',
      Demo: () => <Pagination pageCount={18} defaultPage={18} />,
    },
    {
      title: 'Compact',
      Demo: () => <Pagination pageCount={18} defaultPage={7} compact />,
    },
    { title: 'Short result', Demo: () => <Pagination pageCount={4} /> },
    {
      title: 'Empty result',
      Demo: () => <Pagination total={0} pageCount={0} />,
    },
  ],
}
export default story

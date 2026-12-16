import { TokenField, type TokenFieldProps } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'

export const portable = false

const options = ['Design', 'Engineering', 'Research', 'Product', 'Support']
function Teams(props: TokenFieldProps) {
  return (
    <div style={{ width: 320 }}>
      <TokenField
        options={options}
        label="Teams"
        placeholder="Add teams…"
        {...props}
      />
    </div>
  )
}

export default {
  id: 'token-field',
  name: 'TokenField',
  summary: 'Choose multiple labels or paste a list of new ones.',
  Preview: () => <Teams defaultValue={options.slice(0, 2)} />,
  examples: [
    { title: 'Choose from the list', Demo: () => <Teams /> },
    {
      title: 'Enter or paste labels',
      Demo: () => <Teams creatable defaultValue={['Design']} />,
    },
    {
      title: 'Expand on focus',
      Demo: () => <Teams maxVisible={2} defaultValue={options} />,
    },
    {
      title: 'Error',
      Demo: () => <Teams state="error" defaultValue={['Research']} />,
    },
    {
      title: 'Disabled',
      Demo: () => <Teams disabled defaultValue={['Engineering', 'Product']} />,
    },
  ],
} satisfies Story

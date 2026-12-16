import { useState } from 'react'
import { PasswordField } from '@dazzlabs/dazzui'
import type { Story } from '../lib/story'
export const portable = false
const demo = {
  placeholder: 'Password',
  'aria-label': 'Password',
  defaultValue: 'sample-42',
  style: { width: 300 },
}
function Controlled() {
  const [visible, setVisible] = useState(true)
  return (
    <PasswordField
      {...demo}
      autoComplete="new-password"
      visible={visible}
      onVisibleChange={setVisible}
    />
  )
}
export default {
  id: 'password-field',
  name: 'PasswordField',
  summary: 'Secure entry with a disclosure button and a Caps Lock hint.',
  Preview: () => <PasswordField {...demo} />,
  examples: [
    { title: 'Empty', Demo: () => <PasswordField {...demo} defaultValue="" /> },
    { title: 'Revealed', Demo: Controlled },
    { title: 'Error', Demo: () => <PasswordField {...demo} state="error" /> },
    { title: 'Disabled', Demo: () => <PasswordField {...demo} disabled /> },
    { title: 'Compact', Demo: () => <PasswordField {...demo} size="small" /> },
    { title: 'Large', Demo: () => <PasswordField {...demo} size="large" /> },
  ],
} satisfies Story

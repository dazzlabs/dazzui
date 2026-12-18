import { Checkbox, CheckboxGroup } from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { StoryExtension } from '../../lib/story'

const CHANNELS = ['email', 'desktop', 'mobile']

function ParentGroup() {
  const [value, setValue] = useState<string[]>(['email', 'desktop'])
  return (
    <CheckboxGroup
      aria-label="Notification channels"
      allValues={CHANNELS}
      value={value}
      onValueChange={setValue}
    >
      <Checkbox parent>All channels</Checkbox>
      <Checkbox name="email">Email digest</Checkbox>
      <Checkbox name="desktop">Desktop alerts</Checkbox>
      <Checkbox name="mobile">Mobile push</Checkbox>
    </CheckboxGroup>
  )
}

const story: StoryExtension = {
  id: 'checkbox',
  examples: [
    {
      title: 'Group with parent toggle',
      note: 'Pressing the parent checkbox toggles all siblings and tracks mixed state automatically.',
      Demo: ParentGroup,
    },
  ],
}

export default story

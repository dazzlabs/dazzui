import {
  PreferenceRow,
  Preferences,
  PreferenceSection,
  type PreferenceSectionVariant,
  Select,
  Switch,
} from '@dazzlabs/dazzui'

import { Col } from '../../components/stage'
import type { StoryExtension } from '../../lib/story'

const VARIANTS: { value: PreferenceSectionVariant; label: string }[] = [
  { value: 'auto', label: 'Auto' },
  { value: 'grouped', label: 'Grouped' },
  { value: 'plain', label: 'Plain' },
  { value: 'card', label: 'Card' },
]

const PREVIEWS = [
  { value: 'always', label: 'Always' },
  { value: 'unlocked', label: 'When unlocked' },
  { value: 'never', label: 'Never' },
]

const extension: StoryExtension = {
  id: 'preferences',
  platforms: ['swiftui'],
  examples: [
    {
      title: 'Section variants',
      note: 'Auto follows the theme. Try Windows 11 to see separate cards in Auto while Grouped keeps the rows together.',
      Demo: () => (
        <Col width="32rem">
          <Preferences>
            {VARIANTS.map(variant => (
              <PreferenceSection
                key={variant.value}
                label={variant.label}
                variant={variant.value}
              >
                <PreferenceRow
                  title="Play a sound"
                  subtitle="When a new message arrives"
                >
                  <Switch
                    defaultChecked
                    aria-label={`${variant.label} sound`}
                  />
                </PreferenceRow>
                <PreferenceRow title="Show previews">
                  <Select
                    size="small"
                    options={PREVIEWS}
                    defaultValue="always"
                    aria-label={`${variant.label} previews`}
                  />
                </PreferenceRow>
              </PreferenceSection>
            ))}
          </Preferences>
        </Col>
      ),
    },
  ],
}

export default extension

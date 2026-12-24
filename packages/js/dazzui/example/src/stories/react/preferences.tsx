import {
  PreferenceRow,
  Preferences,
  PreferenceSection,
  PreferenceThemeSwatches,
  Switch,
} from '@dazzlabs/dazzui'

import { Col } from '../../components/stage'
import type { StoryExtension } from '../../lib/story'

// The native ports resolve each swatch's own palette from their token tables.

const THEMES = [
  { value: 'lime', label: 'Lime' },
  { value: 'cobalt', label: 'Cobalt' },
  { value: 'frost', label: 'Frost' },
  { value: 'graphite', label: 'Graphite' },
  { value: 'ember', label: 'Ember' },
  { value: 'nocturne', label: 'Nocturne' },
]

const extension: StoryExtension = {
  id: 'preferences',
  platforms: ['flutter', 'swiftui', 'winui', 'gpui'],
  examples: [
    {
      title: 'Choosing a theme',
      note: 'Each swatch follows the page’s light or dark appearance while keeping its own family palette.',
      Demo: () => (
        <Col width="32rem">
          <Preferences>
            <PreferenceSection label="Appearance">
              <PreferenceRow title="Theme">
                <PreferenceThemeSwatches
                  aria-label="Theme"
                  options={THEMES}
                  defaultValue="lime"
                />
              </PreferenceRow>
              <PreferenceRow title="Follow the system">
                <Switch defaultChecked aria-label="Follow the system" />
              </PreferenceRow>
            </PreferenceSection>
          </Preferences>
        </Col>
      ),
    },
  ],
}

export default extension

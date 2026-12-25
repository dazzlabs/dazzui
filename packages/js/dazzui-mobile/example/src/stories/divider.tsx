import {
  Card,
  Divider,
  NavigationBar,
  Screen,
  Text,
} from '@dazzlabs/dazzui-mobile'

import { Col, Group, Stage } from '../components/stage'
import type { Story } from '../lib/story'

function Demo() {
  return (
    <Screen bar={<NavigationBar title="Divider" />}>
      <Stage>
        <Group title="Full width">
          <Card>
            <Col>
              <Text role="headline">Primary</Text>
              <Divider />
              <Text tone="secondary" role="subheadline">
                A hairline separator that divides adjacent groups of content.
              </Text>
            </Col>
          </Card>
        </Group>
        <Group title="Inset">
          <Card>
            <Col>
              <Text>First item</Text>
              <Divider inset />
              <Text>Second item</Text>
              <Divider inset />
              <Text>Third item</Text>
            </Col>
          </Card>
        </Group>
      </Stage>
    </Screen>
  )
}

const story: Story = {
  id: 'divider',
  name: 'Divider',
  summary: 'Hairline separator between sections and rows, full width or inset.',
  Demo,
}

export default story

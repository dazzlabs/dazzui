import { Badge, Button, Card, CardHeader } from '@dazzlabs/dazzui'
import { Col, Text } from '../../components/stage'
import type { StoryExtension } from '../../lib/story'

const story: StoryExtension = {
  id: 'card',
  examples: [
    {
      title: 'With CardHeader',
      Demo: () => (
        <Col width="22rem">
          <Card variant="outlined">
            <CardHeader
              title="Release pipeline"
              description="Triggered on main branch tags."
              actions={
                <Button size="small" variant="recessed">
                  Configure
                </Button>
              }
            />
            <Text tone="secondary">
              Last deployment finished 14 minutes ago across 3 regions.
            </Text>
          </Card>
        </Col>
      ),
    },
    {
      title: 'Interactive and flush',
      Demo: () => (
        <Col width="18rem">
          <Card variant="outlined" interactive>
            <CardHeader
              title="Production cluster"
              actions={<Badge tint="success">Healthy</Badge>}
            />
          </Card>
        </Col>
      ),
    },
  ],
}

export default story

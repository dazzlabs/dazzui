import {
  Copy20Regular,
  Cut20Regular,
  Delete20Regular,
  Edit20Regular,
} from '@fluentui/react-icons'
import { Icon, IconButton, Tooltip, TooltipProvider } from '@dazzlabs/dazzui'
import { Row } from '../../components/stage'
import type { StoryExtension } from '../../lib/story'

const story: StoryExtension = {
  id: 'tooltip',
  examples: [
    {
      title: 'Shared group delay',
      note: 'TooltipProvider shares the opening delay so moving across sibling actions opens subsequent labels immediately.',
      Demo: () => (
        <TooltipProvider>
          <Row>
            <Tooltip label="Edit">
              <IconButton label="Edit">
                <Icon icon={Edit20Regular} />
              </IconButton>
            </Tooltip>
            <Tooltip label="Cut">
              <IconButton label="Cut">
                <Icon icon={Cut20Regular} />
              </IconButton>
            </Tooltip>
            <Tooltip label="Copy">
              <IconButton label="Copy">
                <Icon icon={Copy20Regular} />
              </IconButton>
            </Tooltip>
            <Tooltip label="Delete">
              <IconButton label="Delete">
                <Icon icon={Delete20Regular} />
              </IconButton>
            </Tooltip>
          </Row>
        </TooltipProvider>
      ),
    },
  ],
}

export default story

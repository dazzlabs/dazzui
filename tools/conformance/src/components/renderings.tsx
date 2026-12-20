import { Badge } from '@dazzlabs/dazzui'

import type { Index } from '../lib/index'
import type { Loaded, Scene } from '../lib/model'
import { Chip } from './chip'
import { SceneImage } from './scene-image'

interface Props {
  loaded: Loaded
  index: Index
  scene: Scene
  platforms: readonly string[]
}

/**
 * A scene as every side drew it, one column each, at one scale, in the
 * theme the lens holds. The reference is first and is never judged.
 */
export function Renderings({ loaded, index, scene, platforms }: Props) {
  const columns = [loaded.reference, ...platforms]
  return (
    <div
      className="g-renderings"
      style={{ '--columns': columns.length } as React.CSSProperties}
    >
      {columns.map(platform => {
        const readings = loaded.readings[platform]!
        const reference = platform === loaded.reference
        const snapshot =
          readings.snapshots?.[index.theme]?.[scene.id] ?? readings
        return (
          <figure key={platform} className="g-rendering">
            <figcaption
              className="g-rendering__head"
              title={`Collected ${snapshot.collected} at ${snapshot.commit}`}
            >
              <span className="g-rendering__title">{readings.title}</span>
              {reference ? (
                <Badge size="small" variant="outlined" tint="neutral">
                  reference
                </Badge>
              ) : (
                <Chip tally={index.scene(platform, scene)} />
              )}
            </figcaption>
            <div className="g-rendering__stage">
              <SceneImage
                loaded={loaded}
                platform={platform}
                theme={index.theme}
                scene={scene}
                alt={`${scene.title} on ${readings.title}`}
              />
            </div>
          </figure>
        )
      })}
    </div>
  )
}

import { useState } from 'react'

import { imageOf } from '../lib/data'
import type { Loaded, Scene } from '../lib/model'

interface Props {
  loaded: Loaded
  platform: string
  theme: string
  scene: Scene
  alt: string
}

export function SceneImage({ loaded, platform, theme, scene, alt }: Props) {
  const [broken, setBroken] = useState<string>()
  const data = loaded.readings[platform]!
  const src = imageOf(platform, data.scenes[theme]?.[scene.id])
  if (src && src !== broken)
    return <img src={src} alt={alt} onError={() => setBroken(src)} />
  const scope = loaded.run.scope
  const requested =
    scope?.platforms.includes(platform) &&
    scope.themes.includes(theme) &&
    scope.scenes.includes(scene.id)
  let reason = 'Not collected'
  if (src) reason = 'Image unavailable'
  else if (requested && scope)
    reason = scope.images ? 'Missing screenshot' : 'Metrics only'
  else if (data.snapshots?.[theme]?.[scene.id])
    reason = 'No screenshot recorded'
  return <span className="g-quiet">{reason}</span>
}

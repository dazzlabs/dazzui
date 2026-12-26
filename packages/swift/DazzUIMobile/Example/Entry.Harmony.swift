#if canImport(SwiftArkUI)
import DazzUIMobile
import SwiftArkUI

func makeArkUISession() -> ArkUISession {
  let model = UnifiedGalleryModel()
  let session = ArkUISession {
    renderDazzMobileToArkUI(buildUnifiedGallery(model))
  }
  model.onChange = { [weak session] in session?.markDirty() }
  return session
}
#endif

#if canImport(SwiftCompose)
import DazzUIMobile
import SwiftCompose

func makeComposeSession() -> ComposeSession {
  let model = UnifiedGalleryModel()
  let session = ComposeSession {
    renderDazzMobileToCompose(buildUnifiedGallery(model))
  }
  model.onChange = { [weak session] in session?.markDirty() }
  return session
}
#endif

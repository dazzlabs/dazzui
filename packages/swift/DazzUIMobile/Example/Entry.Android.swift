#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import DazzUIMobile
import SwiftCompose

func makeComposeSession() -> ComposeSession {
  ComposeSession {
    UnifiedGallery(initialState: UnifiedGalleryState(showsThemeVariants: false))
  }
}
#endif

#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import DazzUIMobile
import SwiftArkUI

func makeArkUISession() -> ArkUISession {
  ArkUISession {
    UnifiedGallery()
  }
}
#endif

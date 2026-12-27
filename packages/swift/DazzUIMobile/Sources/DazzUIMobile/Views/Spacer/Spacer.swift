#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Spacer {
  public init() {}
}
#else
import SwiftUI
public typealias Spacer = SwiftUI.Spacer
#endif

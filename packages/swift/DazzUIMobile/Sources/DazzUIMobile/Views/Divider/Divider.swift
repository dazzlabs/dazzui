#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public struct Divider {
  public init() {}
}
#else
import SwiftUI
public typealias Divider = SwiftUI.Divider
#endif

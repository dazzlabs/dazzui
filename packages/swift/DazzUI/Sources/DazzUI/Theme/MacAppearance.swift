import SwiftUI

// The two Mac families opt into the same contextual controls. Sizing and
// menu presentation remain independent choices of the host.
extension Theme {
  var usesMacControls: Bool {
    name?.family == .macos27 || name?.family == .macos15
  }

  var menuRadius: CGFloat {
    usesMacControls ? vars.framePopoverRadius : vars.radiusLarge
  }
}

private struct HighlightedMenuItemKey: EnvironmentKey {
  static let defaultValue = false
}

extension EnvironmentValues {
  var isHighlightedMenuItem: Bool {
    get { self[HighlightedMenuItemKey.self] }
    set { self[HighlightedMenuItemKey.self] = newValue }
  }
}

import SwiftUI

/// How ordinary menus are presented, independently from theme and sizing.
public enum MenuPresentation: String, CaseIterable, Sendable {
  case custom
  case native

  internal var usesNativeMenus: Bool {
    self == .native && canPresentNativeMenus
  }
}

private struct MenuPresentationKey: EnvironmentKey {
  static let defaultValue = MenuPresentation.custom
}

extension EnvironmentValues {
  public var menuPresentation: MenuPresentation {
    get { self[MenuPresentationKey.self] }
    set { self[MenuPresentationKey.self] = newValue }
  }
}

extension View {
  /// Requests native menus only when a native popup can be presented.
  /// The default and search suggestions always use the custom presentation.
  public func menuPresentation(_ presentation: MenuPresentation) -> some View {
    environment(\.menuPresentation, presentation)
  }
}

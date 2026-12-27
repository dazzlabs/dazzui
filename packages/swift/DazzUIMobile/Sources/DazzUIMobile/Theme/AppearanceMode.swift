#if canImport(SwiftUI)
import SwiftUI
#endif

/// The appearance mode an app lets a user choose: following the OS, light, or dark.
public enum AppearanceMode: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
  case system
  case light
  case dark

  public var id: String { rawValue }

  #if canImport(SwiftUI)
  /// The `ColorScheme` override passed to SwiftUI, or `nil` to follow the OS.
  public var colorScheme: ColorScheme? {
    switch self {
    case .system: return nil
    case .light: return .light
    case .dark: return .dark
    }
  }
  #endif
}

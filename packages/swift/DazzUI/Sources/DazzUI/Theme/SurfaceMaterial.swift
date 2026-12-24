import SwiftUI

/// How supported controls are drawn, independently from
/// theme, sizing and menu presentation.
public enum SurfaceMaterial: String, CaseIterable, Sendable {
  /// Solid token-driven surfaces matching the shared cross-platform design.
  case standard
  /// macOS 26+ Liquid Glass for buttons, split buttons, toggles and toggle groups,
  /// selected segments and pills, interactive tags, switch and slider thumbs,
  /// checkboxes, radio buttons, single-line text, search and number fields,
  /// password fields, select and combobox controls, date and time pickers,
  /// date range triggers, shortcut recorders, one-time codes, token fields,
  /// input groups and inline editors.
  /// Falls back to ``standard`` on earlier macOS versions, non-macOS targets,
  /// and when Reduce Transparency is enabled.
  case glass

  /// Whether this runtime supports macOS 26+ Liquid Glass surfaces.
  public static var isGlassSupported: Bool {
    #if os(macOS)
      if #available(macOS 26.0, *) {
        return true
      }
      return false
    #else
      return false
    #endif
  }

  /// Materials available on the current runtime (`glass` is macOS 26+ only).
  public static var availableCases: [SurfaceMaterial] {
    isGlassSupported ? [.standard, .glass] : [.standard]
  }

  /// The material resolved for this runtime without accessibility context.
  public var effective: SurfaceMaterial {
    self == .glass && !Self.isGlassSupported ? .standard : self
  }

  internal var usesGlassEffects: Bool {
    self == .glass && Self.isGlassSupported
  }
}

private struct SurfaceMaterialKey: EnvironmentKey {
  static let defaultValue = SurfaceMaterial.standard
}

public extension EnvironmentValues {
  /// The requested control material in this subtree.
  var surfaceMaterial: SurfaceMaterial {
    get { self[SurfaceMaterialKey.self] }
    set { self[SurfaceMaterialKey.self] = newValue }
  }

  /// Whether controls can display glass after applying accessibility preferences.
  var isGlassActive: Bool {
    #if os(macOS)
      surfaceMaterial.usesGlassEffects && !accessibilityReduceTransparency
        && !accessibilityDisplayPreferences.reduceTransparency
    #else
      false
    #endif
  }
}

public extension View {
  /// Scopes surface material to this subtree. The default is `.standard`;
  /// other platforms and earlier macOS versions retain standard surfaces.
  func surfaceMaterial(_ material: SurfaceMaterial) -> some View {
    environment(\.surfaceMaterial, material)
  }
}

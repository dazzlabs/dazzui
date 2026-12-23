import Foundation
import SwiftUI

/// The active theme: which one it is, and the variables it resolved to.
///
/// Equal themes share one resolved token table: a design theme is resolved
/// once per name, a system-sized one once per name and metrics snapshot. Each
/// scale reuses a cached copy of that snapshot. A
/// `Theme(name)` rebuilt on every redraw hands the environment the same value
/// as before, and the subtree reading it is not invalidated.
public struct Theme: Sendable, Equatable {
  public let name: ThemeName?
  public let colorScheme: ColorScheme
  public let sizing: ThemeSizing
  public let variant: ThemeVariant
  private var resolved: ResolvedTheme

  /// Absolute UI scale applied after design or system sizing.
  public var scaling: CGFloat { resolved.scaling }

  /// Replaces the scale, always starting from the original sizing snapshot.
  /// Nonpositive or nonfinite values restore the unscaled snapshot.
  public func scaled(to factor: CGFloat) -> Theme {
    let scale = factor.isFinite && factor > 0 ? factor : 1
    guard scale != scaling else { return self }
    let base = resolved.base ?? resolved
    var copy = self
    copy.resolved = scale == 1 ? base : ResolvedTheme.cache.scaled(base, to: scale)
    return copy
  }

  // Each themed view captures the environment. Share the token table across
  // those captures, including the resolved system-sizing snapshot.
  public var vars: ThemeVariables {
    _read { yield resolved.variables }
  }

  public init(_ name: ThemeName) {
    self.name = name
    self.colorScheme = name.colorScheme
    self.sizing = .design
    self.variant = .tinted
    self.resolved = ResolvedTheme.cache.design(name, variant: .tinted)
  }

  public init(_ name: ThemeName, variant: ThemeVariant) {
    self.name = name
    self.colorScheme = name.colorScheme
    self.sizing = .design
    self.variant = variant
    self.resolved = ResolvedTheme.cache.design(name, variant: variant)
  }

  public init(_ name: ThemeName, scaling: CGFloat) {
    self = Theme(name).scaled(to: scaling)
  }

  @MainActor public init(
    _ name: ThemeName, sizing: ThemeSizing, variant: ThemeVariant = .tinted, scaling: CGFloat = 1
  ) {
    if sizing == .system {
      self.init(name, sizing: .system, variant: variant, metrics: SystemSizingMetrics.current())
    } else {
      self.init(name, variant: variant)
    }
    self = scaled(to: scaling)
  }

  internal init(
    _ name: ThemeName, sizing: ThemeSizing, variant: ThemeVariant = .tinted,
    metrics: SystemSizingMetrics
  ) {
    self.name = name
    self.colorScheme = name.colorScheme
    self.sizing = sizing
    self.variant = variant
    self.resolved =
      sizing == .system
      ? ResolvedTheme.cache.system(name, variant: variant, metrics)
      : ResolvedTheme.cache.design(name, variant: variant)
  }

  public init(vars: ThemeVariables, colorScheme: ColorScheme, variant: ThemeVariant = .tinted) {
    self.name = nil
    self.colorScheme = colorScheme
    self.sizing = .design
    self.variant = variant
    self.resolved = ResolvedTheme(
      vars.withVariant(variant, colorScheme: colorScheme), metrics: nil, omarchy: nil)
  }

  internal init(omarchy palette: OmarchyPalette, variant: ThemeVariant = .tinted) {
    self.name = nil
    self.colorScheme = palette.colorScheme
    self.sizing = .design
    self.variant = variant
    self.resolved = ResolvedTheme.cache.omarchy(palette, variant: variant)
  }

  /// Returns this theme wearing another variant, preserving sizing and scale.
  public func withVariant(_ variant: ThemeVariant) -> Theme {
    guard variant != self.variant else { return self }
    if let name {
      let base =
        sizing == .system
        ? Theme(
          name, sizing: .system, variant: variant,
          metrics: resolved.metrics ?? SystemSizingMetrics(
            bodyFontSize: vars.bodyMedium.size,
            controls: DazzUI.ControlSize.allCases.map {
              .init(fontSize: vars.metrics($0).content.size, height: vars.metrics($0).size)
            }))
        : Theme(name, variant: variant)
      return base.scaled(to: scaling)
    }
    if let omarchy = resolved.omarchy {
      return Theme(omarchy: omarchy, variant: variant).scaled(to: scaling)
    }
    return Theme(
      vars: (resolved.base ?? resolved).variables, colorScheme: colorScheme, variant: variant
    ).scaled(to: scaling)
  }

  public static func == (lhs: Theme, rhs: Theme) -> Bool {
    if lhs.resolved === rhs.resolved {
      return lhs.colorScheme == rhs.colorScheme && lhs.variant == rhs.variant
    }
    guard lhs.scaling == rhs.scaling, lhs.variant == rhs.variant else { return false }
    if let base = lhs.resolved.base, base === rhs.resolved.base { return true }
    if let omarchy = lhs.resolved.omarchy {
      return omarchy == rhs.resolved.omarchy && lhs.colorScheme == rhs.colorScheme
    }
    guard let name = lhs.name, name == rhs.name else { return false }
    return lhs.sizing == rhs.sizing && lhs.resolved.metrics == rhs.resolved.metrics
  }

  /// The default is Lime Light, the same theme `:root` holds.
  public static let `default` = Theme(.limeLight)
}

private final class ResolvedTheme: Sendable {
  let variables: ThemeVariables
  /// The snapshot a system-sized table was resolved against; nil for design.
  let metrics: SystemSizingMetrics?
  /// The runtime Omarchy palette this table was derived from, if any.
  let omarchy: OmarchyPalette?

  let base: ResolvedTheme?
  let scaling: CGFloat

  init(_ variables: ThemeVariables, metrics: SystemSizingMetrics?, omarchy: OmarchyPalette? = nil) {
    self.base = nil
    self.scaling = 1
    self.variables = variables
    self.metrics = metrics
    self.omarchy = omarchy
  }

  init(base: ResolvedTheme, scaling: CGFloat) {
    self.base = base
    self.scaling = scaling
    self.variables = base.variables.scaled(by: scaling)
    self.metrics = base.metrics
    self.omarchy = base.omarchy
  }

  static let cache = ResolvedThemeCache()
}

/// Resolved tables, shared by every `Theme` that resolves to the same one.
private final class ResolvedThemeCache: @unchecked Sendable {
  private struct DesignKey: Hashable {
    let name: ThemeName
    let variant: ThemeVariant
  }

  private struct SystemKey: Hashable {
    let name: ThemeName
    let variant: ThemeVariant
    let metrics: SystemSizingMetrics
  }

  private struct OmarchyKey: Hashable {
    let palette: OmarchyPalette
    let variant: ThemeVariant
  }

  /// Metrics change when the reader changes their text size, so only a
  /// handful of snapshots are ever live; the bound only stops a test sweeping
  /// scales from growing it without end.
  private static let systemLimit = 64
  private static let omarchyLimit = 64
  private static let scalingLimit = 64

  private let lock = NSLock()
  private var designTables: [DesignKey: ResolvedTheme] = [:]
  private var systemTables: [SystemKey: ResolvedTheme] = [:]
  private var omarchyTables: [OmarchyKey: ResolvedTheme] = [:]

  // Each cached value retains its base, so its identifier cannot be reused.
  private struct ScaleKey: Hashable {
    let base: ObjectIdentifier
    let factor: CGFloat
  }
  private var scaledTables: [ScaleKey: ResolvedTheme] = [:]

  func scaled(_ base: ResolvedTheme, to factor: CGFloat) -> ResolvedTheme {
    let key = ScaleKey(base: ObjectIdentifier(base), factor: factor)
    lock.lock()
    if let hit = scaledTables[key] {
      lock.unlock()
      return hit
    }
    lock.unlock()
    let made = ResolvedTheme(base: base, scaling: factor)
    lock.lock()
    defer { lock.unlock() }
    if let raced = scaledTables[key] { return raced }
    if scaledTables.count >= Self.scalingLimit { scaledTables.removeAll() }
    scaledTables[key] = made
    return made
  }

  func design(_ name: ThemeName, variant: ThemeVariant) -> ResolvedTheme {
    let key = DesignKey(name: name, variant: variant)
    lock.lock()
    if let hit = designTables[key] {
      lock.unlock()
      return hit
    }
    lock.unlock()
    let made = ResolvedTheme(
      name.variables.withVariant(variant, colorScheme: name.colorScheme), metrics: nil)
    lock.lock()
    defer { lock.unlock() }
    if let raced = designTables[key] { return raced }
    designTables[key] = made
    return made
  }

  func system(
    _ name: ThemeName, variant: ThemeVariant, _ metrics: SystemSizingMetrics
  ) -> ResolvedTheme {
    let key = SystemKey(name: name, variant: variant, metrics: metrics)
    lock.lock()
    if let hit = systemTables[key] {
      lock.unlock()
      return hit
    }
    lock.unlock()
    let made = ResolvedTheme(
      name.variables.withVariant(variant, colorScheme: name.colorScheme)
        .resolvingSystemSizing(metrics),
      metrics: metrics)
    lock.lock()
    defer { lock.unlock() }
    if let raced = systemTables[key] { return raced }
    if systemTables.count >= Self.systemLimit { systemTables.removeAll() }
    systemTables[key] = made
    return made
  }

  func omarchy(_ palette: OmarchyPalette, variant: ThemeVariant) -> ResolvedTheme {
    let key = OmarchyKey(palette: palette, variant: variant)
    lock.lock()
    if let hit = omarchyTables[key] {
      lock.unlock()
      return hit
    }
    lock.unlock()
    let made = ResolvedTheme(
      palette.themeVariables.withVariant(variant, colorScheme: palette.colorScheme),
      metrics: nil, omarchy: palette)
    lock.lock()
    defer { lock.unlock() }
    if let raced = omarchyTables[key] { return raced }
    if omarchyTables.count >= Self.omarchyLimit { omarchyTables.removeAll() }
    omarchyTables[key] = made
    return made
  }
}

private struct ThemeKey: EnvironmentKey {
  static let defaultValue = Theme.default
}

public extension EnvironmentValues {
  /// The theme this subtree is drawn in.
  var theme: Theme {
    get { self[ThemeKey.self] }
    set { self[ThemeKey.self] = newValue }
  }
}

public extension View {
  /// Scopes a theme to a subtree, the way React's `data-theme` attribute
  /// does. Themes are per-subtree, so several can sit on screen at once.
  func theme(_ name: ThemeName) -> some View {
    environment(\.theme, Theme(name))
      .environment(\.colorScheme, name.colorScheme)
  }

  /// Scopes an already-resolved theme to a subtree.
  func theme(_ theme: Theme) -> some View {
    environment(\.theme, theme)
      .environment(\.colorScheme, theme.colorScheme)
  }

  /// Applies an absolute UI scale after resolving design or live macOS sizing.
  @MainActor func theme(
    _ name: ThemeName, sizing: ThemeSizing = .design, variant: ThemeVariant = .tinted,
    scaling: CGFloat = 1
  ) -> some View {
    modifier(SystemThemeModifier(name: name, sizing: sizing, variant: variant, scaling: scaling))
  }
}

/// A separator is one *point*, whatever the display scale — the 1px the
/// token holds, drawn as written.
///
/// It used to halve on Retina, to land on one device pixel; the Nocturne
/// mockups the system is drawn to rule at a full 1px, and against them a
/// halved rule read as too thin to be a decision. Drawn control outlines use
/// `strokeControl` instead, and always did.
public extension EnvironmentValues {
  var hairline: CGFloat {
    theme.vars.strokeHairline
  }
}

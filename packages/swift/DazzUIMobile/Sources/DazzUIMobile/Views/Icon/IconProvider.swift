#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

/// Semantic identifiers for the chrome icons built into DazzUIMobile.
///
/// Every built-in icon renders through ``Icon(_:size:)``, reading the active
/// ``IconSet`` from the SwiftUI environment so a host can replace all or any
/// subset of icons with Phosphor, Lucide, asset images, or custom SwiftUI views.
public enum SystemIcon: String, CaseIterable, Hashable, Sendable {
  case arrowUpRight
  case calendar
  case check
  case chevronDown
  case chevronLeft
  case chevronRight
  case chevronUp
  case chevronsUpDown
  case clear
  case clearAll
  case close
  case copy
  case danger
  case eye
  case eyeOff
  case file
  case folder
  case info
  case minus
  case moreHorizontal
  case neutral
  case panelLeft
  case search
  case success
  case sync
  case warning
}

/// A drawing primitive inside a normalized vector glyph coordinate space.
public enum VectorCommand: Hashable, Sendable {
  case move(CGFloat, CGFloat)
  case line(CGFloat, CGFloat)
  case curve(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)
  case close
}

/// An icon graphic rendered by ``Icon``.
///
/// Hosts can construct an `IconGlyph` from any icon source they ship:
/// - A built-in semantic chrome icon resolved from ``IconProvider``: ``semantic(_:)``
/// - Any SwiftUI `Image`: ``image(_:)``
/// - A filled or stroked pure-SwiftUI vector path: ``vector(viewBox:commands:)``, ``stroke(viewBox:lineWidth:commands:)``
/// - Any custom SwiftUI `View`: ``view(id:_:)``
public struct IconGlyph: View, @unchecked Sendable {
  internal enum Storage {
    case semantic(SystemIcon)
    case image(Image)
    case vector(viewBox: CGFloat, commands: [VectorCommand])
    case stroke(viewBox: CGFloat, lineWidth: CGFloat, commands: [VectorCommand])
    case custom(id: AnyHashable?, () -> AnyView)
  }

  internal let storage: Storage

  internal init(_ storage: Storage) {
    self.storage = storage
  }

  /// A semantic chrome icon resolved from the nearest `.icons(...)` provider.
  public static func semantic(_ icon: SystemIcon) -> IconGlyph {
    IconGlyph(.semantic(icon))
  }

  /// Any SwiftUI `Image` rendered as a template glyph.
  public static func image(_ image: Image) -> IconGlyph {
    IconGlyph(.image(image))
  }

  /// A filled vector glyph defined in a square `viewBox` (for example 256 for Phosphor).
  public static func vector(viewBox: CGFloat = 256, commands: [VectorCommand]) -> IconGlyph {
    IconGlyph(.vector(viewBox: viewBox, commands: commands))
  }

  /// A stroked vector glyph defined in a square `viewBox` (for example 24 with
  /// `lineWidth: 2` for Lucide), scaled proportionally to the rendered icon size.
  public static func stroke(
    viewBox: CGFloat = 24,
    lineWidth: CGFloat = 2,
    commands: [VectorCommand]
  ) -> IconGlyph {
    IconGlyph(.stroke(viewBox: viewBox, lineWidth: lineWidth, commands: commands))
  }

  /// Any custom SwiftUI view drawn inside the icon box.
  public static func view<V: View>(
    id: AnyHashable? = nil,
    @ViewBuilder _ content: @escaping () -> V
  ) -> IconGlyph {
    IconGlyph(.custom(id: id) { AnyView(content()) })
  }

  public var body: some View {
    Icon(self)
  }
}

extension IconGlyph: Equatable {
  public static func == (lhs: IconGlyph, rhs: IconGlyph) -> Bool {
    switch (lhs.storage, rhs.storage) {
    case (.semantic(let a), .semantic(let b)):
      return a == b
    case (.image(let a), .image(let b)):
      return a == b
    case (.vector(let va, let ca), .vector(let vb, let cb)):
      return va == vb && ca == cb
    case (.stroke(let va, let la, let ca), .stroke(let vb, let lb, let cb)):
      return va == vb && la == lb && ca == cb
    case (.custom(let a, _), .custom(let b, _)):
      guard let a, let b else { return false }
      return a == b
    default:
      return false
    }
  }
}

/// Maps DazzUIMobile's semantic chrome icons to host-chosen glyphs.
///
/// Defaults to Phosphor Icons (regular weight, embedded vector paths with zero
/// external dependencies). Hosts can override all or any subset through
/// ``IconProvider`` or the `.icons(...)` view modifier; nested scopes merge
/// with their parent.
public struct IconSet: Equatable, @unchecked Sendable {
  public var id: String?
  public var overrides: [SystemIcon: IconGlyph]
  public var resolver: ((SystemIcon) -> IconGlyph?)?

  /// The built-in zero-dependency Phosphor Icons (regular) default set.
  public static let `default` = IconSet(id: "dazzui.default")

  public init(
    id: String? = nil,
    _ overrides: [SystemIcon: IconGlyph] = [:],
    resolver: ((SystemIcon) -> IconGlyph?)? = nil
  ) {
    self.id = id
    self.overrides = overrides
    self.resolver = resolver
  }

  public static func == (lhs: IconSet, rhs: IconSet) -> Bool {
    if lhs.overrides != rhs.overrides { return false }
    if (lhs.resolver == nil) != (rhs.resolver == nil) { return false }
    if lhs.resolver != nil {
      guard let lid = lhs.id, let rid = rhs.id else { return false }
      return lid == rid
    }
    return lhs.id == rhs.id
  }

  /// Resolve a semantic chrome icon, falling back to the built-in default.
  public func glyph(for icon: SystemIcon) -> IconGlyph {
    if let override = overrides[icon] { return override }
    if let resolved = resolver?(icon) { return resolved }
    return defaultSystemIconGlyph(icon)
  }

  /// Merge a child icon set on top of this set.
  public func merging(_ child: IconSet) -> IconSet {
    if child.overrides.isEmpty && child.resolver == nil {
      return self
    }
    var merged = overrides
    for (key, value) in child.overrides {
      merged[key] = value
    }
    let parentResolver = resolver
    let childResolver = child.resolver
    let combinedResolver: ((SystemIcon) -> IconGlyph?)?
    if let childResolver, let parentResolver {
      combinedResolver = { icon in childResolver(icon) ?? parentResolver(icon) }
    } else {
      combinedResolver = childResolver ?? parentResolver
    }
    let combinedID: String?
    switch (id, child.id) {
    case (let a?, let b?): combinedID = "\(a)+\(b)"
    case (let a?, nil): combinedID = a
    case (nil, let b?): combinedID = b
    case (nil, nil): combinedID = nil
    }
    return IconSet(id: combinedID, merged, resolver: combinedResolver)
  }
}

private struct IconSetKey: EnvironmentKey {
  static let defaultValue = IconSet.default
}

/// Environment key providing the default edge length (in points) for ``Icon``
/// views that do not pass an explicit `size`. Defaults to 16 pt.
public struct IconSizeKey: EnvironmentKey {
  public static let defaultValue: CGFloat = 16
}

extension EnvironmentValues {
  /// The active chrome icon set for ``Icon`` views in this subtree.
  public var iconSet: IconSet {
    get { self[IconSetKey.self] }
    set { self[IconSetKey.self] = newValue }
  }

  /// The inherited edge length used by ``Icon`` when `size` is `nil`.
  public var iconSize: CGFloat {
    get { self[IconSizeKey.self] }
    set { self[IconSizeKey.self] = newValue }
  }
}

/// Supplies host-chosen glyphs for semantic chrome icons in a subtree.
///
/// Nested providers merge with their parent, so an app can install Phosphor or
/// Lucide globally and still swap an individual icon locally.
public struct IconProvider<Content: View>: View {
  public var icons: IconSet
  @ViewBuilder public var content: () -> Content

  @Environment(\.iconSet) private var parent

  public init(_ icons: IconSet, @ViewBuilder content: @escaping () -> Content) {
    self.icons = icons
    self.content = content
  }

  public init(
    _ overrides: [SystemIcon: IconGlyph],
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.icons = IconSet(overrides)
    self.content = content
  }

  public var body: some View {
    content().environment(\.iconSet, parent.merging(icons))
  }
}

extension View {
  /// Override all or a subset of semantic chrome icons in this subtree.
  public func icons(_ overrides: [SystemIcon: IconGlyph]) -> some View {
    IconProvider(overrides) { self }
  }

  /// Install a full or partial ``IconSet`` in this subtree, merging with any
  /// enclosing `.icons(...)` provider.
  public func icons(_ set: IconSet) -> some View {
    IconProvider(set) { self }
  }

  /// Resolve semantic chrome icons dynamically with a closure, falling back to
  /// the enclosing provider whenever the closure returns `nil`.
  public func icons(_ resolver: @escaping (SystemIcon) -> IconGlyph?) -> some View {
    IconProvider(IconSet(resolver: resolver)) { self }
  }
}

/// Pure-SwiftUI vector shape rendering pre-parsed cubic/linear icon commands.
internal struct VectorGlyphShape: Shape {
  let viewBox: CGFloat
  let commands: [VectorCommand]

  func path(in rect: CGRect) -> Path {
    var path = Path()
    guard viewBox > 0, rect.width > 0, rect.height > 0 else { return path }
    let scale = min(rect.width, rect.height) / viewBox
    let ox = rect.minX + (rect.width - viewBox * scale) / 2
    let oy = rect.minY + (rect.height - viewBox * scale) / 2
    @inline(__always) func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: ox + x * scale, y: oy + y * scale)
    }
    for command in commands {
      switch command {
      case .move(let x, let y):
        path.move(to: point(x, y))
      case .line(let x, let y):
        path.addLine(to: point(x, y))
      case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
        path.addCurve(to: point(x, y), control1: point(c1x, c1y), control2: point(c2x, c2y))
      case .close:
        path.closeSubpath()
      }
    }
    return path
  }
}
#endif

#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI
#endif

/// Visual fill style for ``IconBadge``.
public enum IconBadgeVariant: String, CaseIterable, Equatable, Hashable, Sendable {
  case filled
  case tinted
}

/// Cross-platform leading rounded-square icon badge for settings rows, lists,
/// and feature highlights across SwiftUI, Compose, and ArkUI.
public struct IconBadge {
  public let icon: IconName?
  public let glyph: VectorGlyph?
  public let tone: Tone
  public let variant: IconBadgeVariant
  public let size: Double
  public let iconSize: Double
  public let cornerRadius: Double
  public let backgroundARGB: UInt32?
  public let foregroundARGB: UInt32?
  public let accessibilityLabel: String?
  #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
  internal let swiftUIBackground: SwiftUI.Color?
  internal let swiftUIForeground: SwiftUI.Color?
  #endif

  public init(
    _ icon: IconName,
    tone: Tone = .accent,
    variant: IconBadgeVariant = .filled,
    size: Double = 30,
    iconSize: Double? = nil,
    cornerRadius: Double? = nil,
    backgroundARGB: UInt32? = nil,
    foregroundARGB: UInt32? = nil,
    accessibilityLabel: String? = nil
  ) {
    let clampedSize = max(16, size.isFinite ? size : 30)
    self.icon = icon
    self.glyph = nil
    self.tone = tone
    self.variant = variant
    self.size = clampedSize
    self.iconSize = max(8, (iconSize.flatMap { $0.isFinite ? $0 : nil }) ?? (clampedSize * 0.54))
    self.cornerRadius = max(0, (cornerRadius.flatMap { $0.isFinite ? $0 : nil }) ?? (clampedSize * 0.3))
    self.backgroundARGB = backgroundARGB.map(Self.normalizeARGB)
    self.foregroundARGB = foregroundARGB.map(Self.normalizeARGB)
    self.accessibilityLabel = accessibilityLabel
    #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
    self.swiftUIBackground = nil
    self.swiftUIForeground = nil
    #endif
  }

  public init(
    glyph: VectorGlyph,
    tone: Tone = .accent,
    variant: IconBadgeVariant = .filled,
    size: Double = 30,
    iconSize: Double? = nil,
    cornerRadius: Double? = nil,
    backgroundARGB: UInt32? = nil,
    foregroundARGB: UInt32? = nil,
    accessibilityLabel: String? = nil
  ) {
    let clampedSize = max(16, size.isFinite ? size : 30)
    self.icon = nil
    self.glyph = glyph
    self.tone = tone
    self.variant = variant
    self.size = clampedSize
    self.iconSize = max(8, (iconSize.flatMap { $0.isFinite ? $0 : nil }) ?? (clampedSize * 0.54))
    self.cornerRadius = max(0, (cornerRadius.flatMap { $0.isFinite ? $0 : nil }) ?? (clampedSize * 0.3))
    self.backgroundARGB = backgroundARGB.map(Self.normalizeARGB)
    self.foregroundARGB = foregroundARGB.map(Self.normalizeARGB)
    self.accessibilityLabel = accessibilityLabel
    #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
    self.swiftUIBackground = nil
    self.swiftUIForeground = nil
    #endif
  }

  #if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
  internal init(
    icon: IconName?,
    glyph: VectorGlyph?,
    tone: Tone,
    variant: IconBadgeVariant,
    size: Double,
    iconSize: Double?,
    cornerRadius: Double?,
    swiftUIBackground: SwiftUI.Color,
    swiftUIForeground: SwiftUI.Color,
    accessibilityLabel: String?
  ) {
    let clampedSize = max(16, size.isFinite ? size : 30)
    self.icon = icon
    self.glyph = glyph
    self.tone = tone
    self.variant = variant
    self.size = clampedSize
    self.iconSize = max(8, (iconSize.flatMap { $0.isFinite ? $0 : nil }) ?? (clampedSize * 0.54))
    self.cornerRadius = max(0, (cornerRadius.flatMap { $0.isFinite ? $0 : nil }) ?? (clampedSize * 0.3))
    self.backgroundARGB = nil
    self.foregroundARGB = nil
    self.accessibilityLabel = accessibilityLabel
    self.swiftUIBackground = swiftUIBackground
    self.swiftUIForeground = swiftUIForeground
  }
  #endif

  func resolvedGlyph(pack: IconPack) -> VectorGlyph {
    if let glyph { return glyph }
    if let icon { return VectorGlyph.resolve(icon, pack: pack) }
    return VectorGlyph(svgPath: "")
  }

  public static func normalizeARGB(_ hex: UInt32) -> UInt32 {
    hex <= 0x00FF_FFFF ? (0xFF00_0000 | hex) : hex
  }
}

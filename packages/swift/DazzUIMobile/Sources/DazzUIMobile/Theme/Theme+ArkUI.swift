#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

/// Lexically scoped render environment for ArkUI views.
/// Defaults allow any component to render standalone without a theme wrapper.
struct ArkUIRenderContext: Sendable {
  @TaskLocal static var current = ArkUIRenderContext.default

  let family: ThemeFamily
  let isDark: Bool
  let variant: ThemeVariant
  let iconPack: MobileIconPack
  let scheme: MobileArkUIColorScheme
  var isEnabled: Bool
  var insideList: Bool
  var insideColumn: Bool
  var buttonStyle: MobileButtonStyle?
  var buttonFullWidth: Bool
  var buttonShape: MobileButtonShape

  init(
    family: ThemeFamily = .lime,
    isDark: Bool = false,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor,
    isEnabled: Bool = true,
    insideList: Bool = false,
    insideColumn: Bool = false,
    buttonStyle: MobileButtonStyle? = nil,
    buttonFullWidth: Bool = false,
    buttonShape: MobileButtonShape = .capsule
  ) {
    self.family = family
    self.isDark = isDark
    self.variant = variant
    self.iconPack = iconPack
    self.scheme = family.arkUIColorScheme(isDark: isDark, variant: variant)
    self.isEnabled = isEnabled
    self.insideList = insideList
    self.insideColumn = insideColumn
    self.buttonStyle = buttonStyle
    self.buttonFullWidth = buttonFullWidth
    self.buttonShape = buttonShape
  }

  var divider: UInt32 {
    scheme.compDivider
  }

  static let `default` = ArkUIRenderContext()

  func cardAccent(_ accent: CardAccent) -> UInt32 {
    switch accent {
    case .family(let family):
      return family.arkUIColorScheme(isDark: isDark, variant: variant).brand
    case .tone(let tone):
      return toneColor(tone)
    }
  }

  func toneColor(_ tone: MobileTone) -> UInt32 {
    switch tone {
    case .neutral: return scheme.fontSecondary
    case .accent, .info: return scheme.brand
    case .success: return scheme.confirm
    case .warning: return scheme.warning
    case .danger: return scheme.alert
    }
  }

  func textColor(_ tone: MobileTone) -> UInt32 {
    switch tone {
    case .accent, .info: return scheme.fontEmphasize
    default: return toneColor(tone)
    }
  }

  func badgeColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    tintedColors(for: tone)
  }

  func tintedColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return (scheme.compBackgroundSecondary, scheme.fontPrimary)
    case .accent: return (scheme.compEmphasizeSecondary, scheme.fontEmphasize)
    case .info: return status.info
    case .success: return status.success
    case .warning: return status.warning
    case .danger: return status.danger
    }
  }

  func solidToneColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return (scheme.fontSecondary, scheme.backgroundPrimary)
    case .accent: return (scheme.brand, scheme.fontOnPrimary)
    case .info: return (status.info.content, isDark ? scheme.backgroundPrimary : 0xFFFFFFFF)
    case .success: return (scheme.confirm, scheme.fontOnPrimary)
    case .warning: return (scheme.warning, scheme.fontOnPrimary)
    case .danger: return (scheme.alert, scheme.fontOnPrimary)
    }
  }

  func badgeColors(
    for tone: MobileTone,
    variant: BadgeVariant
  ) -> (container: UInt32, content: UInt32, border: UInt32?) {
    switch variant {
    case .filled:
      let pair = solidToneColors(for: tone)
      return (pair.container, pair.content, nil)
    case .tinted:
      let pair = tintedColors(for: tone)
      return (pair.container, pair.content, nil)
    case .outlined:
      let border = tone == .neutral ? scheme.compDivider : toneColor(tone)
      return (0, textColor(tone), border)
    }
  }

  func tintedCardColors(for tone: MobileTone) -> (surface: UInt32, hairline: UInt32, ink: UInt32) {
    switch tone {
    case .neutral:
      return (scheme.compBackgroundSecondary, scheme.compDivider, scheme.fontSecondary)
    case .accent:
      return (scheme.compEmphasizeSecondary, (0x40 << 24) | (scheme.brand & 0x00FF_FFFF), scheme.fontEmphasize)
    case .info, .success, .warning, .danger:
      let ink = toneColor(tone)
      let rgb = ink & 0x00FF_FFFF
      return ((0x1F << 24) | rgb, (0x40 << 24) | rgb, ink)
    }
  }
}

/// Pushes a modified `ArkUIRenderContext` strictly for the emission of `content`.
struct ArkUIScoped: ArkUIElement {
  private let transform: (inout ArkUIRenderContext) -> Void
  private let content: () -> any ArkUIElement

  init(
    _ transform: @escaping (inout ArkUIRenderContext) -> Void,
    @ArkUIBuilder content: @escaping () -> any ArkUIElement
  ) {
    self.transform = transform
    self.content = content
  }

  init(
    context: ArkUIRenderContext,
    @ArkUIBuilder content: @escaping () -> any ArkUIElement
  ) {
    self.transform = { $0 = context }
    self.content = content
  }

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    var next = ArkUIRenderContext.current
    transform(&next)
    return ArkUIRenderContext.$current.withValue(next) {
      content().emit(into: builder)
    }
  }
}

private struct ArkUIThemeScope<Content: View>: View {
  let family: ThemeFamily
  let isDark: Bool
  let variant: ThemeVariant
  let iconPack: MobileIconPack
  let content: Content

  var body: some View {
    let inherited = ArkUIRenderContext.current
    let next = ArkUIRenderContext(
      family: family,
      isDark: isDark,
      variant: variant,
      iconPack: iconPack,
      isEnabled: inherited.isEnabled,
      insideList: inherited.insideList,
      insideColumn: inherited.insideColumn,
      buttonStyle: inherited.buttonStyle,
      buttonFullWidth: inherited.buttonFullWidth,
      buttonShape: inherited.buttonShape
    )
    let scheme = next.scheme
    ArkUIScoped(context: next) {
      SwiftArkUI.Theme(
        darkMode: isDark,
        brand: scheme.brand,
        warning: scheme.warning,
        alert: scheme.alert,
        confirm: scheme.confirm,
        fontPrimary: scheme.fontPrimary,
        fontSecondary: scheme.fontSecondary,
        fontTertiary: scheme.fontTertiary,
        fontEmphasize: scheme.fontEmphasize,
        fontOnPrimary: scheme.fontOnPrimary,
        iconPrimary: scheme.iconPrimary,
        iconSecondary: scheme.iconSecondary,
        iconEmphasize: scheme.iconEmphasize,
        iconOnPrimary: scheme.iconOnPrimary,
        backgroundPrimary: scheme.backgroundPrimary,
        backgroundSecondary: scheme.backgroundSecondary,
        backgroundTertiary: scheme.compBackgroundSecondary,
        compBackgroundPrimary: scheme.compBackgroundTertiary,
        compBackgroundSecondary: scheme.compBackgroundSecondary,
        compBackgroundTertiary: scheme.compBackgroundGray,
        compDivider: next.divider
      ) {
        content
      }
    }
  }
}

private struct ArkUIDisabledScope<Content: View>: View {
  let disabled: Bool
  let content: Content

  var body: some View {
    ArkUIScoped({ $0.isEnabled = $0.isEnabled && !disabled }) {
      content
    }
  }
}

public extension View {
  /// Apply ds colours and icon pack to an ArkUI subtree.
  func mobileTheme(
    _ family: ThemeFamily = .lime,
    isDark: Bool = false,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor
  ) -> some View {
    ArkUIThemeScope(
      family: family,
      isDark: isDark,
      variant: variant,
      iconPack: iconPack,
      content: self
    )
  }

  /// Disable interactive controls in this subtree.
  func disabled(_ disabled: Bool) -> some View {
    ArkUIDisabledScope(disabled: disabled, content: self)
  }

  /// On ArkUI, `List` owns its grouped container surface directly.
  func mobileGroupedList() -> some View {
    self
  }
}
#endif

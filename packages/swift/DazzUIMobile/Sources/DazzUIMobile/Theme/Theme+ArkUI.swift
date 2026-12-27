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
  let accent: MobileAccent
  let surfaces: ArkUISurfaces
  var isEnabled: Bool
  var insideList: Bool
  var insideColumn: Bool
  var buttonStyle: MobileButtonStyle?

  init(
    family: ThemeFamily = .lime,
    isDark: Bool = false,
    variant: ThemeVariant = .tinted,
    iconPack: MobileIconPack = .phosphor,
    isEnabled: Bool = true,
    insideList: Bool = false,
    insideColumn: Bool = false,
    buttonStyle: MobileButtonStyle? = nil
  ) {
    self.family = family
    self.isDark = isDark
    self.variant = variant
    self.iconPack = iconPack
    self.scheme = family.arkUIColorScheme(isDark: isDark, variant: variant)
    self.accent = MobileAccent(family, dark: isDark)
    self.surfaces = .resolve(family, dark: isDark, variant: variant)
    self.isEnabled = isEnabled
    self.insideList = insideList
    self.insideColumn = insideColumn
    self.buttonStyle = buttonStyle
  }

  var divider: UInt32 {
    isDark ? 0x38FF_FFFF : 0x2400_0000 | (scheme.fontPrimary & 0x00FF_FFFF)
  }

  static let `default` = ArkUIRenderContext()

  func cardAccent(_ accent: CardAccent) -> UInt32 {
    switch accent {
    case .family(let family):
      return MobileAccent(family, dark: isDark).action
    case .tone(let tone):
      return toneColor(tone)
    }
  }

  func toneColor(_ tone: MobileTone) -> UInt32 {
    switch tone {
    case .neutral: return scheme.fontSecondary
    case .accent: return accent.action
    case .info: return accent.action
    case .success: return scheme.confirm
    case .warning: return scheme.warning
    case .danger: return scheme.alert
    }
  }

  func badgeColors(for tone: MobileTone) -> (container: UInt32, content: UInt32) {
    let status = MobileStatusColors(dark: isDark)
    switch tone {
    case .neutral: return (surfaces.componentSecondary, scheme.fontPrimary)
    case .accent: return (accent.action, accent.onAction)
    case .info: return status.info
    case .success: return status.success
    case .warning: return status.warning
    case .danger: return status.danger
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
      buttonStyle: inherited.buttonStyle
    )
    let scheme = next.scheme
    let surfaces = next.surfaces
    let accent = next.accent
    ArkUIScoped(context: next) {
      SwiftArkUI.Theme(
        darkMode: isDark,
        brand: accent.action,
        warning: scheme.warning,
        alert: scheme.alert,
        confirm: scheme.confirm,
        fontPrimary: scheme.fontPrimary,
        fontSecondary: scheme.fontSecondary,
        fontTertiary: scheme.fontTertiary,
        fontEmphasize: accent.action,
        fontOnPrimary: accent.onAction,
        iconPrimary: scheme.iconPrimary,
        iconSecondary: scheme.iconSecondary,
        iconEmphasize: accent.action,
        iconOnPrimary: accent.onAction,
        backgroundPrimary: surfaces.page,
        backgroundSecondary: surfaces.secondary,
        backgroundTertiary: surfaces.tertiary,
        compBackgroundPrimary: surfaces.card,
        compBackgroundSecondary: surfaces.componentSecondary,
        compBackgroundTertiary: surfaces.componentTertiary,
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

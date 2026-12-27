struct ArkUISurfaces: Sendable, Equatable {
  let page, secondary, tertiary: UInt32
  let card, componentSecondary, componentTertiary: UInt32

  static func resolve(_ family: ThemeFamily, dark: Bool, variant: ThemeVariant) -> Self {
    switch (variant == .tinted ? family : nil, dark) {
    case (.lime, false):
      return Self(
        page: 0xFFF4F6EE, secondary: 0xFFEDF0E3, tertiary: 0xFFE3E8D6,
        card: 0xFFFFFFFF, componentSecondary: 0xFFE9EEDC, componentTertiary: 0xFFDDE5CD
      )
    case (.lime, true):
      return Self(
        page: 0xFF0E1109, secondary: 0xFF171C12, tertiary: 0xFF22291A,
        card: 0xFF1E2418, componentSecondary: 0xFF151A10, componentTertiary: 0xFF2E3823
      )
    case (.cobalt, false):
      return Self(
        page: 0xFFF1F4FA, secondary: 0xFFE6ECF6, tertiary: 0xFFDCE4F2,
        card: 0xFFFFFFFF, componentSecondary: 0xFFE5EBF5, componentTertiary: 0xFFD6DFEF
      )
    case (.cobalt, true):
      return Self(
        page: 0xFF0A0F17, secondary: 0xFF121B29, tertiary: 0xFF1D283A,
        card: 0xFF182132, componentSecondary: 0xFF111A27, componentTertiary: 0xFF253249
      )
    case (.frost, false):
      return Self(
        page: 0xFFEFF6F6, secondary: 0xFFE3EEEE, tertiary: 0xFFD7E8E7,
        card: 0xFFFFFFFF, componentSecondary: 0xFFE2EEEE, componentTertiary: 0xFFD3E5E4
      )
    case (.frost, true):
      return Self(
        page: 0xFF091111, secondary: 0xFF101C1D, tertiary: 0xFF1A292A,
        card: 0xFF162425, componentSecondary: 0xFF0F1A1B, componentTertiary: 0xFF213536
      )
    case (.graphite, false):
      return Self(
        page: 0xFFF3F4F7, secondary: 0xFFE9EBEF, tertiary: 0xFFDFE1E8,
        card: 0xFFFFFFFF, componentSecondary: 0xFFE7E9EF, componentTertiary: 0xFFD9DCE5
      )
    case (.graphite, true):
      return Self(
        page: 0xFF0D0E11, secondary: 0xFF16181D, tertiary: 0xFF21232A,
        card: 0xFF1E2026, componentSecondary: 0xFF14161B, componentTertiary: 0xFF2D3038
      )
    case (.ember, false):
      return Self(
        page: 0xFFF9F4F0, secondary: 0xFFF2E9E3, tertiary: 0xFFE9DED6,
        card: 0xFFFFFFFF, componentSecondary: 0xFFF0E7E1, componentTertiary: 0xFFE5DAD2
      )
    case (.ember, true):
      return Self(
        page: 0xFF130D0B, secondary: 0xFF201713, tertiary: 0xFF30231D,
        card: 0xFF271E19, componentSecondary: 0xFF1C1410, componentTertiary: 0xFF372922
      )
    case (.nocturne, false):
      return Self(
        page: 0xFFF5F2FA, secondary: 0xFFEDE8F5, tertiary: 0xFFE1DBEE,
        card: 0xFFFFFFFF, componentSecondary: 0xFFEBE6F3, componentTertiary: 0xFFDED6EB
      )
    case (.nocturne, true):
      return Self(
        page: 0xFF100C17, secondary: 0xFF1B1626, tertiary: 0xFF282136,
        card: 0xFF211B30, componentSecondary: 0xFF171220, componentTertiary: 0xFF302844
      )
    case (_, false):
      return Self(
        page: 0xFFF3F3F3, secondary: 0xFFEBEBEB, tertiary: 0xFFE1E1E1,
        card: 0xFFFFFFFF, componentSecondary: 0xFFE8E8E8, componentTertiary: 0xFFDBDBDB
      )
    case (_, true):
      return Self(
        page: 0xFF0E0E0E, secondary: 0xFF191919, tertiary: 0xFF242424,
        card: 0xFF202020, componentSecondary: 0xFF141414, componentTertiary: 0xFF303030
      )
    }
  }
}

/// Material accent containers and HarmonyOS soft brand backgrounds serve
/// different purposes. Neither is derived by shifting the page luminance.
struct MobileAccent: Sendable {
  let action, onAction: UInt32
  let container, onContainer, brandSoft: UInt32

  init(_ family: ThemeFamily, dark: Bool) {
    let colors = family.materialColorScheme(isDark: dark)
    // Keep the electric lime on large fills. Small text and glyphs need
    // a deeper shade of the same hue against a light surface.
    action = family == .lime && !dark ? 0xFF506600 : colors.primary
    onAction = family == .lime && !dark ? 0xFFFFFFFF : colors.onPrimary
    switch (family, dark) {
    case (.lime, false): (container, onContainer, brandSoft) = (0xFFD6FF3F, 0xFF111C2E, 0xFFECF6C8)
    case (.lime, true): (container, onContainer, brandSoft) = (0xFF394D00, 0xFFD6FF3F, 0xFF2A3715)
    case (.cobalt, false): (container, onContainer, brandSoft) = (0xFFDCE4FF, 0xFF092565, 0xFFE6EEFF)
    case (.cobalt, true): (container, onContainer, brandSoft) = (0xFF164185, 0xFFDCE4FF, 0xFF162C4E)
    case (.frost, false): (container, onContainer, brandSoft) = (0xFFA5F0E9, 0xFF003732, 0xFFDEF5F2)
    case (.frost, true): (container, onContainer, brandSoft) = (0xFF00504B, 0xFFA5F0E9, 0xFF103430)
    case (.graphite, false): (container, onContainer, brandSoft) = (0xFFE2E2ED, 0xFF1B1B22, 0xFFE7E9F0)
    case (.graphite, true): (container, onContainer, brandSoft) = (0xFF45454E, 0xFFE4E4EC, 0xFF2F3039)
    case (.ember, false): (container, onContainer, brandSoft) = (0xFFFFDBCB, 0xFF491900, 0xFFFDEAE0)
    case (.ember, true): (container, onContainer, brandSoft) = (0xFF722F0C, 0xFFFFDBCB, 0xFF402217)
    case (.nocturne, false): (container, onContainer, brandSoft) = (0xFFE7DEFF, 0xFF23134E, 0xFFF0EAFF)
    case (.nocturne, true): (container, onContainer, brandSoft) = (0xFF473889, 0xFFE7DEFF, 0xFF302653)
    default:
      (container, onContainer, brandSoft) = (
        colors.primaryContainer, colors.onPrimaryContainer, colors.primaryContainer
      )
    }
  }
}

struct MobileStatusColors {
  let info, success, warning, danger: (container: UInt32, content: UInt32)

  init(dark: Bool) {
    info = dark ? (0xFF123553, 0xFFB0DAFF) : (0xFFDDEEFF, 0xFF07477D)
    success = dark ? (0xFF123B29, 0xFFA7F3C8) : (0xFFDEF6E7, 0xFF105B37)
    warning = dark ? (0xFF482B10, 0xFFFFD2A0) : (0xFFFFEDCE, 0xFF7A4000)
    danger = dark ? (0xFF501D21, 0xFFFFB9BA) : (0xFFFFE3E1, 0xFF92232B)
  }
}

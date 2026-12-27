extension MobileArkUIColorScheme {
  // Use the desktop Gallery's paper. When the card shares that surface,
  // use the column background to keep the group distinct.
  func page(dark: Bool) -> UInt32 {
    backgroundPrimary == card(dark: dark) ? backgroundSecondary : backgroundPrimary
  }

  func card(dark: Bool) -> UInt32 {
    dark ? compBackgroundTertiary : compBackgroundPrimary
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

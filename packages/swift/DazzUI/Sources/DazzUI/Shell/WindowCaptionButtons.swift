import class NativeAPI.Application
import enum NativeAPI.DesktopEnvironment
import class NativeAPI.DeviceInfo
import SwiftUI

// MARK: - Windows Caption Buttons

/// Windows 11-style window caption controls (Minimize, Maximize/Restore, Close)
/// for frameless / hidden-titlebar windows.
public struct WindowsCaptionButtons: View {
  public var isMaximized: Bool
  public var isFocused: Bool
  public var isFullScreen: Bool
  public var height: CGFloat?
  public var buttonWidth: CGFloat
  public var minimizeLabel: String
  public var maximizeLabel: String
  public var restoreLabel: String
  public var closeLabel: String
  public var onMinimize: () -> Void
  public var onToggleMaximize: () -> Void
  public var onClose: () -> Void

  @Environment(\.theme) private var theme

  public init(
    isMaximized: Bool = false,
    isFocused: Bool = true,
    isFullScreen: Bool = false,
    height: CGFloat? = nil,
    buttonWidth: CGFloat = WindowChromeMetrics.windowsCaptionButtonWidth,
    minimizeLabel: String = "Minimize window",
    maximizeLabel: String = "Maximize window",
    restoreLabel: String = "Restore window",
    closeLabel: String = "Close window",
    onMinimize: @escaping () -> Void,
    onToggleMaximize: @escaping () -> Void,
    onClose: @escaping () -> Void
  ) {
    self.isMaximized = isMaximized
    self.isFocused = isFocused
    self.isFullScreen = isFullScreen
    self.height = height
    self.buttonWidth = buttonWidth
    self.minimizeLabel = minimizeLabel
    self.maximizeLabel = maximizeLabel
    self.restoreLabel = restoreLabel
    self.closeLabel = closeLabel
    self.onMinimize = onMinimize
    self.onToggleMaximize = onToggleMaximize
    self.onClose = onClose
  }

  public var body: some View {
    if isFullScreen {
      EmptyView()
    } else {
      let resolvedHeight = max(0, (height ?? theme.vars.frameTitlebarSize) - theme.vars.strokeHairline)
      HStack(spacing: 0) {
        captionButton(
          kind: .minimize,
          label: minimizeLabel,
          closeRole: false,
          height: resolvedHeight,
          action: onMinimize
        )
        captionButton(
          kind: isMaximized ? .restore : .maximize,
          label: isMaximized ? restoreLabel : maximizeLabel,
          closeRole: false,
          height: resolvedHeight,
          action: onToggleMaximize
        )
        captionButton(
          kind: .close,
          label: closeLabel,
          closeRole: true,
          height: resolvedHeight,
          action: onClose
        )
      }
      .frame(height: resolvedHeight, alignment: .top)
    }
  }

  private func captionButton(
    kind: WindowsCaptionGlyph.Kind,
    label: String,
    closeRole: Bool,
    height: CGFloat,
    action: @escaping () -> Void
  ) -> some View {
    let vars = theme.vars

    return Pressable(action: action, cornerRadius: 0) { state in
      let lit = state.hovered || state.pressed
      let foreground: Color =
        closeRole && lit
        ? .white
        : (isFocused || lit ? vars.colorContent : vars.colorContentFaint)
      let background: Color =
        !lit
        ? .clear
        : closeRole
          ? (state.pressed
            ? WindowChromeMetrics.windowsCaptionClosePressed
            : WindowChromeMetrics.windowsCaptionCloseHover)
          : (state.pressed ? vars.colorSurfaceMuted : vars.colorSurfaceSubtle)

      WindowsCaptionGlyph(kind: kind)
        .stroke(foreground, lineWidth: 1)
        .frame(width: 10, height: 10)
        .frame(width: buttonWidth, height: height)
        .background(background)
        .animation(vars.motion, value: lit)
    }
    .accessibilityLabel(label)
  }
}

/// Standalone Windows 11 close button for modal / utility windows without
/// minimize or maximize controls.
public struct WindowsCaptionCloseButton: View {
  public var isFocused: Bool
  public var height: CGFloat?
  public var buttonWidth: CGFloat
  public var label: String
  public var action: () -> Void

  @Environment(\.theme) private var theme

  public init(
    isFocused: Bool = true,
    height: CGFloat? = nil,
    buttonWidth: CGFloat = WindowChromeMetrics.windowsCaptionButtonWidth,
    label: String = "Close window",
    action: @escaping () -> Void
  ) {
    self.isFocused = isFocused
    self.height = height
    self.buttonWidth = buttonWidth
    self.label = label
    self.action = action
  }

  public var body: some View {
    let vars = theme.vars
    let resolvedHeight = max(0, (height ?? vars.frameTitlebarSize) - vars.strokeHairline)

    Pressable(action: action, cornerRadius: 0) { state in
      let lit = state.hovered || state.pressed
      let foreground: Color =
        lit ? .white : (isFocused ? vars.colorContent : vars.colorContentFaint)
      WindowsCaptionGlyph(kind: .close)
        .stroke(foreground, lineWidth: 1)
        .frame(width: 10, height: 10)
        .frame(width: buttonWidth, height: resolvedHeight)
        .background(
          lit
            ? (state.pressed
              ? WindowChromeMetrics.windowsCaptionClosePressed
              : WindowChromeMetrics.windowsCaptionCloseHover)
            : .clear
        )
        .animation(vars.motion, value: lit)
    }
    .accessibilityLabel(label)
  }
}

private struct WindowsCaptionGlyph: Shape {
  enum Kind: Equatable {
    case minimize
    case maximize
    case restore
    case close
  }

  let kind: Kind

  func path(in rect: CGRect) -> Path {
    let x = rect.minX
    let y = rect.minY
    var path = Path()
    switch kind {
    case .minimize:
      path.move(to: CGPoint(x: x, y: y + 5.5))
      path.addLine(to: CGPoint(x: x + 10, y: y + 5.5))
    case .maximize:
      path.addPath(
        Path(
          roundedRect: CGRect(x: x + 0.5, y: y + 0.5, width: 9, height: 9),
          cornerRadius: 1
        )
      )
    case .restore:
      path.addPath(
        Path(
          roundedRect: CGRect(x: x + 0.5, y: y + 2.5, width: 7, height: 7),
          cornerRadius: 1
        )
      )
      path.move(to: CGPoint(x: x + 2.5, y: y + 2.5))
      path.addLine(to: CGPoint(x: x + 2.5, y: y + 1.5))
      path.addArc(
        center: CGPoint(x: x + 3.5, y: y + 1.5),
        radius: 1,
        startAngle: .degrees(180),
        endAngle: .degrees(270),
        clockwise: false
      )
      path.addLine(to: CGPoint(x: x + 8.5, y: y + 0.5))
      path.addArc(
        center: CGPoint(x: x + 8.5, y: y + 1.5),
        radius: 1,
        startAngle: .degrees(270),
        endAngle: .degrees(360),
        clockwise: false
      )
      path.addLine(to: CGPoint(x: x + 9.5, y: y + 6.5))
      path.addArc(
        center: CGPoint(x: x + 8.5, y: y + 6.5),
        radius: 1,
        startAngle: .degrees(0),
        endAngle: .degrees(90),
        clockwise: false
      )
      path.addLine(to: CGPoint(x: x + 7.5, y: y + 7.5))
    case .close:
      path.move(to: CGPoint(x: x + 0.5, y: y + 0.5))
      path.addLine(to: CGPoint(x: x + 9.5, y: y + 9.5))
      path.move(to: CGPoint(x: x + 9.5, y: y + 0.5))
      path.addLine(to: CGPoint(x: x + 0.5, y: y + 9.5))
    }
    return path
  }
}

// MARK: - Linux Window Control Buttons

/// Linux desktop environment window-control glyph and geometry styles.
public enum LinuxDesktopStyle: String, CaseIterable, Equatable, Sendable {
  case ubuntu
  case gnome
  case kde
  case omarchy

  /// Prefer desktop hints supplied by the host. Honors an explicit
  /// `DAZZUI_LINUX_DESKTOP` override, then resolves the desktop environment
  /// through `NativeAPI.DeviceInfo`.
  public static func detect(environment: [String: String] = [:]) -> LinuxDesktopStyle {
    if environment.isEmpty {
      if let override = parseOverride(
        Application.shared.getEnvironmentVariable("DAZZUI_LINUX_DESKTOP")
      ) {
        return override
      }
      return style(for: DeviceInfo.shared.getDesktopEnvironment())
    }

    if let override = parseOverride(environment["DAZZUI_LINUX_DESKTOP"]) {
      return override
    }

    let entries = environment.map { "\($0.key)=\($0.value)" }
    return style(for: DeviceInfo.shared.resolveDesktopEnvironment(entries, osName: ""))
  }

  internal static func detect(
    lookup: (String) -> String?,
    osName: String?
  ) -> LinuxDesktopStyle {
    if let override = parseOverride(lookup("DAZZUI_LINUX_DESKTOP")) {
      return override
    }

    let desktopEnvKeys = [
      "XDG_CURRENT_DESKTOP",
      "XDG_SESSION_DESKTOP",
      "DESKTOP_SESSION",
      "GDMSESSION",
      "OMARCHY_PATH",
      "OMARCHY_STATE_DIR",
      "HYPRLAND_INSTANCE_SIGNATURE",
      "KDE_FULL_SESSION",
    ]
    let entries = desktopEnvKeys.compactMap { key in
      lookup(key).map { "\(key)=\($0)" }
    }
    return style(for: DeviceInfo.shared.resolveDesktopEnvironment(entries, osName: osName ?? ""))
  }

  private static func parseOverride(_ value: String?) -> LinuxDesktopStyle? {
    guard let tokens = value?.split(whereSeparator: \.isWhitespace), tokens.count == 1 else {
      return nil
    }
    return LinuxDesktopStyle(rawValue: tokens[0].lowercased())
  }

  private static func style(for desktopEnvironment: DesktopEnvironment) -> LinuxDesktopStyle {
    switch desktopEnvironment {
    case .ubuntu:
      return .ubuntu
    case .kde:
      return .kde
    case .hyprland, .omarchy:
      return .omarchy
    default:
      return .gnome
    }
  }
}

/// Linux window control buttons adapting glyphs, circular/square geometry,
/// and hover treatments across Adwaita/GNOME, Ubuntu, KDE Breeze, and Omarchy.
public struct LinuxWindowControlButtons: View {
  public var style: LinuxDesktopStyle
  public var isMaximized: Bool
  public var isFocused: Bool
  public var isFullScreen: Bool
  public var height: CGFloat?
  public var minimizeLabel: String
  public var maximizeLabel: String
  public var restoreLabel: String
  public var closeLabel: String
  public var onMinimize: () -> Void
  public var onToggleMaximize: () -> Void
  public var onClose: () -> Void

  @Environment(\.theme) private var theme

  public init(
    style: LinuxDesktopStyle = .detect(),
    isMaximized: Bool = false,
    isFocused: Bool = true,
    isFullScreen: Bool = false,
    height: CGFloat? = nil,
    minimizeLabel: String = "Minimize window",
    maximizeLabel: String = "Maximize window",
    restoreLabel: String = "Restore window",
    closeLabel: String = "Close window",
    onMinimize: @escaping () -> Void,
    onToggleMaximize: @escaping () -> Void,
    onClose: @escaping () -> Void
  ) {
    self.style = style
    self.isMaximized = isMaximized
    self.isFocused = isFocused
    self.isFullScreen = isFullScreen
    self.height = height
    self.minimizeLabel = minimizeLabel
    self.maximizeLabel = maximizeLabel
    self.restoreLabel = restoreLabel
    self.closeLabel = closeLabel
    self.onMinimize = onMinimize
    self.onToggleMaximize = onToggleMaximize
    self.onClose = onClose
  }

  public var body: some View {
    if isFullScreen {
      EmptyView()
    } else {
      let resolvedHeight = max(0, (height ?? theme.vars.frameTitlebarSize) - theme.vars.strokeHairline)
      HStack(spacing: style.buttonSpacing) {
        LinuxWindowControlButtonItem(
          style: style,
          kind: .minimize,
          label: minimizeLabel,
          isFocused: isFocused,
          closeRole: false,
          action: onMinimize
        )
        LinuxWindowControlButtonItem(
          style: style,
          kind: isMaximized ? .restore : .maximize,
          label: isMaximized ? restoreLabel : maximizeLabel,
          isFocused: isFocused,
          closeRole: false,
          action: onToggleMaximize
        )
        LinuxWindowControlButtonItem(
          style: style,
          kind: .close,
          label: closeLabel,
          isFocused: isFocused,
          closeRole: true,
          action: onClose
        )
      }
      .padding(.trailing, style.trailingInset)
      .frame(height: resolvedHeight)
    }
  }
}

/// Standalone Linux window close button for modal / utility windows without
/// minimize or maximize controls, adapting geometry and hover treatments
/// across Adwaita/GNOME, Ubuntu, KDE Breeze, and Omarchy.
public struct LinuxWindowCloseButton: View {
  public var style: LinuxDesktopStyle
  public var isFocused: Bool
  public var height: CGFloat?
  public var label: String
  public var action: () -> Void

  @Environment(\.theme) private var theme

  public init(
    style: LinuxDesktopStyle = .detect(),
    isFocused: Bool = true,
    height: CGFloat? = nil,
    label: String = "Close window",
    action: @escaping () -> Void
  ) {
    self.style = style
    self.isFocused = isFocused
    self.height = height
    self.label = label
    self.action = action
  }

  public var body: some View {
    let resolvedHeight = max(0, (height ?? theme.vars.frameTitlebarSize) - theme.vars.strokeHairline)
    LinuxWindowControlButtonItem(
      style: style,
      kind: .close,
      label: label,
      isFocused: isFocused,
      closeRole: true,
      action: action
    )
    .padding(.trailing, style.trailingInset)
    .frame(height: resolvedHeight)
  }
}

private extension LinuxDesktopStyle {
  var buttonSpacing: CGFloat {
    switch self {
    case .omarchy, .kde: return 6
    case .ubuntu, .gnome: return 12
    }
  }

  var trailingInset: CGFloat {
    switch self {
    case .omarchy: return 10
    case .kde: return 8
    case .ubuntu, .gnome: return 12
    }
  }

  var buttonSize: CGFloat {
    switch self {
    case .kde: return 20
    case .omarchy, .ubuntu, .gnome: return 24
    }
  }

  var buttonCornerRadius: CGFloat {
    switch self {
    case .omarchy: return 0
    case .ubuntu, .gnome, .kde: return buttonSize / 2
    }
  }

  func strokeStyle(for kind: LinuxWindowControlGlyph.Kind) -> StrokeStyle {
    switch self {
    case .omarchy:
      return StrokeStyle(lineWidth: 1.25, lineCap: .butt, lineJoin: .miter)
    case .ubuntu:
      // Yaru symbolic window icons use crisp 1px horizontal/vertical strokes
      // and a ~1.25px diagonal stroke for the close cross, with sharp corners.
      let width: CGFloat = kind == .close ? 1.25 : 1.0
      return StrokeStyle(lineWidth: width, lineCap: .butt, lineJoin: .miter)
    case .gnome:
      // Adwaita symbolic window icons use bold 2px bars/squares and a bold
      // rounded-cap close cross.
      if kind == .close {
        return StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round)
      }
      return StrokeStyle(lineWidth: 2.0, lineCap: .butt, lineJoin: .miter)
    case .kde:
      return StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
    }
  }

  func foregroundColor(
    vars: ThemeVariables,
    state: PressableState,
    isFocused: Bool,
    closeRole: Bool
  ) -> Color {
    let lit = state.hovered || state.pressed
    switch self {
    case .omarchy:
      if closeRole && lit { return vars.dangerText }
      if lit { return vars.colorContent }
      return isFocused ? vars.colorContentSubtle : vars.colorContentFaint
    case .ubuntu, .gnome, .kde:
      return isFocused || lit ? vars.colorContent : vars.colorContentFaint
    }
  }

  func backgroundColor(
    vars: ThemeVariables,
    state: PressableState,
    foreground: Color,
    isFocused: Bool,
    closeRole: Bool
  ) -> Color {
    let lit = state.hovered || state.pressed
    switch self {
    case .omarchy:
      guard lit else { return .clear }
      if closeRole {
        return state.pressed ? vars.dangerText.opacity(0.22) : vars.dangerSurface
      }
      return state.pressed ? vars.colorSurfaceMuted : vars.colorSurfaceSubtle
    case .kde:
      guard lit else { return .clear }
      return foreground.opacity(state.pressed ? 0.24 : 0.16)
    case .ubuntu, .gnome:
      if !lit { return foreground.opacity(isFocused ? 0.10 : 0.06) }
      return foreground.opacity(state.pressed ? 0.25 : 0.15)
    }
  }
}

private struct LinuxWindowControlButtonItem: View {
  let style: LinuxDesktopStyle
  let kind: LinuxWindowControlGlyph.Kind
  let label: String
  let isFocused: Bool
  let closeRole: Bool
  let action: () -> Void

  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars
    let radius = style.buttonCornerRadius

    Pressable(action: action, cornerRadius: radius) { state in
      let lit = state.hovered || state.pressed
      let foreground = style.foregroundColor(
        vars: vars, state: state, isFocused: isFocused, closeRole: closeRole
      )
      let background = style.backgroundColor(
        vars: vars, state: state, foreground: foreground, isFocused: isFocused, closeRole: closeRole
      )

      LinuxWindowControlGlyph(kind: kind, style: style)
        .stroke(foreground, style: style.strokeStyle(for: kind))
        .frame(width: 16, height: 16)
        .frame(width: style.buttonSize, height: style.buttonSize)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .circular))
        .animation(vars.motion, value: lit)
    }
    .accessibilityLabel(label)
  }
}

private struct LinuxWindowControlGlyph: Shape {
  enum Kind: Equatable {
    case minimize
    case maximize
    case restore
    case close
  }

  let kind: Kind
  let style: LinuxDesktopStyle

  func path(in rect: CGRect) -> Path {
    let x = rect.minX
    let y = rect.minY
    var path = Path()
    switch style {
    case .omarchy:
      switch kind {
      case .minimize:
        path.move(to: CGPoint(x: x + 4, y: y + 8))
        path.addLine(to: CGPoint(x: x + 12, y: y + 8))
      case .maximize:
        path.addRect(CGRect(x: x + 4.5, y: y + 4.5, width: 7, height: 7))
      case .restore:
        path.addRect(CGRect(x: x + 4.5, y: y + 6.0, width: 5.5, height: 5.5))
        path.move(to: CGPoint(x: x + 6.5, y: y + 6.0))
        path.addLine(to: CGPoint(x: x + 6.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 9.5))
        path.addLine(to: CGPoint(x: x + 10.0, y: y + 9.5))
      case .close:
        path.move(to: CGPoint(x: x + 4.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 11.5))
        path.move(to: CGPoint(x: x + 11.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 4.5, y: y + 11.5))
      }
    case .kde:
      switch kind {
      case .minimize:
        path.move(to: CGPoint(x: x + 4, y: y + 6))
        path.addLine(to: CGPoint(x: x + 8, y: y + 10))
        path.addLine(to: CGPoint(x: x + 12, y: y + 6))
      case .maximize:
        path.move(to: CGPoint(x: x + 4, y: y + 10))
        path.addLine(to: CGPoint(x: x + 8, y: y + 6))
        path.addLine(to: CGPoint(x: x + 12, y: y + 10))
      case .restore:
        path.move(to: CGPoint(x: x + 8, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 8))
        path.addLine(to: CGPoint(x: x + 8, y: y + 11.5))
        path.addLine(to: CGPoint(x: x + 4.5, y: y + 8))
        path.closeSubpath()
      case .close:
        path.move(to: CGPoint(x: x + 4.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 11.5))
        path.move(to: CGPoint(x: x + 11.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 4.5, y: y + 11.5))
      }
    case .ubuntu:
      // Transcribed from Ubuntu Yaru's 16x16 symbolic window control icons:
      // bottom-aligned 8px minimize bar, sharp 8x8 maximize square, layered
      // sharp restore squares, and 8x8 diagonal close cross.
      switch kind {
      case .minimize:
        path.move(to: CGPoint(x: x + 4, y: y + 10.5))
        path.addLine(to: CGPoint(x: x + 12, y: y + 10.5))
      case .maximize:
        path.addRect(CGRect(x: x + 4.5, y: y + 4.5, width: 7, height: 7))
      case .restore:
        path.addRect(CGRect(x: x + 4.5, y: y + 6.5, width: 5, height: 5))
        path.move(to: CGPoint(x: x + 6.5, y: y + 6.0))
        path.addLine(to: CGPoint(x: x + 6.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 9.5))
        path.addLine(to: CGPoint(x: x + 10.0, y: y + 9.5))
      case .close:
        path.move(to: CGPoint(x: x + 4.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 11.5, y: y + 11.5))
        path.move(to: CGPoint(x: x + 11.5, y: y + 4.5))
        path.addLine(to: CGPoint(x: x + 4.5, y: y + 11.5))
      }
    case .gnome:
      // Transcribed from GNOME Adwaita's 16x16 symbolic window control icons.
      switch kind {
      case .minimize:
        path.move(to: CGPoint(x: x + 4, y: y + 11))
        path.addLine(to: CGPoint(x: x + 12, y: y + 11))
      case .maximize:
        path.addRect(CGRect(x: x + 5, y: y + 5, width: 6, height: 6))
      case .restore:
        path.addRect(CGRect(x: x + 6, y: y + 6, width: 4, height: 4))
      case .close:
        path.move(to: CGPoint(x: x + 4.75, y: y + 4.75))
        path.addLine(to: CGPoint(x: x + 11.25, y: y + 11.25))
        path.move(to: CGPoint(x: x + 11.25, y: y + 4.75))
        path.addLine(to: CGPoint(x: x + 4.75, y: y + 11.25))
      }
    }
    return path
  }
}

#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

private struct MobileFilledButtonModifier: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.mobileButtonForeground) private var foreground

  @SwiftUI.ViewBuilder
  func body(content: Content) -> some SwiftUI.View {
    if #available(iOS 17, macOS 14, *) {
      let button = content
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
      if isEnabled, let foreground {
        button.foregroundStyle(foreground)
      } else {
        button
      }
    } else {
      let button = content.buttonStyle(.borderedProminent)
      if isEnabled, let foreground {
        button.foregroundStyle(foreground)
      } else {
        button
      }
    }
  }
}

private struct MobileSemanticButtonStyle: SwiftUI.ButtonStyle {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileButtonForeground) private var buttonForeground

  let style: ButtonStyle
  let fullWidth: Bool
  let shape: ButtonShape

  private func resolveColors(
    configuration: Configuration
  ) -> (fill: Color, text: Color, border: Color?) {
    let destructive = configuration.role == .destructive
    let baseInk: Color = destructive ? palette.danger : palette.accent

    switch style {
    case .filled, .glassProminent:
      let fill = isEnabled ? baseInk : palette.colorSurfaceInset
      let text = isEnabled
        ? (destructive ? palette.onFill(for: .danger) : (buttonForeground ?? palette.onAccent))
        : palette.colorContentSecondary
      return (fill, text, nil)
    case .tonal, .glass:
      let fill = isEnabled
        ? (destructive ? palette.dangerSurface : palette.accentSurface)
        : palette.colorSurfaceInset
      let text = isEnabled
        ? (destructive ? palette.dangerText : palette.accentText)
        : palette.colorContentSecondary
      return (fill, text, nil)
    case .outlined:
      let outlinedInk = destructive ? palette.dangerText : palette.accent
      let fill = configuration.isPressed ? outlinedInk.opacity(0.12) : .clear
      let text = isEnabled ? outlinedInk : Color.secondary.opacity(0.5)
      return (fill, text, text.opacity(0.6))
    case .plain:
      let fill = configuration.isPressed ? baseInk.opacity(0.10) : .clear
      let text = isEnabled ? baseInk : Color.secondary.opacity(0.5)
      return (fill, text, nil)
    }
  }

  func makeBody(configuration: Configuration) -> some SwiftUI.View {
    let colors = resolveColors(configuration: configuration)
    let label = configuration.label
      .font(fullWidth ? .body.weight(.semibold) : nil)
      .padding(.horizontal, style == .plain && !fullWidth ? 8 : 16)
      .padding(.vertical, fullWidth ? 13 : 8)
      .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: fullWidth ? 48 : nil)
      .foregroundStyle(colors.text)
      .opacity(configuration.isPressed && (style == .filled || style == .tonal || style == .glass || style == .glassProminent) ? 0.82 : 1)

    if shape == .capsule {
      label
        .background(colors.fill, in: Capsule())
        .overlay {
          if let borderColor = colors.border {
            Capsule().strokeBorder(borderColor, lineWidth: 1)
          }
        }
        .contentShape(Capsule())
    } else {
      let rect = RoundedRectangle(cornerRadius: 12, style: .continuous)
      label
        .background(colors.fill, in: rect)
        .overlay {
          if let borderColor = colors.border {
            rect.strokeBorder(borderColor, lineWidth: 1)
          }
        }
        .contentShape(rect)
    }
  }
}

public extension SwiftUI.View {
  /// Apply a cross-platform semantic button style, width mode, and corner shape.
  @SwiftUI.ViewBuilder
  func mobileButtonStyle(
    _ style: ButtonStyle,
    fullWidth: Bool = false,
    shape: ButtonShape = .capsule
  ) -> some SwiftUI.View {
    if fullWidth || shape == .rounded || style == .outlined {
      self.buttonStyle(
        MobileSemanticButtonStyle(
          style: style,
          fullWidth: fullWidth,
          shape: shape
        )
      )
    } else {
      switch style {
      case .filled:
        self.modifier(MobileFilledButtonModifier())
      case .tonal:
        if #available(iOS 17, macOS 14, *) {
          self.buttonStyle(.bordered).buttonBorderShape(.capsule)
        } else {
          self.buttonStyle(.bordered)
        }
      case .plain:
        self.buttonStyle(.borderless)
      case .glass:
        #if (os(iOS) || os(macOS)) && compiler(>=6.2)
        if #available(iOS 26.0, macOS 26.0, *) {
          self.buttonStyle(.glass)
        } else if #available(iOS 17, macOS 14, *) {
          self.buttonStyle(.bordered).buttonBorderShape(.capsule)
        } else {
          self.buttonStyle(.bordered)
        }
        #else
        if #available(iOS 17, macOS 14, *) {
          self.buttonStyle(.bordered).buttonBorderShape(.capsule)
        } else {
          self.buttonStyle(.bordered)
        }
        #endif
      case .glassProminent:
        #if (os(iOS) || os(macOS)) && compiler(>=6.2)
        if #available(iOS 26.0, macOS 26.0, *) {
          self.buttonStyle(.glassProminent)
        } else {
          self.modifier(MobileFilledButtonModifier())
        }
        #else
        self.modifier(MobileFilledButtonModifier())
        #endif
      case .outlined:
        self.buttonStyle(
          MobileSemanticButtonStyle(
            style: .outlined,
            fullWidth: false,
            shape: .capsule
          )
        )
      }
    }
  }

  /// Applies iOS 26 `.glass` or `.glassProminent` button style with safe fallback
  /// to capsule bordered / bordered-prominent styles on older OS versions.
  @SwiftUI.ViewBuilder
  func mobileGlassButtonStyle(prominent: Bool = false) -> some SwiftUI.View {
    mobileButtonStyle(prominent ? .glassProminent : .glass)
  }
}
#endif

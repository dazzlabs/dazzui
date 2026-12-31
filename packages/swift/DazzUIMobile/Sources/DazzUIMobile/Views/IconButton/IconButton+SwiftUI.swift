#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension IconButton: SwiftUI.View {
  public var body: some SwiftUI.View {
    IconButtonBody(button: self)
  }
}

private struct IconButtonBody: SwiftUI.View {
  let button: IconButton
  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack
  @Environment(\.isEnabled) private var isEnabled

  var body: some SwiftUI.View {
    let badgeText = IconButton.formattedBadgeCount(button.badgeCount)
    let control = SwiftUI.Button(action: button.action) {
      MobileVectorIconView(
        glyph: button.resolvedGlyph(pack: iconPack),
        size: CGFloat(button.iconSize)
      )
      .frame(width: CGFloat(button.size), height: CGFloat(button.size))
    }
    .buttonStyle(
      MobileIconButtonStyle(
        variant: button.effectiveVariant,
        tone: button.effectiveTone,
        palette: palette,
        isEnabled: isEnabled
      )
    )
    .overlay(alignment: .topTrailing) {
      if let badgeText {
        SwiftUI.Text(badgeText)
          .font(.caption2.weight(.bold))
          .foregroundStyle(palette.onFill(for: button.badgeTone))
          .padding(.horizontal, 4)
          .frame(minWidth: 16, minHeight: 16)
          .background(palette.fill(for: button.badgeTone), in: Capsule())
          .overlay(Capsule().strokeBorder(palette.colorSurface, lineWidth: 1.5))
          .offset(x: 3, y: -3)
          .allowsHitTesting(false)
          .accessibilityHidden(true)
      }
    }
    .accessibilityLabel(button.accessibilityLabel)
    .accessibilityAddTraits(button.isSelected ? .isSelected : [])

    if let badgeText {
      control.accessibilityValue(badgeText)
    } else {
      control
    }
  }
}

private struct MobileIconButtonStyle: SwiftUI.ButtonStyle {
  let variant: IconButtonVariant
  let tone: Tone
  let palette: Palette
  let isEnabled: Bool

  func makeBody(configuration: Configuration) -> some SwiftUI.View {
    let (background, foreground, border): (Color, Color, Color?) = {
      switch variant {
      case .circular:
        if tone == .neutral {
          return (palette.colorSurfaceInset, palette.colorContent, palette.separator)
        }
        return (palette.fill(for: tone), palette.onFill(for: tone), nil)
      case .tinted:
        return (palette.surface(for: tone), palette.ink(for: tone), nil)
      case .borderless:
        let ink = tone == .neutral ? palette.colorContent : palette.ink(for: tone)
        let wash = configuration.isPressed ? ink.opacity(0.12) : .clear
        return (wash, ink, nil)
      }
    }()

    configuration.label
      .foregroundStyle(isEnabled ? foreground : palette.colorContentSecondary.opacity(0.5))
      .background(isEnabled ? background : (variant == .borderless ? .clear : palette.colorSurfaceInset), in: Circle())
      .overlay {
        if let border {
          Circle().strokeBorder(border, lineWidth: 1)
        }
      }
      .opacity(configuration.isPressed && variant != .borderless ? 0.8 : 1)
      .contentShape(Circle())
  }
}
#endif

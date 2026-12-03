import SwiftUI

/// Detached circular floating action button styled with ``Palette``.
public struct MobileFloatingActionButton: View {
  @Environment(\.mobilePalette) private var palette

  public let systemImage: String
  public let accessibilityLabel: String
  public let isDisabled: Bool
  public let size: CGFloat
  public let action: () -> Void

  public init(
    systemImage: String = "plus",
    accessibilityLabel: String,
    isDisabled: Bool = false,
    size: CGFloat = 54,
    action: @escaping () -> Void
  ) {
    self.systemImage = systemImage
    self.accessibilityLabel = accessibilityLabel
    self.isDisabled = isDisabled
    self.size = size
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: systemImage)
        .font(.system(size: 20, weight: .semibold))
        .foregroundStyle(palette.onAccent)
        .frame(width: size, height: size)
        .background(palette.accent, in: Circle())
        .shadow(
          color: Color.black.opacity(palette.isDark ? 0.44 : 0.18),
          radius: 14,
          x: 0,
          y: 6
        )
        .opacity(isDisabled ? 0.42 : 1.0)
    }
    .buttonStyle(.plain)
    .disabled(isDisabled)
    .accessibilityLabel(accessibilityLabel)
  }
}

/// Circular chrome icon button for mobile navigation headers and toolbars.
public struct MobileIconButton: View {
  @Environment(\.mobilePalette) private var palette

  public let systemImage: String
  public let accessibilityLabel: String
  public let tone: MobileTone?
  public let size: CGFloat
  public let action: () -> Void

  public init(
    systemImage: String,
    accessibilityLabel: String,
    tone: MobileTone? = nil,
    size: CGFloat = 34,
    action: @escaping () -> Void
  ) {
    self.systemImage = systemImage
    self.accessibilityLabel = accessibilityLabel
    self.tone = tone
    self.size = size
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: systemImage)
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(tone.map { palette.ink(for: $0) } ?? palette.colorContent)
        .frame(width: size, height: size)
        .background(
          tone.map { palette.surface(for: $0) } ?? palette.colorSurfaceMuted,
          in: Circle()
        )
        .overlay(
          Circle()
            .strokeBorder(
              tone.map { palette.hairline(for: $0) } ?? palette.separator,
              lineWidth: 1
            )
        )
    }
    .buttonStyle(.plain)
    .accessibilityLabel(accessibilityLabel)
  }
}

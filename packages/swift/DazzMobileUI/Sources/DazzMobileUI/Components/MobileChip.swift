import SwiftUI

/// Interactive capsule filter or selection chip styled with ``Palette``.
public struct MobileChip: View {
  @Environment(\.mobilePalette) private var palette

  public let title: String
  public let isSelected: Bool
  public let systemImage: String?
  public let dotTone: MobileTone?
  public let badgeCount: Int?
  public let badgeTone: MobileTone
  public let action: () -> Void

  public init(
    _ title: String,
    isSelected: Bool = false,
    systemImage: String? = nil,
    dotTone: MobileTone? = nil,
    badgeCount: Int? = nil,
    badgeTone: MobileTone = .warning,
    action: @escaping () -> Void
  ) {
    self.title = title
    self.isSelected = isSelected
    self.systemImage = systemImage
    self.dotTone = dotTone
    self.badgeCount = badgeCount
    self.badgeTone = badgeTone
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      HStack(spacing: 6) {
        if let dotTone {
          Circle()
            .fill(isSelected ? palette.onAccent : palette.fill(for: dotTone))
            .frame(width: 6.5, height: 6.5)
        }

        if let systemImage {
          Image(systemName: systemImage)
            .font(.caption2.weight(.semibold))
        }

        Text(title)
          .font(.caption.weight(.semibold))
          .lineLimit(1)

        if let badgeCount, badgeCount > 0 {
          Text(badgeCount > 99 ? "99+" : "\(badgeCount)")
            .font(.caption2.weight(.bold).monospaced())
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(
              isSelected ? palette.onAccent.opacity(0.22) : palette.surface(for: badgeTone),
              in: Capsule()
            )
            .foregroundStyle(isSelected ? palette.onAccent : palette.ink(for: badgeTone))
        }
      }
      .foregroundStyle(isSelected ? palette.onAccent : palette.colorContent)
      .padding(.horizontal, 12)
      .padding(.vertical, 7)
      .background(
        isSelected ? palette.accent : palette.colorSurfaceMuted,
        in: Capsule()
      )
      .overlay(
        Capsule()
          .strokeBorder(isSelected ? Color.clear : palette.separator, lineWidth: 1)
      )
      .contentShape(Capsule())
    }
    .buttonStyle(.plain)
  }
}

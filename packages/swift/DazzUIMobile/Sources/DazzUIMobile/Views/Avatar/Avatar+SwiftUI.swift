#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Avatar: SwiftUI.View {
  public var body: some SwiftUI.View {
    AvatarBody(avatar: self)
  }
}

private struct AvatarBody: SwiftUI.View {
  let avatar: Avatar
  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack

  private var side: CGFloat { CGFloat(avatar.size.dimension) }
  private var radius: CGFloat { CGFloat(avatar.size.cornerRadius(for: avatar.shape)) }

  private var combinedAccessibilityLabel: String {
    if let badgeLabel = avatar.badge?.accessibilityLabel, !badgeLabel.isEmpty {
      return "\(avatar.name), \(badgeLabel)"
    }
    return avatar.name
  }

  var body: some SwiftUI.View {
    let baseShape = RoundedRectangle(
      cornerRadius: radius,
      style: avatar.shape == .circle ? .circular : .continuous
    )
    let surface = palette.surface(for: avatar.tone)
    let ink = palette.ink(for: avatar.tone)

    ZStack {
      switch avatar.content {
      case .initials(let text):
        SwiftUI.Text(text)
          .font(.system(size: CGFloat(avatar.size.fontSize), weight: .semibold))
          .foregroundStyle(ink)
          .lineLimit(1)
          .minimumScaleFactor(0.6)
      case .icon(let name):
        MobileVectorIconView(
          name: name,
          size: CGFloat(avatar.size.iconSize),
          pack: iconPack
        )
        .foregroundStyle(ink)
      }
    }
    .frame(width: side, height: side)
    .background(surface)
    .overlay {
      if let image = avatar.image {
        image
          .resizable()
          .scaledToFill()
      }
    }
    .clipShape(baseShape)
    .overlay(alignment: .bottomTrailing) {
      if let badge = avatar.badge {
        badgeOverlay(badge)
          .offset(
            x: avatar.shape == .circle ? 1 : 3,
            y: avatar.shape == .circle ? 1 : 3
          )
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(combinedAccessibilityLabel)
    .accessibilityAddTraits(.isImage)
  }

  @SwiftUI.ViewBuilder
  private func badgeOverlay(_ badge: AvatarBadge) -> some SwiftUI.View {
    let diameter = CGFloat(badge.icon == nil ? avatar.size.badgeDotDiameter : avatar.size.badgeDiameter)
    let ringWidth: CGFloat = avatar.size == .small ? 1.5 : 2
    let fill = palette.fill(for: badge.tone)
    let onFill = palette.onFill(for: badge.tone)

    ZStack {
      Circle().fill(fill)
      if let icon = badge.icon {
        MobileVectorIconView(
          name: icon,
          size: CGFloat(avatar.size.badgeIconSize),
          pack: iconPack
        )
        .foregroundStyle(onFill)
      }
    }
    .frame(width: diameter, height: diameter)
    .overlay(
      Circle().strokeBorder(palette.colorSurface, lineWidth: ringWidth)
    )
  }
}
#endif

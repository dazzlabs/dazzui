#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Avatar: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let colors = context.tintedColors(for: tone)
    let side = size.dimension
    let radius = size.cornerRadius(for: shape)

    SwiftCompose.Box(contentAlignment: .bottomEnd) {
      SwiftCompose.Box(
        contentAlignment: .center,
        modifier: .empty
          .width(side)
          .height(side)
          .clipRounded(radius)
          .background(colors.container)
      ) {
        switch content {
        case .initials(let text):
          SwiftCompose.Text(
            text,
            fontSize: size.fontSize,
            fontWeight: .semiBold,
            color: colors.content,
            maxLines: 1
          )
        case .icon(let icon):
          composeVectorIcon(
            icon,
            size: size.iconSize,
            tone: nil,
            description: name,
            context: context,
            tint: colors.content
          )
        }
      }

      if let badge {
        let badgeColors = context.solidToneColors(for: badge.tone)
        let ringColor = context.surfaces.row(dark: context.isDark)
        let diameter = badge.icon == nil ? size.badgeDotDiameter : size.badgeDiameter
        let ringWidth = size == .small ? 1.5 : 2.0

        SwiftCompose.Box(
          contentAlignment: .center,
          modifier: .empty
            .width(diameter)
            .height(diameter)
            .clipRounded(diameter / 2)
            .background(badgeColors.container)
            .border(width: ringWidth, color: ringColor, cornerRadius: diameter / 2)
        ) {
          if let icon = badge.icon {
            composeVectorIcon(
              icon,
              size: size.badgeIconSize,
              tone: nil,
              description: badge.accessibilityLabel,
              context: context,
              tint: badgeColors.content
            )
          }
        }
      }
    }
  }
}
#endif

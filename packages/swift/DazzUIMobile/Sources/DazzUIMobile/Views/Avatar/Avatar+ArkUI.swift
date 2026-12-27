#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Avatar: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let colors = context.tintedColors(for: tone)
    let side = size.dimension
    let radius = size.cornerRadius(for: shape)

    SwiftArkUI.Stack(alignContent: .bottomEnd) {
      SwiftArkUI.Stack(
        alignContent: .center,
        modifier: .empty
          .width(side)
          .height(side)
          .backgroundColor(colors.container)
          .borderRadius(radius)
      ) {
        switch content {
        case .initials(let text):
          SwiftArkUI.Text(
            text,
            fontSize: size.fontSize,
            fontWeight: .bold,
            fontColor: colors.content,
            maxLines: 1
          )
        case .icon(let icon):
          arkUIVectorIcon(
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
        let ringColor = context.scheme.backgroundPrimary
        let diameter = badge.icon == nil ? size.badgeDotDiameter : size.badgeDiameter
        let ringWidth = size == .small ? 1.5 : 2.0

        SwiftArkUI.Stack(
          alignContent: .center,
          modifier: .empty
            .width(diameter)
            .height(diameter)
            .backgroundColor(badgeColors.container)
            .border(width: ringWidth, color: ringColor)
            .borderRadius(diameter / 2)
        ) {
          if let icon = badge.icon {
            arkUIVectorIcon(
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

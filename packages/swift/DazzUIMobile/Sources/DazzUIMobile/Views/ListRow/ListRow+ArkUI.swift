#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension ListRow: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let mod: ArkUIModifier = onTap.map { ArkUIModifier.empty.onClick($0) } ?? .empty
    SwiftArkUI.ListItem(
      title: title,
      subtitle: subtitle,
      modifier: mod,
      leading: {
        if let leadingIcon {
          arkUIVectorIcon(leadingIcon, size: 22, tone: .accent, description: nil, context: context)
        } else {
          EmptyArkUIElement()
        }
      },
      trailing: {
        if let trailingBadge, !trailingBadge.isEmpty {
          SwiftArkUI.Text(trailingBadge, fontColor: context.scheme.fontEmphasize)
        } else if let trailingText, !trailingText.isEmpty {
          SwiftArkUI.Text(trailingText, fontColor: context.scheme.fontSecondary)
        } else if onTap != nil {
          arkUIVectorIcon(.chevronRight, size: 18, tone: .neutral, description: nil, context: context)
        } else {
          EmptyArkUIElement()
        }
      }
    )
  }
}
#endif

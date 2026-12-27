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
        if let leadingView {
          leadingView
        } else if let leadingIcon {
          SwiftArkUI.Row(
            modifier: .empty.padding(8).backgroundColor(context.scheme.compEmphasizeSecondary).borderRadius(10)
          ) {
            arkUIVectorIcon(leadingIcon, size: 20, tone: .accent, description: nil, context: context)
          }
        } else {
          EmptyArkUIElement()
        }
      },
      trailing: {
        if let trailingView {
          trailingView
        } else if let trailingBadge, !trailingBadge.isEmpty {
          SwiftArkUI.Text(trailingBadge, fontColor: context.scheme.fontEmphasize)
        } else if let trailingText, !trailingText.isEmpty {
          SwiftArkUI.Text(trailingText, fontColor: context.scheme.fontSecondary)
        } else if onTap != nil {
          arkUIVectorIcon(.chevronRight, size: 16, tone: nil, description: nil, context: context)
            .opacity(0.55)
        } else {
          EmptyArkUIElement()
        }
      }
    )
  }
}
#endif

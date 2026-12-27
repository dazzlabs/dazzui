#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension ListRow: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let mod: ComposeModifier = onTap.map { ComposeModifier.empty.fillMaxWidth().clickable($0) }
      ?? .empty.fillMaxWidth()
    SwiftCompose.ListItem(
      modifier: mod,
      headlineContent: {
        SwiftCompose.Text(title)
      },
      supportingContent: {
        if let subtitle, !subtitle.isEmpty {
          SwiftCompose.Text(subtitle)
        } else {
          EmptyComposeElement()
        }
      },
      leadingContent: {
        if let leadingIcon {
          composeVectorIcon(leadingIcon, size: 24, tone: .accent, description: nil, context: context)
        } else {
          EmptyComposeElement()
        }
      },
      trailingContent: {
        if let trailingBadge, !trailingBadge.isEmpty {
          SwiftCompose.Badge(
            text: trailingBadge,
            containerColor: context.scheme.primary,
            contentColor: context.scheme.onPrimary
          )
        } else if let trailingText, !trailingText.isEmpty {
          SwiftCompose.Text(trailingText)
        } else if onTap != nil {
          composeVectorIcon(.chevronRight, size: 18, tone: .neutral, description: nil, context: context)
        } else {
          EmptyComposeElement()
        }
      }
    )
  }
}
#endif

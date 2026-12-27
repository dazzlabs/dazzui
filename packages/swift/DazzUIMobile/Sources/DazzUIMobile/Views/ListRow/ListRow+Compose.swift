#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension ListRow: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let mod: ComposeModifier = onTap.map { ComposeModifier.empty.fillMaxWidth().clickable($0) }
      ?? .empty.fillMaxWidth()
    SwiftCompose.ListItem(
      modifier: mod.clipRounded(4),
      headlineContent: {
        SwiftCompose.Text(title, typography: .titleMedium)
      },
      supportingContent: {
        if let subtitle, !subtitle.isEmpty {
          SwiftCompose.Text(subtitle, typography: .bodyMedium)
        } else {
          EmptyComposeElement()
        }
      },
      leadingContent: {
        if let leadingView {
          leadingView
        } else if let leadingIcon {
          SwiftCompose.Box(
            modifier: .empty.clipRounded(12).background(context.surfaces.secondaryContainer).padding(8)
          ) {
            composeVectorIcon(leadingIcon, size: 20, tone: nil, description: nil, context: context,
              tint: context.surfaces.onSecondaryContainer)
          }
        } else {
          EmptyComposeElement()
        }
      },
      trailingContent: {
        if let trailingView {
          trailingView
        } else if let trailingBadge, !trailingBadge.isEmpty {
          SwiftCompose.Badge(
            text: trailingBadge,
            containerColor: context.scheme.primary,
            contentColor: context.scheme.onPrimary
          )
        } else if let trailingText, !trailingText.isEmpty {
          SwiftCompose.Text(trailingText, typography: .labelMedium)
        } else {
          EmptyComposeElement()
        }
      }
    )
  }
}
#endif

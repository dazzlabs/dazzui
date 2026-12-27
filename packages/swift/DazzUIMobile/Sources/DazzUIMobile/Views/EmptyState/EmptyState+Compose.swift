#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension EmptyState: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    SwiftCompose.Column(
      verticalSpacing: 14,
      horizontalAlignment: .centerHorizontally,
      modifier: .empty.fillMaxWidth().padding(horizontal: 24, vertical: 40)
    ) {
      if let customIcon {
        customIcon
      } else if let iconName {
        SwiftCompose.Box(
          contentAlignment: .center,
          modifier: .empty
            .width(64)
            .height(64)
            .clipRounded(32)
            .background(context.surfaces.surfaceContainerHighest)
        ) {
          composeVectorIcon(
            iconName,
            size: 28,
            tone: .neutral,
            description: nil,
            context: context
          )
        }
      }

      SwiftCompose.Column(verticalSpacing: 6, horizontalAlignment: .centerHorizontally) {
        SwiftCompose.Text(
          title,
          fontSize: 17,
          fontWeight: .semiBold,
          color: context.surfaces.onSurface
        )
        if let description, !description.isEmpty {
          SwiftCompose.Text(
            description,
            fontSize: 14,
            color: context.surfaces.onSurfaceVariant
          )
        }
      }

      if primaryAction != nil || secondaryAction != nil {
        SwiftCompose.Row(
          horizontalSpacing: 12,
          verticalAlignment: .centerVertically
        ) {
          if let secondaryAction {
            actionButton(secondaryAction, variant: .outlined, context: context)
          }
          if let primaryAction {
            actionButton(primaryAction, variant: .filled, context: context)
          }
        }
      }
    }
  }

  private func actionButton(
    _ action: MobileFeedbackAction,
    variant: SwiftCompose.ButtonVariant,
    context: ComposeRenderContext
  ) -> SwiftCompose.Button {
    if action.role == .destructive {
      return SwiftCompose.Button(
        variant: .outlined,
        enabled: context.isEnabled,
        onClick: action.action
      ) {
        SwiftCompose.Text(
          action.title,
          color: context.isEnabled ? context.scheme.error : nil
        )
      }
    }
    return SwiftCompose.Button(
      action.title,
      variant: variant,
      enabled: context.isEnabled,
      onClick: action.action
    )
  }
}
#endif

#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension EmptyState: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    SwiftArkUI.Column(
      space: 14,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(horizontal: 24, vertical: 40)
    ) {
      if let customIcon {
        customIcon
      } else if let iconName {
        SwiftArkUI.Stack(
          alignContent: .center,
          modifier: .empty
            .width(64)
            .height(64)
            .backgroundColor(context.scheme.compBackgroundSecondary)
            .borderRadius(32)
        ) {
          arkUIFeedbackIcon(
            iconName,
            size: 28,
            color: context.scheme.fontSecondary,
            description: nil,
            context: context
          )
        }
      }

      SwiftArkUI.Column(space: 6, alignItems: .center) {
        SwiftArkUI.Text(
          title,
          fontSize: 17,
          fontWeight: .medium,
          fontColor: context.scheme.fontPrimary
        )
        if let description, !description.isEmpty {
          SwiftArkUI.Text(
            description,
            fontSize: 14,
            fontColor: context.scheme.fontSecondary
          )
        }
      }

      if primaryAction != nil || secondaryAction != nil {
        SwiftArkUI.Row(space: 12, alignItems: .center) {
          if let secondaryAction {
            actionButton(secondaryAction, outlined: true, context: context)
          }
          if let primaryAction {
            actionButton(primaryAction, outlined: false, context: context)
          }
        }
      }
    }
  }

  private func actionButton(
    _ action: MobileFeedbackAction,
    outlined: Bool,
    context: ArkUIRenderContext
  ) -> SwiftArkUI.Button {
    let destructive = action.role == .destructive
    let border = destructive ? context.scheme.alert : context.divider
    let modifier: ArkUIModifier = outlined || destructive
      ? .empty.border(width: 1, color: border).borderRadius(999)
      : .empty
    return SwiftArkUI.Button(
      action.title,
      buttonStyle: destructive || outlined ? .textual : .emphasized,
      fontColor: destructive ? (context.isEnabled ? context.scheme.alert : nil) : nil,
      enabled: context.isEnabled,
      modifier: modifier,
      onClick: action.action
    )
  }
}
#endif

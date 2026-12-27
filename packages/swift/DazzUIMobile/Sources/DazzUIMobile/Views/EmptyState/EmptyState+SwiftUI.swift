#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension EmptyState: SwiftUI.View {
  public var body: some SwiftUI.View {
    EmptyStateBody(
      title: title,
      description: description,
      iconName: iconName,
      customIcon: customIcon,
      primaryAction: primaryAction,
      secondaryAction: secondaryAction
    )
  }
}

private struct EmptyStateBody: SwiftUI.View {
  let title: String
  let description: String?
  let iconName: MobileIconName?
  let customIcon: AnyView?
  let primaryAction: MobileFeedbackAction?
  let secondaryAction: MobileFeedbackAction?

  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack

  var body: some SwiftUI.View {
    SwiftUI.VStack(spacing: 14) {
      if let customIcon {
        customIcon
          .foregroundStyle(palette.colorContentSecondary)
      } else if let iconName {
        ZStack {
          Circle()
            .fill(palette.colorSurfaceInset)
            .frame(width: 64, height: 64)
          MobileVectorIconView(name: iconName, size: 28, pack: iconPack)
            .foregroundStyle(palette.colorContentSecondary)
        }
        .accessibilityHidden(true)
      }

      SwiftUI.VStack(spacing: 6) {
        SwiftUI.Text(title)
          .font(.headline)
          .foregroundStyle(palette.colorContent)
          .multilineTextAlignment(.center)
        if let description, !description.isEmpty {
          SwiftUI.Text(description)
            .font(.subheadline)
            .foregroundStyle(palette.colorContentSecondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: 300)
        }
      }

      if primaryAction != nil || secondaryAction != nil {
        SwiftUI.HStack(spacing: 12) {
          if let secondaryAction {
            SwiftUI.Button(
              secondaryAction.title,
              role: secondaryAction.role,
              action: secondaryAction.action
            )
            .mobileButtonStyle(.outlined)
          }
          if let primaryAction {
            SwiftUI.Button(
              primaryAction.title,
              role: primaryAction.role,
              action: primaryAction.action
            )
            .mobileButtonStyle(.filled)
          }
        }
        .padding(.top, 4)
      }
    }
    .padding(.vertical, 40)
    .padding(.horizontal, 24)
    .frame(maxWidth: .infinity)
  }
}
#endif

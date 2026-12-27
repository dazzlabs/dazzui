#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension ListRow: SwiftUI.View {
  public var body: some SwiftUI.View {
    ListRowBody(
      title: title,
      subtitle: subtitle,
      leadingIcon: leadingIcon,
      trailingText: trailingText,
      trailingBadge: trailingBadge,
      leadingView: leadingView,
      trailingView: trailingView,
      onTap: onTap
    )
  }
}

private struct ListRowBody: SwiftUI.View {
  let title: String
  let subtitle: String?
  let leadingIcon: MobileIconName?
  let trailingText: String?
  let trailingBadge: String?
  let leadingView: AnyView?
  let trailingView: AnyView?
  let onTap: (() -> Void)?
  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack

  @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 22

  private var labels: some SwiftUI.View {
    SwiftUI.VStack(alignment: .leading, spacing: 2) {
      SwiftUI.Text(title)
        .foregroundStyle(palette.colorContent)
      if let subtitle, !subtitle.isEmpty {
        SwiftUI.Text(subtitle)
          .font(.subheadline)
          .foregroundStyle(palette.colorContentSecondary)
      }
    }
  }

  var body: some SwiftUI.View {
    let rowContent = SwiftUI.HStack(spacing: 12) {
      if let leadingView {
        leadingView
        labels
      } else if let leadingIcon {
        SwiftUI.Label {
          labels
        } icon: {
          MobileVectorIconView(name: leadingIcon, size: iconSize, pack: iconPack)
            .foregroundStyle(.tint)
            .accessibilityHidden(true)
        }
      } else {
        labels
      }
      SwiftUI.Spacer()
      if let trailingView {
        trailingView
          .fixedSize(horizontal: true, vertical: false)
      } else if let trailingText, !trailingText.isEmpty {
        SwiftUI.Text(trailingText).foregroundStyle(palette.colorContentSecondary)
      } else if onTap != nil && trailingBadge == nil {
        MobileVectorIconView(name: .chevronRight, size: 15, pack: iconPack)
          .foregroundStyle(.tertiary)
          .accessibilityHidden(true)
      }
    }
    .badge(trailingView == nil ? trailingBadge.map { SwiftUI.Text($0) } : nil)

    if let onTap {
      SwiftUI.Button(action: onTap) { rowContent.contentShape(Rectangle()) }
        .buttonStyle(.plain)
    } else {
      rowContent
    }
  }
}
#endif

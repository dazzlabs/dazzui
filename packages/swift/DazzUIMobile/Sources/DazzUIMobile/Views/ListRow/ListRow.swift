#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
typealias ListRowSlotPayload = any ComposeElement
#elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI
typealias ListRowSlotPayload = any ArkUIElement
#else
import SwiftUI
typealias ListRowSlotPayload = AnyView
#endif

private func eraseListRowSlot<Content: View>(_ content: Content) -> ListRowSlotPayload {
  #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
  content
  #elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
  content
  #else
  AnyView(content)
  #endif
}

/// Native list row with optional subtitle, leading icon or custom view,
/// trailing text/badge or custom view, and tap action.
public struct ListRow {
  let title: String
  let subtitle: String?
  let leadingIcon: MobileIconName?
  let trailingText: String?
  let trailingBadge: String?
  let leadingView: ListRowSlotPayload?
  let trailingView: ListRowSlotPayload?
  let onTap: (() -> Void)?

  public init(
    title: String,
    subtitle: String? = nil,
    leadingIcon: MobileIconName? = nil,
    trailingText: String? = nil,
    trailingBadge: String? = nil,
    onTap: (() -> Void)? = nil
  ) {
    self.title = title
    self.subtitle = subtitle
    self.leadingIcon = leadingIcon
    self.trailingText = trailingText
    self.trailingBadge = trailingBadge
    self.leadingView = nil
    self.trailingView = nil
    self.onTap = onTap
  }

  public init<Leading: View, Trailing: View>(
    title: String,
    subtitle: String? = nil,
    onTap: (() -> Void)? = nil,
    @ViewBuilder leading: () -> Leading,
    @ViewBuilder trailing: () -> Trailing
  ) {
    self.title = title
    self.subtitle = subtitle
    self.leadingIcon = nil
    self.trailingText = nil
    self.trailingBadge = nil
    self.leadingView = eraseListRowSlot(leading())
    self.trailingView = eraseListRowSlot(trailing())
    self.onTap = onTap
  }

  public init<Leading: View>(
    title: String,
    subtitle: String? = nil,
    trailingText: String? = nil,
    trailingBadge: String? = nil,
    onTap: (() -> Void)? = nil,
    @ViewBuilder leading: () -> Leading
  ) {
    self.title = title
    self.subtitle = subtitle
    self.leadingIcon = nil
    self.trailingText = trailingText
    self.trailingBadge = trailingBadge
    self.leadingView = eraseListRowSlot(leading())
    self.trailingView = nil
    self.onTap = onTap
  }

  public init<Trailing: View>(
    title: String,
    subtitle: String? = nil,
    leadingIcon: MobileIconName? = nil,
    onTap: (() -> Void)? = nil,
    @ViewBuilder trailing: () -> Trailing
  ) {
    self.title = title
    self.subtitle = subtitle
    self.leadingIcon = leadingIcon
    self.trailingText = nil
    self.trailingBadge = nil
    self.leadingView = nil
    self.trailingView = eraseListRowSlot(trailing())
    self.onTap = onTap
  }
}

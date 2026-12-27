#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
typealias FeedbackViewPayload = any ComposeElement
func eraseFeedbackView<V: View>(_ view: V) -> FeedbackViewPayload { view }
#elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI
typealias FeedbackViewPayload = any ArkUIElement
func eraseFeedbackView<V: View>(_ view: V) -> FeedbackViewPayload { view }
#else
import SwiftUI
typealias FeedbackViewPayload = AnyView
func eraseFeedbackView<V: View>(_ view: V) -> FeedbackViewPayload { AnyView(view) }
#endif

/// Action button label, optional role, and callback shared by feedback components.
public struct MobileFeedbackAction {
  public let title: String
  public let role: ButtonRole?
  public let action: () -> Void

  public init(
    _ title: String,
    role: ButtonRole? = nil,
    action: @escaping () -> Void
  ) {
    self.title = title
    self.role = role
    self.action = action
  }
}

/// Inset semantic notice card using the active theme's surface, hairline, and ink roles.
public struct Callout {
  let message: String
  let title: String?
  let tone: MobileTone
  let icon: MobileIconName?
  let action: MobileFeedbackAction?
  let dismissLabel: String
  let onDismiss: (() -> Void)?

  public init(
    _ message: String,
    title: String? = nil,
    tone: MobileTone = .neutral,
    icon: MobileIconName? = nil,
    action: MobileFeedbackAction? = nil,
    dismissLabel: String = "Dismiss",
    onDismiss: (() -> Void)? = nil
  ) {
    self.message = message
    self.title = title
    self.tone = tone
    self.icon = icon
    self.action = action
    self.dismissLabel = dismissLabel
    self.onDismiss = onDismiss
  }
}

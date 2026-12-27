#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
typealias MobileViewPayload = any ComposeElement
#elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI
typealias MobileViewPayload = any ArkUIElement
#else
import SwiftUI
typealias MobileViewPayload = AnyView
#endif

func wrapMobilePayload<Content: View>(_ content: Content, key: String) -> MobileViewPayload {
  #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
  return KeyedElement(key: key, content: content)
  #elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
  return KeyedElement(key: key, content: content)
  #else
  return AnyView(content)
  #endif
}

/// Standalone navigation page with title bar, optional back action, trailing toolbar slot, and transient toast/snackbar.
public struct NavigationPage<Content: View> {
  let title: String
  let showBack: Bool
  let onBack: (() -> Void)?
  let largeTitle: Bool
  let toastMessage: String?
  let toastRevision: Int
  let toastTone: MobileTone
  let toastIcon: MobileIconName?
  let trailing: MobileViewPayload?
  let content: Content

  public init(
    title: String,
    showBack: Bool = false,
    onBack: (() -> Void)? = nil,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: MobileTone = .neutral,
    toastIcon: MobileIconName? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.title = title
    self.showBack = showBack
    self.onBack = onBack
    self.largeTitle = largeTitle
    self.toastMessage = toastMessage
    self.toastRevision = toastRevision
    self.toastTone = toastTone
    self.toastIcon = toastIcon
    self.trailing = nil
    self.content = content()
  }

  public init<Trailing: View>(
    title: String,
    showBack: Bool = false,
    onBack: (() -> Void)? = nil,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: MobileTone = .neutral,
    toastIcon: MobileIconName? = nil,
    @ViewBuilder trailing: () -> Trailing,
    @ViewBuilder content: () -> Content
  ) {
    self.title = title
    self.showBack = showBack
    self.onBack = onBack
    self.largeTitle = largeTitle
    self.toastMessage = toastMessage
    self.toastRevision = toastRevision
    self.toastTone = toastTone
    self.toastIcon = toastIcon
    self.trailing = wrapMobilePayload(trailing(), key: "nav:trailing")
    self.content = content()
  }
}

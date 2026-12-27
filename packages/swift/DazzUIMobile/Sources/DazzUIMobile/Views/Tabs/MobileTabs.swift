#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
typealias TabViewPayload = any ComposeElement
#elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI
typealias TabViewPayload = any ArkUIElement
#else
import SwiftUI
typealias TabViewPayload = AnyView
#endif

/// A pushed navigation destination hosted inside a ``MobileTab``.
public struct MobileTabDestination {
  public let id: String
  public let title: String
  public let largeTitle: Bool
  public let onBack: () -> Void
  public let toastMessage: String?
  public let toastRevision: Int
  public let toastTone: MobileTone
  public let toastIcon: MobileIconName?
  let content: TabViewPayload

  public init<Content: View>(
    id: String,
    title: String,
    largeTitle: Bool = false,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: MobileTone = .neutral,
    toastIcon: MobileIconName? = nil,
    onBack: @escaping () -> Void,
    @ViewBuilder content: () -> Content
  ) {
    self.id = id
    self.title = title
    self.largeTitle = largeTitle
    self.toastMessage = toastMessage
    self.toastRevision = toastRevision
    self.toastTone = toastTone
    self.toastIcon = toastIcon
    self.onBack = onBack
    #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
    self.content = KeyedElement(key: "dest:\(id)", content: content())
    #elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
    self.content = KeyedElement(key: "dest:\(id)", content: content())
    #else
    self.content = AnyView(content())
    #endif
  }
}

/// A single tab entry inside ``MobileTabs``.
public struct MobileTab {
  public let id: String
  public let title: String
  public let icon: MobileIconName
  public let largeTitle: Bool
  public let toastMessage: String?
  public let toastRevision: Int
  public let toastTone: MobileTone
  public let toastIcon: MobileIconName?
  public let destination: MobileTabDestination?
  let root: TabViewPayload

  public init<Content: View>(
    id: String,
    title: String,
    icon: MobileIconName,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: MobileTone = .neutral,
    toastIcon: MobileIconName? = nil,
    destination: MobileTabDestination? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.id = id
    self.title = title
    self.icon = icon
    self.largeTitle = largeTitle
    self.toastMessage = toastMessage
    self.toastRevision = toastRevision
    self.toastTone = toastTone
    self.toastIcon = toastIcon
    self.destination = destination
    #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
    self.root = KeyedElement(key: "tab:\(id)", content: content())
    #elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
    self.root = KeyedElement(key: "tab:\(id)", content: content())
    #else
    self.root = AnyView(content())
    #endif
  }
}

/// Result builder for composing ``MobileTab`` entries inside ``MobileTabs``.
@resultBuilder
public enum MobileTabBuilder {
  public static func buildExpression(_ expression: MobileTab) -> [MobileTab] {
    [expression]
  }

  public static func buildBlock(_ components: [MobileTab]...) -> [MobileTab] {
    components.flatMap { $0 }
  }

  public static func buildOptional(_ component: [MobileTab]?) -> [MobileTab] {
    component ?? []
  }

  public static func buildEither(first component: [MobileTab]) -> [MobileTab] {
    component
  }

  public static func buildEither(second component: [MobileTab]) -> [MobileTab] {
    component
  }

  public static func buildArray(_ components: [[MobileTab]]) -> [MobileTab] {
    components.flatMap { $0 }
  }
}

/// Cross-platform tabbed navigation container.
public struct MobileTabs {
  @Binding var selection: Int
  let tabs: [MobileTab]

  public init(
    selection: Binding<Int>,
    @MobileTabBuilder tabs: () -> [MobileTab]
  ) {
    self._selection = selection
    self.tabs = tabs()
  }
}

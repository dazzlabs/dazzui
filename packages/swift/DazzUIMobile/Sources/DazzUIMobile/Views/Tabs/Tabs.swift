/// Unread badge indicator shown on a ``Tab`` item.
public enum TabBadge: Equatable, Hashable, Sendable {
  /// Compact dot indicator without a numeric count.
  case dot
  /// Numeric count badge (values `<= 0` are hidden; values above `99` display as `99+`).
  case count(Int)
  /// Short custom text badge (empty text is hidden).
  case text(String)

  enum Resolved: Equatable {
    case dot
    case count(Int)
    case text(String)

    var displayText: String? {
      switch self {
      case .dot:
        return nil
      case .count(let value):
        return value > 99 ? "99+" : "\(value)"
      case .text(let value):
        return value
      }
    }
  }

  var resolved: Resolved? {
    switch self {
    case .dot:
      return .dot
    case .count(let value):
      guard value > 0 else { return nil }
      return .count(value)
    case .text(let value):
      guard !value.isEmpty else { return nil }
      return .text(value)
    }
  }
}

/// A pushed navigation destination hosted inside a ``Tab``.
public struct TabDestination {
  public let id: String
  public let title: String
  public let largeTitle: Bool
  public let onBack: () -> Void
  public let toastMessage: String?
  public let toastRevision: Int
  public let toastTone: Tone
  public let toastIcon: IconName?
  let trailing: MobileViewPayload?
  let content: MobileViewPayload

  public init<Content: View>(
    id: String,
    title: String,
    largeTitle: Bool = false,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: Tone = .neutral,
    toastIcon: IconName? = nil,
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
    self.trailing = nil
    self.content = wrapMobilePayload(content(), key: "dest:\(id)")
  }

  public init<Content: View, Trailing: View>(
    id: String,
    title: String,
    largeTitle: Bool = false,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: Tone = .neutral,
    toastIcon: IconName? = nil,
    onBack: @escaping () -> Void,
    @ViewBuilder trailing: () -> Trailing,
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
    self.trailing = wrapMobilePayload(trailing(), key: "dest:\(id):trailing")
    self.content = wrapMobilePayload(content(), key: "dest:\(id)")
  }
}

/// A single tab entry inside ``Tabs``.
public struct Tab {
  public let id: String
  public let title: String
  public let icon: IconName
  public let largeTitle: Bool
  public let toastMessage: String?
  public let toastRevision: Int
  public let toastTone: Tone
  public let toastIcon: IconName?
  public let destinations: [TabDestination]
  public let badge: TabBadge?
  let trailing: MobileViewPayload?
  let root: MobileViewPayload

  /// Top-most pushed destination, if any.
  public var destination: TabDestination? { destinations.last }

  public init<Content: View>(
    id: String,
    title: String,
    icon: IconName,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: Tone = .neutral,
    toastIcon: IconName? = nil,
    destination: TabDestination? = nil,
    badge: TabBadge? = nil,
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
    self.destinations = destination.map { [$0] } ?? []
    self.badge = badge
    self.trailing = nil
    self.root = wrapMobilePayload(content(), key: "tab:\(id)")
  }

  public init<Content: View>(
    id: String,
    title: String,
    icon: IconName,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: Tone = .neutral,
    toastIcon: IconName? = nil,
    destinations: [TabDestination],
    badge: TabBadge? = nil,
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
    self.destinations = destinations
    self.badge = badge
    self.trailing = nil
    self.root = wrapMobilePayload(content(), key: "tab:\(id)")
  }

  public init<Content: View, Trailing: View>(
    id: String,
    title: String,
    icon: IconName,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: Tone = .neutral,
    toastIcon: IconName? = nil,
    destination: TabDestination? = nil,
    badge: TabBadge? = nil,
    @ViewBuilder trailing: () -> Trailing,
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
    self.destinations = destination.map { [$0] } ?? []
    self.badge = badge
    self.trailing = wrapMobilePayload(trailing(), key: "tab:\(id):trailing")
    self.root = wrapMobilePayload(content(), key: "tab:\(id)")
  }

  public init<Content: View, Trailing: View>(
    id: String,
    title: String,
    icon: IconName,
    largeTitle: Bool = true,
    toastMessage: String? = nil,
    toastRevision: Int = 0,
    toastTone: Tone = .neutral,
    toastIcon: IconName? = nil,
    destinations: [TabDestination],
    badge: TabBadge? = nil,
    @ViewBuilder trailing: () -> Trailing,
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
    self.destinations = destinations
    self.badge = badge
    self.trailing = wrapMobilePayload(trailing(), key: "tab:\(id):trailing")
    self.root = wrapMobilePayload(content(), key: "tab:\(id)")
  }
}

/// Result builder for composing ``Tab`` entries inside ``Tabs``.
@resultBuilder
public enum TabBuilder {
  public static func buildExpression(_ expression: Tab) -> [Tab] {
    [expression]
  }

  public static func buildBlock(_ components: [Tab]...) -> [Tab] {
    components.flatMap { $0 }
  }

  public static func buildOptional(_ component: [Tab]?) -> [Tab] {
    component ?? []
  }

  public static func buildEither(first component: [Tab]) -> [Tab] {
    component
  }

  public static func buildEither(second component: [Tab]) -> [Tab] {
    component
  }

  public static func buildArray(_ components: [[Tab]]) -> [Tab] {
    components.flatMap { $0 }
  }
}

/// Cross-platform tabbed navigation container.
public struct Tabs {
  @Binding var selection: Int
  let tabs: [Tab]

  public init(
    selection: Binding<Int>,
    @TabBuilder tabs: () -> [Tab]
  ) {
    self._selection = selection
    self.tabs = tabs()
  }
}

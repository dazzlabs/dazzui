import FluentIcons
import SwiftUI

/// A panel-wide notice. A host can own dismissal with an open binding,
/// or let the banner remove itself until the next time it is mounted.
public struct Banner: View {
  public var message: String
  public var title: String?
  public var tint: Tint
  public var icon: FluentIcon?
  public var action: AnyView?
  public var dismissible: Bool
  public var dismissLabel: String
  public var open: Binding<Bool>?
  public var onDismiss: (() -> Void)?

  @Environment(\.theme) private var theme
  @State private var dismissed = false

  public init(
    _ message: String, title: String? = nil, tint: Tint = .neutral,
    icon: FluentIcon? = nil, action: (any View)? = nil,
    dismissible: Bool = false, dismissLabel: String = "Dismiss",
    open: Binding<Bool>? = nil, onDismiss: (() -> Void)? = nil
  ) {
    self.message = message
    self.title = title
    self.tint = tint
    self.icon = icon
    self.action = action.map { AnyView($0) }
    self.dismissible = dismissible
    self.dismissLabel = dismissLabel
    self.open = open
    self.onDismiss = onDismiss
  }

  public var body: some View {
    if open?.wrappedValue ?? !dismissed {
      Callout(size: .small, tint: tint, title: title) {
        if let icon { Icon(icon) }
      } description: {
        Text(message).fixedSize(horizontal: false, vertical: true)
      } trailing: {
        if action != nil || dismissible {
          HStack(spacing: theme.vars.spacing1) {
            action
            if dismissible {
              IconButton(label: dismissLabel, icon: .dismiss12Regular, size: .small, tint: tint) {
                if let open { open.wrappedValue = false } else { dismissed = true }
                onDismiss?()
              }
            }
          }
          .fixedSize()
        }
      }
      .bannerStyle()
    }
  }
}

/// Semantic button styles mapped to each platform's native button styles.
public enum ButtonStyle: String, CaseIterable, Equatable, Hashable, Sendable {
  case filled
  case tonal
  case outlined
  case plain
  case glass
  case glassProminent
}

/// Corner geometry option for mobile buttons.
public enum ButtonShape: String, CaseIterable, Equatable, Hashable, Sendable {
  case capsule
  case rounded
}

#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
public enum ButtonRole: Equatable, Hashable, Sendable {
  case destructive
  case cancel
}

public struct Button<Label: View> {
  let title: String?
  let role: ButtonRole?
  let action: () -> Void
  let label: Label

  public init(
    _ title: String,
    role: ButtonRole? = nil,
    action: @escaping () -> Void
  ) where Label == Text {
    self.title = title
    self.role = role
    self.action = action
    self.label = Text(title)
  }

  public init(
    role: ButtonRole? = nil,
    action: @escaping () -> Void,
    @ViewBuilder label: () -> Label
  ) {
    self.title = nil
    self.role = role
    self.action = action
    self.label = label()
  }
}
#else
import SwiftUI
public typealias Button<Label: SwiftUI.View> = SwiftUI.Button<Label>
public typealias ButtonRole = SwiftUI.ButtonRole
#endif

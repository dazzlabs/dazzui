import SwiftUI

private struct GroupMember: EnvironmentKey {
  static let defaultValue = false
}
extension EnvironmentValues {
  var inInputGroup: Bool {
    get { self[GroupMember.self] }
    set { self[GroupMember.self] = newValue }
  }
}

struct GroupFocus: PreferenceKey {
  static let defaultValue = false
  static func reduce(value: inout Bool, nextValue: () -> Bool) {
    let next = nextValue()
    value = value || next
  }
}

/// Lay out same-size text fields, selectors and actions within one focus ring.
public struct InputGroup<Content: View>: View {
  @Environment(\.theme) private var theme
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @State private var focused = false
  @State private var pressed = false
  private let content: () -> Content
  public init(@ViewBuilder content: @escaping () -> Content) { self.content = content }
  public var body: some View {
    let v = theme.vars
    HStack(spacing: 0, content: content)
      .environment(\.inInputGroup, true)
      .onPreferenceChange(GroupFocus.self) { focused = $0 }
      .fieldChrome(
        FieldStyle(vars: v, tint: .primary, invalid: false, enabled: true, focused: focused),
        cornerRadius: v.controlFieldRadius, vars: v, glass: allowsGlass)
      .onPreferenceChange(GlassMemberPressed.self) { pressed = $0 }
      .glassPress(allowsGlass && pressed)
  }
}

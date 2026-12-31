import SwiftUI

/// Editable text reserves the same line box while editing and displaying.
public struct EditableText: View {
  @Binding private var value: String
  public let doubleClick: Bool
  public let commitOnBlur: Bool
  public let enabled: Bool
  public let showEditIcon: Bool
  @Environment(\.theme) private var theme
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @State private var draft = ""
  @State private var editing = false
  @FocusState private var focused: Bool

  public init(
    value: Binding<String>, doubleClick: Bool = false, commitOnBlur: Bool = true,
    enabled: Bool = true, showEditIcon: Bool = false
  ) {
    _value = value
    self.doubleClick = doubleClick
    self.commitOnBlur = commitOnBlur
    self.enabled = enabled
    self.showEditIcon = showEditIcon
  }

  public var body: some View {
    let v = theme.vars
    let metrics = v.metrics(.medium)
    Group {
      if editing && enabled {
        SwiftUI.TextField("", text: $draft)
          .textFieldStyle(.plain)
          .accessibilityLabel("Rename")
          .focused($focused)
          .onAppear { focused = true }
          .onSubmit { finish(true) }
          .onExitCommand { finish(false) }
          .onChange(of: focused) { if !$0 && editing { finish(commitOnBlur) } }
      } else {
        HStack(spacing: metrics.gap) {
          Text(value)
            .lineLimit(1)
            .truncationMode(.tail)
          if showEditIcon {
            Icon(.edit, size: v.iconSmall)
              .foregroundStyle(enabled ? v.colorContentMuted : v.colorContentFaint)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture(count: doubleClick ? 2 : 1) { begin() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { begin() }
        .focusable(enabled)
        .onSubmit { begin() }
      }
    }
    .disabled(!enabled)
    .font(FieldStyle.font(size: metrics.content.size, mono: false, vars: v))
    .padding(.horizontal, metrics.paddingInline)
    .frame(height: metrics.size)
    .background {
      if editing {
        Color.clear.fieldChrome(
          FieldStyle(vars: v, tint: .primary, invalid: false, enabled: enabled, focused: focused),
          cornerRadius: v.radiusMedium, vars: v, glass: allowsGlass && enabled)
      }
    }
    .foregroundStyle(enabled ? v.colorContent : v.colorContentFaint)
    .onChange(of: enabled) { if !$0 { finish(false) } }
  }

  private func begin() {
    guard enabled else { return }
    draft = value
    editing = true
  }
  private func finish(_ commit: Bool) {
    guard editing else { return }
    editing = false
    if commit && enabled { value = draft }
  }
}

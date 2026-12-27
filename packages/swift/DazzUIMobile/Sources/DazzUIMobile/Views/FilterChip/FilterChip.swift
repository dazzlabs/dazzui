/// Cross-platform toggleable filter chip control.
public struct FilterChip {
  let label: String
  let isSelected: Bool
  let icon: MobileIconName?
  let action: () -> Void

  public init(
    _ label: String,
    isSelected: Bool,
    icon: MobileIconName? = nil,
    action: @escaping () -> Void
  ) {
    self.label = label
    self.isSelected = isSelected
    self.icon = icon
    self.action = action
  }

  public init(
    _ label: String,
    isSelected: Binding<Bool>,
    icon: MobileIconName? = nil
  ) {
    self.label = label
    self.isSelected = isSelected.wrappedValue
    self.icon = icon
    self.action = { isSelected.wrappedValue.toggle() }
  }
}

/// Cross-platform boolean checkbox control.
public struct Checkbox {
  let title: String
  @Binding var isChecked: Bool

  public init(_ title: String, isChecked: Binding<Bool>) {
    self.title = title
    self._isChecked = isChecked
  }
}

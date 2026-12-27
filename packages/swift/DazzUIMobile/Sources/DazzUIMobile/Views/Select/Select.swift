/// Cross-platform native dropdown / menu select control.
/// Platform-transient popup state is owned internally by each platform control.
public struct Select {
  let label: String
  let options: [String]
  @Binding var selection: Int

  public init(_ label: String, options: [String], selection: Binding<Int>) {
    self.label = label
    self.options = options
    self._selection = selection
  }
}

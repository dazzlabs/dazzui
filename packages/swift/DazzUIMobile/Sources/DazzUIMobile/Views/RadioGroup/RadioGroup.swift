/// Cross-platform single-choice radio group.
public struct RadioGroup {
  let label: String?
  let options: [String]
  @Binding var selection: Int

  public init(_ label: String? = nil, options: [String], selection: Binding<Int>) {
    self.label = label
    self.options = options
    self._selection = selection
  }
}

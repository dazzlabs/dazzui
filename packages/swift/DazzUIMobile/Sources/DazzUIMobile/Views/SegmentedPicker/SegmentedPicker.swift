/// Cross-platform segmented single-choice control.
public struct SegmentedPicker {
  let options: [String]
  @Binding var selection: Int

  public init(options: [String], selection: Binding<Int>) {
    self.options = options
    self._selection = selection
  }
}

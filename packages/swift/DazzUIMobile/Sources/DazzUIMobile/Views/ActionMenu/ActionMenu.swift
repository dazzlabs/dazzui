/// Cross-platform pull-down menu or long-press context menu.
public struct ActionMenu {
  let label: String
  let items: [String]
  let contextual: Bool
  let onSelect: (Int) -> Void

  public init(
    _ label: String,
    items: [String],
    contextual: Bool = false,
    onSelect: @escaping (Int) -> Void
  ) {
    self.label = label
    self.items = items
    self.contextual = contextual
    self.onSelect = onSelect
  }
}

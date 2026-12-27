/// Cross-platform anchored informational popover.
/// Popover visibility is transient UI state owned internally by the platform control.
public struct InfoPopover {
  let label: String
  let message: String

  public init(_ label: String, message: String) {
    self.label = label
    self.message = message
  }
}

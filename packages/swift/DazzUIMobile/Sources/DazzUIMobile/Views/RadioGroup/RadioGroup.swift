/// Single option item inside ``RadioGroup`` with optional subtitle and disabled state.
public struct RadioOption: Equatable, Hashable, Sendable {
  public let title: String
  public let subtitle: String?
  public let isDisabled: Bool

  public init(
    _ title: String,
    subtitle: String? = nil,
    isDisabled: Bool = false
  ) {
    self.title = title
    self.subtitle = subtitle
    self.isDisabled = isDisabled
  }
}

/// Cross-platform single-choice radio group.
public struct RadioGroup {
  let label: String?
  let items: [RadioOption]
  @Binding var selection: Int

  var options: [String] { items.map(\.title) }

  var disabledIndices: Set<Int> {
    Set(items.enumerated().compactMap { $1.isDisabled ? $0 : nil })
  }

  public init(_ label: String? = nil, options: [String], selection: Binding<Int>) {
    self.label = label
    self.items = options.map { RadioOption($0) }
    self._selection = selection
  }

  public init(_ label: String? = nil, items: [RadioOption], selection: Binding<Int>) {
    self.label = label
    self.items = items
    self._selection = selection
  }
}

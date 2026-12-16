#if os(macOS)
  import SwiftUI
  import FluentIcons

  /// Page numbers start at one. The parent updates the total after a query.
  public struct Pagination: View {
    private var selection: Binding<Int>?
    @State private var local: Int
    @Environment(\.theme) private var theme
    public var pageCount: Int
    public var total: Int?
    public var compact: Bool
    public var onPageChange: ((Int) -> Void)?

    public init(
      pageCount: Int, page: Binding<Int>? = nil, defaultPage: Int = 1, total: Int? = nil,
      compact: Bool = false, onPageChange: ((Int) -> Void)? = nil
    ) {
      self.pageCount = pageCount
      selection = page
      _local = State(initialValue: defaultPage)
      self.total = total
      self.compact = compact
      self.onPageChange = onPageChange
    }
    private var last: Int { max(1, pageCount) }
    private var current: Int { min(last, max(1, selection?.wrappedValue ?? local)) }
    private var pages: [Int] {
      if last <= 7 { return Array(1...last) }
      let start = min(last - 3, max(2, current - 1))
      return [1, start, start + 1, start + 2, last]
    }

    private func choose(_ page: Int) {
      guard page != current else { return }
      if let selection { selection.wrappedValue = page } else { local = page }
      onPageChange?(page)
    }

    public var body: some View {
      let v = theme.vars
      HStack(spacing: v.spacing1) {
        if let total { Text("\(total) results").padding(.trailing, v.spacing1) }
        IconButton(
          label: "Previous page", icon: .chevronLeft16Regular, size: .small, enabled: current > 1
        ) { choose(current - 1) }
        if compact {
          Text("\(current) / \(last)").monospacedDigit()
        } else {
          let visible = pages
          ForEach(visible, id: \.self) { number in
            if number > 1 && !visible.contains(number - 1) { Text("…").accessibilityHidden(true) }
            Button(
              size: .small, variant: current == number ? .tinted : .plain,
              tint: current == number ? .primary : .neutral, action: { choose(number) }
            ) { Text(String(number)) }
            .accessibilityLabel("Page \(number)")
            .accessibilityAddTraits(current == number ? .isSelected : [])
          }
        }
        IconButton(
          label: "Next page", icon: .chevronRight12Regular, size: .small, enabled: current < last
        ) { choose(current + 1) }
      }.font(.system(size: v.bodySmall.size)).foregroundStyle(v.colorContentSecondary)
        .accessibilityElement(children: .contain).accessibilityLabel("Pagination")
    }
  }
#endif

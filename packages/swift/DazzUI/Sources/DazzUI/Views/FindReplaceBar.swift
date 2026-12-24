#if os(macOS)
  import SwiftUI
  import FluentIcons

  public struct FindReplaceState: Equatable {
    public var query: String
    public var replacement: String
    public var expanded: Bool
    public var matchCase: Bool
    public var wholeWord: Bool
    public var regex: Bool
    public init(
      query: String = "", replacement: String = "", expanded: Bool = false, matchCase: Bool = false,
      wholeWord: Bool = false, regex: Bool = false
    ) {
      self.query = query
      self.replacement = replacement
      self.expanded = expanded
      self.matchCase = matchCase
      self.wholeWord = wholeWord
      self.regex = regex
    }
  }

  /// Mount in an overlay aligned to the top trailing edge of the document.
  /// The host performs all matching and passes a one-based current match.
  public struct FindReplaceBar: View {
    private var input = WindowInput()
    public enum Action { case previous, next, replace, replaceAll, close }
    @Binding private var state: FindReplaceState
    private let current: Int
    private let total: Int
    private let action: (Action) -> Void
    @Environment(\.theme) private var theme

    public init(
      state: Binding<FindReplaceState>, current: Int = 1, total: Int = 0,
      action: @escaping (Action) -> Void
    ) {
      _state = state
      self.current = current
      self.total = total
      self.action = action
    }

    private var hasMatch: Bool { !state.query.isEmpty && total > 0 }

    public var body: some View {
      let v = theme.vars
      VStack(spacing: v.spacing1) {
        HStack(spacing: v.spacing1) {
          IconButton(
            label: "Toggle replace",
            icon: state.expanded ? .chevronDown12Regular : .chevronRight12Regular, size: .small
          ) { state.expanded.toggle() }
          TextField(
            text: $state.query, placeholder: "Find", size: .small,
            onSubmit: {
              if hasMatch { action(input.modifiers.contains(.shift) ? .previous : .next) }
            }
          )
          .accessibilityLabel("Find")
          if !state.query.isEmpty {
            Text(hasMatch ? "\(current) / \(total)" : "No results")
              .font(v.bodySmall.font).foregroundStyle(v.colorContentMuted).fixedSize()
          }
          option("Aa", "Match case", $state.matchCase)
          option("ab", "Whole word", $state.wholeWord)
          option(".*", "Regular expression", $state.regex)
          IconButton(
            label: "Previous match", icon: .chevronUp12Regular, size: .small, enabled: hasMatch
          ) { action(.previous) }
          IconButton(
            label: "Next match", icon: .chevronDown12Regular, size: .small, enabled: hasMatch
          ) { action(.next) }
          IconButton(label: "Close", icon: .dismiss12Regular, size: .small) { action(.close) }
        }
        if state.expanded {
          HStack(spacing: v.spacing1) {
            TextField(
              text: $state.replacement, placeholder: "Replace", size: .small,
              onSubmit: { if hasMatch { action(.replace) } }
            )
            .accessibilityLabel("Replace")
            Button(size: .small, enabled: hasMatch, action: { action(.replace) }) {
              Text("Replace")
            }
            Button(size: .small, enabled: hasMatch, action: { action(.replaceAll) }) {
              Text("Replace all")
            }
          }
          .padding(.leading, v.metrics(.small).size + v.spacing1)
        }
      }
      .padding(v.spacing2)
      .background(v.colorSurfaceOverlay)
      .clipShape(RoundedRectangle(cornerRadius: v.radiusLarge, style: .circular))
      .border(v.colorBorderStrong, width: v.strokeHairline, cornerRadius: v.radiusLarge)
      .tokenShadow(v.shadowMd)
      .onExitCommand { action(.close) }
    }
    private func option(_ title: String, _ name: String, _ flag: Binding<Bool>) -> some View {
      Toggle(
        pressed: flag.wrappedValue, size: .small, tint: .primary, accessibilityName: name,
        tooltip: name, action: { flag.wrappedValue.toggle() }
      ) { Text(title) }
    }
  }
#endif

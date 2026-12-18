import SwiftUI

/// Ordered, unique string values. Selection stays in the binding while
/// unfinished input belongs to the editor.
public struct TokenField: View {
  @Binding public var value: [String]
  public var options: [String]
  public var creatable: Bool
  public var maxVisible: Int?
  public var placeholder: String
  public var size: TextFieldSize
  public var state: TextFieldState
  public var tint: Tint
  public var enabled: Bool

  @Environment(\.theme) private var theme
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @State private var query = ""
  @State private var selectedChip: String?
  @State private var highlighted: String?
  @State private var open = false
  @FocusState private var focused: Bool

  public init(
    value: Binding<[String]>, options: [String] = [], creatable: Bool = false,
    maxVisible: Int? = nil, placeholder: String = "", size: TextFieldSize = .medium,
    state: TextFieldState = .default, tint: Tint = .primary, enabled: Bool = true
  ) {
    _value = value
    self.options = options
    self.creatable = creatable
    self.maxVisible = maxVisible
    self.placeholder = placeholder
    self.size = size
    self.state = state
    self.tint = tint
    self.enabled = enabled
  }

  private var tokens: [String] { Self.unique(value) }

  private var matches: [String] {
    let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
    var rows = Self.unique(options).filter { text.isEmpty || $0.localizedCaseInsensitiveContains(text) }
    if creatable, !text.isEmpty, !rows.contains(text), !tokens.contains(text) {
      rows.insert(text, at: 0)
    }
    return rows
  }

  private static func unique(_ items: [String]) -> [String] {
    var seen = Set<String>()
    return items.filter { seen.insert($0).inserted }
  }

  static let separators = CharacterSet(charactersIn: ",;，；\t\r\n")

  static func appending(_ text: String, to values: [String], options: [String], creatable: Bool) -> [String] {
    let additions = text.components(separatedBy: separators)
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
      .filter { !$0.isEmpty && (creatable || options.contains($0)) }
    return unique(values + additions)
  }

  public var body: some View {
    let vars = theme.vars
    let metrics = vars.metrics(size.controlSize)
    let glass = allowsGlass && enabled && state != .error
    let visible = focused ? tokens.count : max(0, maxVisible ?? tokens.count)
    let style = FieldStyle(vars: vars, tint: tintFor(state, tint), invalid: state == .error,
                           enabled: enabled, focused: focused || open)
    TokenLines(gap: vars.spacing1, minimum: vars.spacing10) {
      ForEach(tokens.prefix(visible), id: \.self) { token in
        Tag(token, size: .small, tint: tint, enabled: enabled, removeLabel: "Remove \(token)", onRemove: {
          remove(token)
        })
        .environment(\.sharedControlGlass, glass)
        .focusRing(visible: selectedChip == token, color: vars.focusRing,
                   cornerRadius: vars.radiusTiny, width: vars.focusWidth)
      }
      if visible < tokens.count {
        Text("+\(tokens.count - visible)")
          .font(vars.labelSmall.resolvedFont())
          .foregroundStyle(vars.colorContentMuted)
      }
      editor
        .overlay(alignment: .leading) {
          if tokens.isEmpty && query.isEmpty {
            Text(placeholder)
              .foregroundStyle(glass ? vars.colorContentMuted : vars.colorContentFaint)
              .lineLimit(1)
              .allowsHitTesting(false)
              .accessibilityHidden(true)
          }
        }
        .padding(.leading, tokens.isEmpty ? max(0, metrics.paddingInline - vars.spacing1) : 0)
        .font(FieldStyle.font(size: metrics.content.size, mono: false, vars: vars))
        .focused($focused)
        .onSubmit { commit() }
        .onChange(of: query) { next in
          selectedChip = nil
          highlighted = nil
          if next.rangeOfCharacter(from: Self.separators) != nil {
            value = Self.appending(next, to: tokens, options: options, creatable: creatable)
            query = ""
          }
          open = focused && !query.isEmpty
        }
        .onChange(of: focused) { editing in
          selectedChip = nil
          highlighted = nil
          open = editing
        }
    }
    .padding(.horizontal, vars.spacing1 + vars.strokeHairline)
    .padding(.vertical, vars.spacing05 + vars.strokeHairline)
    .frame(minHeight: metrics.size)
    .contentShape(Rectangle())
    .onTapGesture { focused = true; open = true }
    .fieldChrome(style, cornerRadius: vars.controlFieldRadius, vars: vars, glass: glass)
    .disabled(!enabled)
    .floatingPanel(isPresented: Binding(get: { enabled && open && !matches.isEmpty }, set: { open = $0 }),
                   gap: vars.spacing1, modal: false) { anchor in
      AnchoredMenuSheet(width: anchor.width) {
        ForEach(matches, id: \.self) { row in
          MenuRow(item: MenuItem(row, checked: tokens.contains(row)), tint: .neutral) {
            choose(row)
          }
          .background(highlighted == row ? vars.colorSurfaceMuted : .clear)
        }
      }
    }
  }

  @ViewBuilder private var editor: some View {
    let input = SwiftUI.TextField("", text: $query)
      .accessibilityLabel(placeholder)
      .textFieldStyle(.plain)
      .lineLimit(1)
    #if os(macOS)
    if #available(macOS 14, *) {
      input.onKeyPress(phases: [.down, .repeat]) { event in
        guard enabled, event.modifiers.intersection([.command, .option, .control, .shift]).isEmpty
        else { return .ignored }
        switch event.key {
        case .escape:
          guard open || selectedChip != nil else { return .ignored }
          open = false
          selectedChip = nil
        case .upArrow, .downArrow:
          guard !matches.isEmpty else { return .ignored }
          let forward = event.key == .downArrow
          let current = highlighted.flatMap { matches.firstIndex(of: $0) } ?? (forward ? -1 : 0)
          highlighted = matches[(current + (forward ? 1 : -1) + matches.count) % matches.count]
          open = true
        case .leftArrow, .rightArrow:
          guard query.isEmpty, !tokens.isEmpty else { return .ignored }
          let index = selectedChip.flatMap { tokens.firstIndex(of: $0) } ?? tokens.count
          let next = index + (event.key == .leftArrow ? -1 : 1)
          selectedChip = tokens.indices.contains(next) ? tokens[next] : nil
          open = false
        case .delete, .deleteForward:
          guard query.isEmpty, let chip = selectedChip ?? tokens.last else { return .ignored }
          remove(chip)
        default: return .ignored
        }
        return .handled
      }
    } else {
      input.onDeleteCommand {
        if query.isEmpty, let chip = tokens.last { remove(chip) }
      }
    }
    #else
    input
    #endif
  }

  private func commit() {
    if let item = highlighted ?? matches.first, !query.isEmpty || highlighted != nil {
      choose(item)
    }
  }

  private func choose(_ token: String) {
    guard enabled else { return }
    value = tokens.contains(token) ? tokens.filter { $0 != token } : tokens + [token]
    query = ""
    highlighted = nil
    selectedChip = nil
    open = false
  }

  private func remove(_ token: String) {
    guard enabled else { return }
    value = tokens.filter { $0 != token }
    selectedChip = nil
  }
}

/// The final child is the editor. It takes the remainder of its line,
/// wrapping to the next one when the caret would have too little space.
private struct TokenLines: Layout {
  let gap: CGFloat
  let minimum: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let width = proposal.width.flatMap { $0.isFinite ? $0 : nil }
      ?? subviews.reduce(minimum) { $0 + $1.sizeThatFits(.unspecified).width + gap }
    let frames = arrange(width, subviews)
    return CGSize(width: width, height: frames.map(\.maxY).max() ?? 0)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    for (view, rect) in zip(subviews, arrange(bounds.width, subviews)) {
      view.place(at: CGPoint(x: bounds.minX + rect.minX, y: bounds.minY + rect.minY),
                 proposal: ProposedViewSize(rect.size))
    }
  }

  private func arrange(_ width: CGFloat, _ views: Subviews) -> [CGRect] {
    var x: CGFloat = 0, y: CGFloat = 0
    var frames: [CGRect] = []
    let sizes = views.map { $0.sizeThatFits(.unspecified) }
    let height = sizes.map(\.height).max() ?? 0
    for (index, size) in sizes.enumerated() {
      let input = index == sizes.count - 1
      let needed = min(width, input ? minimum : size.width)
      if x > 0, x + needed > width { x = 0; y += height + gap }
      let length = input ? width - x : needed
      frames.append(CGRect(x: x, y: y + (height - size.height) / 2, width: length, height: size.height))
      x += length + gap
    }
    return frames
  }
}

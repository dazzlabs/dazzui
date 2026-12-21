import SwiftUI

/// Which ramp a selected row is picked out with.
///
/// In the React package the tint rides on the table's `data-tint` and reaches
/// the rows through the cascade. There is no cascade here, so it travels the
/// one way a subtree value travels in SwiftUI.
private struct TableTintKey: EnvironmentKey {
  static let defaultValue = Tint.primary
}

private extension EnvironmentValues {
  var tableTint: Tint {
    get { self[TableTintKey.self] }
    set { self[TableTintKey.self] = newValue }
  }
}

/// A stack of rows rather than a `SwiftUI.Table`: rows here are often
/// clickable and column widths are set by the design, both of which a real
/// table view fights. Named `Table`, and reached as `DazzUI.Table` where
/// `SwiftUI.Table` is also in scope.
public struct Table<Content: View>: View {
  /// Which ramp a selected row is picked out with.
  public var tint: Tint
  @ViewBuilder public var content: () -> Content

  public init(tint: Tint = .primary, @ViewBuilder content: @escaping () -> Content) {
    self.tint = tint
    self.content = content
  }

  public var body: some View {
    VStack(spacing: 0) {
      content()
    }
    .environment(\.tableTint, tint)
    .accessibilityElement(children: .contain)
  }
}

/// The column-heading row: the muted band over the body, ruled off from it.
public struct TableHead<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    let hairline = vars.strokeHairline

    HStack(spacing: 0) {
      content()
    }
    .padding(.horizontal, vars.spacing5)
    // The rule is the band's border, so it takes its own room below.
    .padding(.bottom, hairline)
    .background(vars.colorSurfaceChrome)
    .rule(vars.colorBorder, edge: .bottom, width: hairline)
  }
}

/// One row of the body.
public struct TableRow<Content: View>: View {
  public var active: Bool
  /// Makes the row selectable, and reachable from the keyboard.
  public var interactive: Bool
  public var action: (() -> Void)?
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.tableTint) private var tint
  @FocusState private var focused: Bool

  public init(
    active: Bool = false,
    interactive: Bool = false,
    action: (() -> Void)? = nil,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.active = active
    self.interactive = interactive
    self.action = action
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars

    if interactive {
      Pressable(action: action, cornerRadius: vars.radiusNone) { state in
        row(hovered: state.hovered)
      }
      .accessibilityAddTraits(active ? [.isSelected] : [])
      .focused($focused)
      .focusRing(
        visible: focused,
        color: vars.focusRing,
        cornerRadius: vars.radiusNone,
        width: vars.focusWidth
      )
    } else {
      row(hovered: false)
    }
  }

  private func row(hovered: Bool) -> some View {
    let vars = theme.vars
    let hairline = vars.strokeHairline

    return HStack(spacing: 0) {
      content()
    }
    .font(vars.bodyMedium.font)
    .lineSpacing(vars.bodyMedium.lineSpacing)
    .foregroundStyle(vars.colorContent)
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.vertical, vars.spacing3)
    .padding(.horizontal, vars.spacing5)
    // The rule is the row's border, so it takes its own room below.
    .padding(.bottom, hairline)
    .background(background(hovered: hovered))
    .rule(vars.colorBorder, edge: .bottom, width: hairline)
    .animation(vars.motion, value: hovered)
  }

  /// Hover outranks selection, the way the two rules land in the stylesheet:
  /// the pointer answers first, and the band comes back when it leaves.
  private func background(hovered: Bool) -> Color {
    let vars = theme.vars
    if hovered {
      // Neutral, because the tinted selection sits one step lower on the ramp
      // and a tinted hover would read as the heavier of the two.
      return vars.controlColor(.normal, .surface, tint: tint, state: .hovered)
    }
    guard active else { return .clear }
    // The surface wash, not the `tinted` recipe's chip fill: a selected row is
    // a band the width of the table, and the chip's 12% reads as a block on it.
    return vars.ramp(tint)[600].opacity(vars.washSurface)
  }
}

/// Where a cell's content sits in its column.
public enum TableCellAlignment: String, CaseIterable, Sendable {
  case start
  case end
}

/// One cell, in a body row or — with `head` — in the heading band.
public struct TableCell<Content: View>: View {
  /// Renders as a column heading.
  public var head: Bool
  public var align: TableCellAlignment
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(
    head: Bool = false,
    align: TableCellAlignment = .start,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.head = head
    self.align = align
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars

    Group {
      if head {
        content()
      } else {
        // The cell's inline content sits on a line in the row's line box,
        // as CSS's strut puts it: a line of text is the line height tall,
        // and a badge on the line's baseline stands as far above and below
        // it as it reaches.
        HStack(alignment: .firstTextBaseline, spacing: 0) {
          LineStrut(style: vars.bodyMedium)
          content()
            .alignmentGuide(.firstTextBaseline) { $0[.firstTextBaseline].rounded() }
        }
      }
    }
      .modifier(
        HeadFace(head: head, style: vars.labelTiny, color: vars.colorContentSubtle)
      )
      .frame(maxWidth: .infinity, alignment: align == .end ? .trailing : .leading)
      .multilineTextAlignment(align == .end ? .trailing : .leading)
      .padding(.vertical, head ? vars.spacing2 : 0)
  }
}

/// A heading cell steps down to the labelling face and ink; a body cell keeps
/// whatever the row set.
private struct HeadFace: ViewModifier {
  let head: Bool
  let style: TypeStyle
  let color: Color

  func body(content: Content) -> some View {
    if head {
      content
        .font(style.font)
        .lineSpacing(style.lineSpacing)
        // The heading's line box is shorter than the face's own line, and
        // CSS lets the face overhang it evenly above and below.
        .padding(.vertical, min(0, style.halfLeadingOverhang))
        .foregroundStyle(color)
    } else {
      content
    }
  }
}

/// An empty line in `style`'s line box: what CSS's strut is, the line every
/// line of inline content is at least as tall as. Zero wide and unseen, with
/// the baseline snapped to the same grid as the inline content. Otherwise
/// fractional differences add extra descent to every row with a badge.
private struct LineStrut: View {
  let style: TypeStyle

  var body: some View {
    let baseline = style.cssBaseline.rounded()
    Color.clear
      .frame(width: 0, height: style.lineHeight)
      .alignmentGuide(.firstTextBaseline) { _ in baseline }
      .alignmentGuide(.lastTextBaseline) { _ in baseline }
      .accessibilityHidden(true)
  }
}

private extension TypeStyle {
  /// Half of what the line box has over the face's own line — negative where
  /// the box is the shorter, as a label's `line-height: 1` is.
  var halfLeadingOverhang: CGFloat {
    (lineHeight - naturalLineHeight) / 2
  }
}

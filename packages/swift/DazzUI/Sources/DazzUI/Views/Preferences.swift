import FluentIcons
import SwiftUI

// The settings column.
//
// The spacing is the whole design here. Rows sit close together, a heading
// sits further from the section above it than from its own rows, a group
// title stands further still, and one group stands furthest from the next —
// so a heading always reads as belonging to what follows it rather than
// floating between two blocks. The ladder is decided in ds — one
// `preferences*Gap` per level, and the pad a row's text wears — and nothing
// here restates a step. Like the React stylesheet and the Dart run helper,
// `PreferencesColumnLayout` halves the step on either side of a horizontal
// rule so a divider sits in the middle of the existing gap instead of
// doubling it.

/// The settings column, and the root the rest of this file sits in.
///
/// It owns the two things no group or section can: the run between groups,
/// which is the widest step of the spacing ladder this column climbs, and the
/// width. The column is capped rather than filling its pane — a row puts its
/// label on one edge and its control on the other, and past
/// `preferencesWidth` the two stop reading as one line.
public struct Preferences<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars

    PreferencesColumnLayout(spacing: vars.preferencesGroupGap) {
      content()
    }
    // Full width up to the cap, so it fills a narrow pane and stops in a wide
    // one: `width: 100%; max-width` in the stylesheet.
    .frame(maxWidth: vars.preferencesWidth, alignment: .leading)
    .environment(\.preferenceColumnInset,
      vars.preferencesGroupedInset + vars.preferencesGroupedEdgeWidth)
  }
}

/// A scrolling settings page container wrapping ``Preferences`` with standard
/// page padding and width constraints.
public struct SettingsPage<Content: View>: View {
  public var maxWidth: CGFloat?
  public var alignment: Alignment
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(
    maxWidth: CGFloat? = nil,
    alignment: Alignment = .topLeading,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.maxWidth = maxWidth
    self.alignment = alignment
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    ScrollView(.vertical) {
      Preferences {
        content()
      }
      .frame(maxWidth: maxWidth ?? vars.preferencesWidth, alignment: .leading)
      .padding(.vertical, vars.spacing6)
      .padding(.horizontal, vars.spacing7)
      .frame(maxWidth: .infinity, alignment: alignment)
    }
  }
}

/// Hairline separator between preference rows or blocks.
/// In a grouped section this replaces the automatic inset separator.
public struct PreferenceDivider: View {
  public var tone: DividerTone

  public init(tone: DividerTone = .default) {
    self.tone = tone
  }

  public var body: some View {
    DazzUI.Divider(tone: tone)
  }
}

/// Compact back-navigation button for nested preference sub-pages.
public struct PreferenceBackButton: View {
  public var title: String
  public var action: () -> Void

  @Environment(\.theme) private var theme
  @FocusState private var focused: Bool

  public init(_ title: String, action: @escaping () -> Void) {
    self.title = title
    self.action = action
  }

  public var body: some View {
    let vars = theme.vars
    Pressable(action: action, cornerRadius: vars.radiusSmall) { state in
      let lit = state.hovered || state.pressed
      HStack(spacing: vars.spacing1) {
        Icon(.chevronLeft16Regular, size: vars.iconSmall)
        Text(title)
          .font(vars.labelMedium.font.weight(.medium))
          .lineLimit(1)
      }
      .foregroundStyle(lit ? vars.colorContent : vars.colorContentSubtle)
      .padding(.vertical, vars.spacing1)
      .padding(.horizontal, vars.spacing15)
      .background(lit ? vars.colorSurfaceSubtle : .clear)
      .clipShape(RoundedRectangle(cornerRadius: vars.radiusSmall, style: .circular))
      .animation(vars.motion, value: lit)
    }
    .padding(.leading, -vars.spacing15)
    .focused($focused)
    .focusRing(
      visible: focused,
      color: vars.focusRing,
      cornerRadius: vars.radiusSmall,
      width: vars.focusWidth
    )
  }
}

private struct PreferenceColumnInsetKey: EnvironmentKey {
  static let defaultValue: CGFloat? = nil
}

private struct PreferenceAccessoryKey: EnvironmentKey {
  static let defaultValue = false
}

private enum PreferenceRowStyle: Sendable {
  case plain, grouped, separate

  var usesGroupedMetrics: Bool { self != .plain }
}

private struct PreferenceRowStyleKey: EnvironmentKey {
  static let defaultValue = PreferenceRowStyle.plain
}

extension EnvironmentValues {
  fileprivate var preferenceColumnInset: CGFloat? {
    get { self[PreferenceColumnInsetKey.self] }
    set { self[PreferenceColumnInsetKey.self] = newValue }
  }

  var isPreferenceAccessory: Bool {
    get { self[PreferenceAccessoryKey.self] }
    set { self[PreferenceAccessoryKey.self] = newValue }
  }

  fileprivate var preferenceRowStyle: PreferenceRowStyle {
    get { self[PreferenceRowStyleKey.self] }
    set { self[PreferenceRowStyleKey.self] = newValue }
  }
}

private extension View {
  // Fractional desktop font sizes can round down in SwiftUI. Keep at
  // least one full line box, allowing descriptions to wrap beyond it.
  func preferenceLine(_ style: TypeStyle) -> some View {
    font(style.font).lineBox(style).frame(minHeight: style.lineHeight)
  }

  // Reserve the border inside the frame. Keeping the content in place
  // preserves field focus when a theme moves the frame onto each row.
  func preferenceFrame(_ vars: ThemeVariables, visible: Bool, hovered: Bool = false) -> some View {
    let edge = vars.preferencesGroupedEdgeWidth
    return padding(.horizontal, visible ? vars.preferencesGroupedInset : 0)
      .padding(visible ? edge : 0)
      .background {
        if visible {
          RoundedRectangle(cornerRadius: vars.radiusLarge, style: .circular)
            .fill(hovered ? vars.colorSurfaceSubtle : vars.colorSurfaceGrouped)
            .border(vars.colorBorder, width: edge, cornerRadius: vars.radiusLarge)
        }
      }
  }
}

/// Visual framing for a ``PreferenceSection``.
public enum PreferenceSectionVariant: String, CaseIterable, Sendable {
  /// Follow the theme, including separate row cards on Windows 11.
  case automatic
  /// Always join the rows in a single surface with inset separators.
  case grouped
  /// Unboxed rows resting directly on the page surface.
  case plain
}

/// A labelled run of preference rows.
public struct PreferenceSection<Content: View, Action: View>: View {
  /// The heading over the rows. Omit for an unlabelled run.
  public var label: String?
  /// A muted note under the rows, for what the section cannot fit.
  public var footer: String?
  /// Override the theme’s default grouping for this section.
  public var variant: PreferenceSectionVariant
  /// A control on the heading line, pushed to the trailing edge.
  @ViewBuilder public var action: () -> Action
  @ViewBuilder public var content: () -> Content

  @Environment(\.preferenceColumnInset) private var columnInset
  @Environment(\.theme) private var theme

  public init(
    label: String? = nil,
    footer: String? = nil,
    variant: PreferenceSectionVariant = .automatic,
    @ViewBuilder action: @escaping () -> Action,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.label = label
    self.footer = footer
    self.variant = variant
    self.action = action
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars

    let style: PreferenceRowStyle = switch variant {
    case .automatic: vars.preferencesGroupedCardGap > 0 ? .separate : .grouped
    case .grouped: .grouped
    case .plain: .plain
    }
    let usesGroupedMetrics = style.usesGroupedMetrics
    let inset = columnInset ?? (usesGroupedMetrics ? vars.preferencesGroupedInset + vars.preferencesGroupedEdgeWidth : 0)
    let note = usesGroupedMetrics ? vars.bodySmall : vars.captionSmall

    VStack(alignment: .leading, spacing: 0) {
      if label != nil || Action.self != EmptyView.self {
        HStack(spacing: vars.spacing4) {
          if let label {
            if usesGroupedMetrics {
              Text(label)
                .preferenceLine(vars.titleSmall)
                .foregroundStyle(vars.colorContent)
            } else {
              SectionLabel(label)
            }
          }
          Spacer(minLength: 0)
          HeadingAction { action() }
        }
        .padding(.horizontal, inset)
        .padding(.bottom, vars.preferencesHeadingGap)
      }

      if style == .grouped {
        let edge = vars.preferencesGroupedEdgeWidth
        PreferencesColumnLayout(
          spacing: vars.strokeHairline, groupedInset: vars.preferencesGroupedInset
        ) {
          content()
            .anchorPreference(key: PreferenceRowBounds.self, value: .bounds) { [$0] }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .backgroundPreferenceValue(PreferenceRowBounds.self) { anchors in
          GeometryReader { proxy in
            // Only automatic separators have a gap. An explicit divider
            // occupies its own space and keeps its tone.
            let frames = anchors.map { proxy[$0] }
            Path { path in
              for (above, below) in zip(frames, frames.dropFirst()) {
                let gap = below.minY - above.maxY
                guard gap > 0 else { continue }
                path.addRect(CGRect(x: 0, y: above.maxY, width: proxy.size.width,
                  height: min(gap, vars.strokeHairline)))
              }
            }
            .fill(vars.colorBorder)
          }
          .padding(.horizontal, vars.preferencesGroupedInset)
          .allowsHitTesting(false)
        }
        // A nested section contributes just its own frame to its parent.
        .transformPreference(PreferenceRowBounds.self) { $0.removeAll() }
        .padding(edge)
        .background(vars.colorSurfaceGrouped)
        .clipShape(RoundedRectangle(cornerRadius: vars.radiusLarge, style: .circular))
        .border(vars.colorBorder, width: edge, cornerRadius: vars.radiusLarge)
      } else {
        VStack(alignment: .leading, spacing: usesGroupedMetrics ? vars.preferencesGroupedCardGap : vars.preferencesRowGap) {
          content()
        }
        .padding(.horizontal, style == .plain ? inset : 0)
      }

      if let footer {
        Group {
          if usesGroupedMetrics {
            Text(footer).preferenceLine(note)
          } else {
            Text(footer)
              .font(note.font)
              .lineSpacing(note.size * PreferenceLeading.note - note.size)
          }
        }
        .foregroundStyle(usesGroupedMetrics ? vars.colorContentMuted : vars.colorContentSubtle)
        .padding(.horizontal, inset)
        .padding(.top, usesGroupedMetrics ? vars.preferencesGroupedPadding : vars.preferencesFooterGap)
      }
    }
    .environment(\.preferenceRowStyle, style)
  }
}

public extension PreferenceSection where Action == EmptyView {
  /// A section whose heading carries no control.
  init(
    label: String? = nil,
    footer: String? = nil,
    variant: PreferenceSectionVariant = .automatic,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.init(
      label: label,
      footer: footer,
      variant: variant,
      action: { EmptyView() },
      content: content
    )
  }
}

/// A titled run of sections, for a page whose sections come in bunches.
///
/// Sections stay one size everywhere; the level above them is a title that
/// outranks them, not a section shrunk to fit underneath one. A heading then
/// means the same thing wherever it is met.
public struct PreferenceGroup<Content: View, Action: View>: View {
  public var title: String
  /// The line under the title, for what the group is for.
  public var description: String?
  public var action: () -> Action
  @ViewBuilder public var content: () -> Content

  @Environment(\.preferenceColumnInset) private var columnInset
  @Environment(\.theme) private var theme

  public init(
    title: String,
    description: String? = nil,
    @ViewBuilder action: @escaping () -> Action,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.title = title
    self.description = description
    self.action = action
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars

    let note = vars.bodySmall
    VStack(alignment: .leading, spacing: 0) {
      HStack(spacing: vars.spacing4) {
        // Half a step: the title's leading and the description's already
        // open the pair.
        VStack(alignment: .leading, spacing: vars.spacing05) {
          // The group outranks its sections typographically, and it has to
          // outrank the rows by more than a weight: a row's title is the same
          // 12px, so a title one grade heavier read as one more row.
          // `titleMedium` — two sizes up, at the label weight — is the first
          // face that stands over a row. A section heading stays a
          // SectionLabel.
          Text(title)
            .preferenceLine(vars.titleMedium)
            .foregroundStyle(vars.colorContent)
          if let description {
            Text(description)
              .preferenceLine(note)
              .foregroundStyle(vars.colorContentMuted)
          }
        }
        Spacer(minLength: 0)
        HeadingAction { action() }
      }
      .padding(.horizontal, columnInset ?? 0)
      .padding(.bottom, vars.preferencesTitleGap)

      PreferencesColumnLayout(spacing: vars.preferencesSectionGap) {
        content()
      }
    }
  }
}

public extension PreferenceGroup where Action == EmptyView {
  /// A group whose heading carries no control.
  init(
    title: String,
    description: String? = nil,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.init(title: title, description: description, action: { EmptyView() }, content: content)
  }
}

/// Vertical alignment of a ``PreferenceRow``'s leading text and trailing control.
public enum PreferenceRowAlign: String, CaseIterable, Sendable {
  case center
  case top
}

/// One preference row: title and optional subtitle left, control right.
///
/// Both columns reserve vertical space. The taller column sets the row's
/// height when a subtitle or a wrapped control exceeds the minimum.
public struct PreferenceRow<Icon: View, Trailing: View>: View {
  public var title: String
  /// The second line, for what the title cannot say in three words.
  public var subtitle: String?
  /// Makes the row open something. It grows the hover wash that says so; rows
  /// that only carry a control leave this off and stay inert.
  public var onOpen: (() -> Void)?
  /// Optional URL opened via `\.openURL` when the row is pressed.
  public var href: URL?
  /// Vertical alignment between the label stack and trailing control.
  public var align: PreferenceRowAlign
  public var tint: Tint
  /// A glyph or avatar before the title, for rows that name a thing.
  @ViewBuilder public var icon: () -> Icon
  @ViewBuilder public var trailing: () -> Trailing

  @Environment(\.theme) private var theme
  @Environment(\.preferenceRowStyle) private var rowStyle
  @Environment(\.openURL) private var openURL
  @FocusState private var focused: Bool

  private var usesGroupedMetrics: Bool { rowStyle.usesGroupedMetrics }

  public init(
    title: String,
    subtitle: String? = nil,
    onOpen: (() -> Void)? = nil,
    href: URL? = nil,
    align: PreferenceRowAlign = .center,
    tint: Tint = .neutral,
    @ViewBuilder icon: @escaping () -> Icon,
    @ViewBuilder trailing: @escaping () -> Trailing
  ) {
    self.title = title
    self.subtitle = subtitle
    self.onOpen = onOpen
    self.href = href
    self.align = align
    self.tint = tint
    self.icon = icon
    self.trailing = trailing
  }

  private var isInteractive: Bool {
    onOpen != nil || href != nil
  }

  public var body: some View {
    let vars = theme.vars
    let hoverInset = rowStyle == .plain ? vars.spacing2 : 0
    let separate = rowStyle == .separate
    let radius: CGFloat = switch rowStyle {
    case .separate: vars.radiusLarge
    case .grouped: 0
    case .plain: vars.controlContainerRadius
    }
    if isInteractive {
      let trigger: () -> Void = {
        if let onOpen {
          onOpen()
        } else if let href {
          openURL(href)
        }
      }
      Pressable(action: trigger, cornerRadius: radius) { state in
        let hovered = state.hovered || state.pressed
        row
          .padding(.horizontal, hoverInset)
          .background(background(hovered: hovered && !separate))
          .clipShape(RoundedRectangle(cornerRadius: radius, style: .circular))
          .preferenceFrame(vars, visible: separate, hovered: hovered)
          .animation(vars.motion, value: state.controlState)
      }
      // Pulled out and pushed back in, so the wash is wider than the text
      // while the row still starts on the same left edge as the inert rows
      // above it.
      .padding(.horizontal, -hoverInset)
      .focused($focused)
      .focusRing(
        visible: focused,
        color: vars.focusRing,
        cornerRadius: radius,
        width: vars.focusWidth
      )
    } else {
      row.preferenceFrame(vars, visible: separate)
    }
  }

  private var row: some View {
    let vars = theme.vars
    let minimum = usesGroupedMetrics ? vars.preferencesGroupedMinHeight : vars.preferencesRowMinHeight
    let titleStyle = usesGroupedMetrics ? vars.bodyMedium : vars.labelMedium.withWeight(.medium)
    let note = usesGroupedMetrics ? vars.bodySmall : vars.captionSmall
    let pad = usesGroupedMetrics ? vars.preferencesGroupedPadding : vars.preferencesRowPadding
    let controlPad = usesGroupedMetrics ? vars.preferencesGroupedControlPadding : vars.preferencesRowControlPadding
    let stackAlignment: VerticalAlignment = align == .top ? .top : .center

    let horizontalInset = rowStyle == .grouped ? vars.preferencesGroupedInset : 0
    return HStack(alignment: stackAlignment, spacing: vars.spacing25) {
      // Uncoloured on purpose: a Badge or a Switch in these slots keeps its
      // own ink rather than inheriting a wash.
      if Icon.self != EmptyView.self {
        // A top-aligned glyph belongs to the title line, above any wrapped note.
        icon()
          .environment(\.dazzIconSize, vars.iconMedium)
          .frame(minHeight: align == .top ? titleStyle.lineHeight : nil)
          .padding(.top, align == .top ? pad : 0)
      }
      VStack(alignment: .leading, spacing: usesGroupedMetrics ? vars.spacing05 : vars.spacing1) {
        Text(title)
          .preferenceLine(titleStyle)
          .foregroundStyle(vars.colorContent)
          .lineLimit(1)
          .truncationMode(.tail)
        if let subtitle {
          Text(subtitle)
            .preferenceLine(note)
            .foregroundStyle(usesGroupedMetrics ? vars.colorContentMuted : vars.colorContentSubtle)
            .lineLimit(usesGroupedMetrics ? nil : 1)
            .fixedSize(horizontal: false, vertical: usesGroupedMetrics)
            .truncationMode(.tail)
        }
      }
      // The pad rides on the text, so a row that grows a subtitle keeps air
      // above the title and below it. A single line padded this way is shorter
      // than the control height, and the row's minimum still centres it.
      .padding(.vertical, pad)
      Spacer(minLength: 0)
      if Trailing.self != EmptyView.self || isInteractive {
        HStack(spacing: vars.spacing25) {
          trailing()
            .environment(\.isPreferenceAccessory, true)
          if onOpen != nil {
            Text("›")
          } else if href != nil {
            Text("↗")
              .foregroundStyle(vars.colorContentSubtle)
          }
        }
        .padding(.top, align == .top ? pad : controlPad)
        .padding(.bottom, controlPad)
      }
    }
    .multilineTextAlignment(.leading)
    .padding(.horizontal, horizontalInset)
    .frame(maxWidth: .infinity, minHeight: minimum, alignment: .leading)
  }

  /// The wash previews selection — the accent at 8% — because an interactive
  /// row here opens something; a neutral wash is for rows that merely light.
  private func background(hovered: Bool) -> Color {
    guard hovered else { return .clear }
    return theme.vars.controlColor(.plain, .surface, tint: tint, state: .hovered)
  }
}

public extension PreferenceRow where Icon == EmptyView {
  /// A row with no leading glyph.
  init(
    title: String,
    subtitle: String? = nil,
    onOpen: (() -> Void)? = nil,
    href: URL? = nil,
    align: PreferenceRowAlign = .center,
    tint: Tint = .neutral,
    @ViewBuilder trailing: @escaping () -> Trailing
  ) {
    self.init(
      title: title,
      subtitle: subtitle,
      onOpen: onOpen,
      href: href,
      align: align,
      tint: tint,
      icon: { EmptyView() },
      trailing: trailing
    )
  }
}

public extension PreferenceRow where Trailing == EmptyView {
  /// A row that carries no control on the right.
  init(
    title: String,
    subtitle: String? = nil,
    onOpen: (() -> Void)? = nil,
    href: URL? = nil,
    align: PreferenceRowAlign = .center,
    tint: Tint = .neutral,
    @ViewBuilder icon: @escaping () -> Icon
  ) {
    self.init(
      title: title,
      subtitle: subtitle,
      onOpen: onOpen,
      href: href,
      align: align,
      tint: tint,
      icon: icon,
      trailing: { EmptyView() }
    )
  }
}

public extension PreferenceRow where Icon == EmptyView, Trailing == EmptyView {
  /// A row that is text alone.
  init(
    title: String,
    subtitle: String? = nil,
    onOpen: (() -> Void)? = nil,
    href: URL? = nil,
    align: PreferenceRowAlign = .center,
    tint: Tint = .neutral
  ) {
    self.init(
      title: title,
      subtitle: subtitle,
      onOpen: onOpen,
      href: href,
      align: align,
      tint: tint,
      icon: { EmptyView() },
      trailing: { EmptyView() }
    )
  }
}

/// A heading's control sits in a zero-height slot it overhangs on both sides.
///
/// Letting a 32pt control size the line would make a heading with a button
/// taller than one without, and two sections on the same page would then start
/// at different heights. Zero rather than a negative inset, so it holds for
/// any control height and any heading size.
private struct HeadingAction<Content: View>: View {
  @ViewBuilder let content: () -> Content

  var body: some View {
    content().frame(height: 0)
  }
}

/// The leading the notes under a heading are set at. A ratio rather than a
/// token, because that is how the stylesheet states it.
private enum PreferenceLeading {
  static let note: CGFloat = 1.7
}

/// A theme's value and accessible name, optionally drawn in another palette.
public struct PreferenceThemeOption<Value: Hashable>: Identifiable {
  public var value: Value
  public var label: String
  public var theme: ThemeName?
  public var id: Value { value }

  public init(value: Value, label: String, theme: ThemeName? = nil) {
    self.value = value
    self.label = label
    self.theme = theme
  }

  var variables: ThemeVariables {
    (theme ?? ThemeName(rawValue: String(describing: value)) ?? .cobaltLight).variables
  }
}

public extension PreferenceThemeOption where Value == ThemeFamily {
  /// Creates a swatch option for a typed ``ThemeFamily``, previewed in the
  /// specified light/dark half.
  init(family: ThemeFamily, dark: Bool) {
    self.init(value: family, label: family.displayName, theme: family.themeName(dark: dark))
  }

  /// Creates a swatch option for a typed ``ThemeFamily``, previewed in the
  /// specified SwiftUI `ColorScheme`.
  init(family: ThemeFamily, colorScheme: ColorScheme) {
    self.init(family: family, dark: colorScheme == .dark)
  }
}

/// A wrapping run of miniature windows, each drawn in its own theme.
/// Selection reports a value; applying that theme remains the host's decision.
public struct PreferenceThemeSwatches<Value: Hashable>: View {
  public var options: [PreferenceThemeOption<Value>]
  public var value: Value?
  public var onValueChange: ((Value) -> Void)?
  @State private var own: Value?
  @Environment(\.theme) private var page

  public init(
    options: [PreferenceThemeOption<Value>],
    value: Value? = nil,
    defaultValue: Value? = nil,
    onValueChange: ((Value) -> Void)? = nil
  ) {
    self.options = options
    self.value = value
    self.onValueChange = onValueChange
    _own = State(initialValue: defaultValue)
  }

  public var body: some View {
    PreferenceSwatchLayout(spacing: page.vars.preferencesThemeSwatchesGap) {
      ForEach(options) { option in
        PreferenceSwatch(
          option: option, selected: option.value == (value ?? own)
        ) {
          own = option.value
          onValueChange?(option.value)
        }
      }
    }
    .padding(.vertical, page.vars.preferencesThemeSwatchesPadding)
    .accessibilityElement(children: .contain)
  }
}

private struct PreferenceSwatch<Value: Hashable>: View {
  let option: PreferenceThemeOption<Value>
  let selected: Bool
  let action: () -> Void
  @Environment(\.theme) private var page
  @Environment(\.layoutDirection) private var direction
  @FocusState private var focused: Bool

  var body: some View {
    let outer = page.vars
    let vars = option.variables
    let radius = outer.radiusLarge
    Tooltip {
      Text(option.label)
    } content: {
      Pressable(action: action, cornerRadius: radius) { _ in
        Canvas { context, size in
          let rect = CGRect(origin: .zero, size: size)
          let rule = vars.strokeHairline
          let column = (size.width - rule * 2) * 0.3
          let window = Path(roundedRect: rect, cornerRadius: radius)
          context.clip(to: window)
          context.fill(window, with: .color(vars.colorSurface))
          if direction == .rightToLeft {
            context.translateBy(x: size.width, y: 0)
            context.scaleBy(x: -1, y: 1)
          }
          context.fill(Path(CGRect(x: rule, y: rule, width: column,
            height: size.height - rule * 2)), with: .color(vars.colorSurfaceColumn))
          context.fill(Path(CGRect(x: column, y: rule, width: rule,
            height: size.height - rule * 2)), with: .color(vars.colorBorderStrong))
          let left = rule + column + vars.spacing1
          let width = size.width - rule - vars.spacing1 - left
          context.fill(Path(roundedRect: CGRect(x: left, y: rule + vars.spacing1,
            width: width, height: vars.spacing05), cornerRadius: vars.spacingPx),
            with: .color(vars.colorContent))
          context.fill(Path(roundedRect: CGRect(x: left,
            y: size.height - rule - vars.spacing1 - vars.spacing15,
            width: width * 0.6, height: vars.spacing15), cornerRadius: vars.spacingPx),
            with: .color(vars.colorPrimary[500]))
        }
        .frame(width: outer.controlSmallSize * 1.5, height: outer.controlSmallSize)
        .border(vars.colorBorderStrong, width: vars.strokeHairline,
          cornerRadius: radius)
        .overlay {
          if selected {
            let gap = outer.strokeHairline
            let stroke = outer.strokeControl
            RoundedRectangle(cornerRadius: radius + gap + stroke / 2)
              .stroke(outer.controlColor(.outlined, .border,
                tint: .primary, state: .normal), lineWidth: stroke)
              .padding(-gap - stroke / 2)
              .background {
                RoundedRectangle(cornerRadius: radius + gap)
                  .stroke(outer.colorSurface, lineWidth: gap)
                  .padding(-gap / 2)
              }
              .allowsHitTesting(false)
          }
        }
      }
      .focused($focused)
      .focusRing(visible: focused, color: outer.focusRing,
        cornerRadius: radius, width: outer.focusWidth)
      .accessibilityLabel(option.label)
      .accessibilityAddTraits(selected ? [.isSelected] : [])
    }
  }
}

/// The last row aligns to the trailing edge as CSS's flex-end does.
private struct PreferenceSwatchLayout: Layout {
  var spacing: CGFloat

  struct Cache {
    var sizes: [CGSize]
  }

  func makeCache(subviews: Subviews) -> Cache {
    Cache(sizes: subviews.map { $0.sizeThatFits(.unspecified) })
  }

  func updateCache(_ cache: inout Cache, subviews: Subviews) {
    cache.sizes = subviews.map { $0.sizeThatFits(.unspecified) }
  }

  // Keep the minimum number of lines, then distribute equal-size previews
  // across them. A mixed set keeps its intrinsic widths and natural wrapping.
  private func balancedWidth(_ limit: CGFloat, sizes: [CGSize]) -> CGFloat {
    guard let width = sizes.first?.width, width > 0,
      sizes.allSatisfy({ $0.width == width }) else { return limit }
    let stride = width + spacing
    let count = CGFloat(sizes.count)
    let capacity = max(1, floor((limit + spacing) / stride))
    let lines = max(1, ceil(count / capacity))
    return ceil(count / lines) * stride - spacing
  }

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
    let sizes = cache.sizes
    guard !sizes.isEmpty else { return .zero }
    let limit = balancedWidth(proposal.width ?? .infinity, sizes: sizes)
    var totalWidth: CGFloat = 0
    var totalHeight: CGFloat = 0
    var rowWidth: CGFloat = 0
    var rowHeight: CGFloat = 0
    for size in sizes {
      if rowWidth > 0, rowWidth + spacing + size.width > limit {
        totalWidth = max(totalWidth, rowWidth)
        totalHeight += rowHeight + spacing
        rowWidth = size.width
        rowHeight = size.height
      } else {
        rowWidth += (rowWidth > 0 ? spacing : 0) + size.width
        rowHeight = max(rowHeight, size.height)
      }
    }
    totalWidth = max(totalWidth, rowWidth)
    totalHeight += rowHeight
    return CGSize(width: totalWidth, height: totalHeight)
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize,
    subviews: Subviews, cache: inout Cache
  ) {
    let sizes = cache.sizes
    let count = sizes.count
    guard count > 0 else { return }
    let limit = balancedWidth(bounds.width, sizes: sizes)
    var y = bounds.minY
    var start = 0
    while start < count {
      var end = start
      var rowWidth: CGFloat = 0
      var rowHeight: CGFloat = 0
      while end < count {
        let size = sizes[end]
        let nextWidth = rowWidth > 0 ? rowWidth + spacing + size.width : size.width
        if rowWidth > 0, nextWidth > limit { break }
        rowWidth = nextWidth
        rowHeight = max(rowHeight, size.height)
        end += 1
      }
      var x = bounds.maxX - rowWidth
      for index in start..<end {
        let size = sizes[index]
        subviews[index].place(
          at: CGPoint(x: x, y: y), anchor: .topLeading,
          proposal: ProposedViewSize(size))
        x += size.width + spacing
      }
      y += rowHeight + spacing
      start = end
    }
  }
}

private struct PreferenceRowBounds: PreferenceKey {
  static let defaultValue: [Anchor<CGRect>] = []

  static func reduce(value: inout [Anchor<CGRect>], nextValue: () -> [Anchor<CGRect>]) {
    value.append(contentsOf: nextValue())
  }
}

internal struct PreferenceRuleLayoutKey: LayoutValueKey {
  static let defaultValue = false
}

extension View {
  internal func preferenceRule() -> some View {
    layoutValue(key: PreferenceRuleLayoutKey.self, value: true)
  }
}

/// Vertical column that halves the step on either side of a rule so a divider
/// sits in the middle of the existing gap instead of doubling it.
private struct PreferencesColumnLayout: Layout {
  var spacing: CGFloat
  // A grouped section insets explicit rules and leaves no gap beside them.
  var groupedInset: CGFloat? = nil

  private var ruleSpacing: CGFloat { groupedInset == nil ? spacing / 2 : 0 }

  static var layoutProperties: LayoutProperties {
    var properties = LayoutProperties()
    properties.stackOrientation = .vertical
    return properties
  }

  func sizeThatFits(
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) -> CGSize {
    guard !subviews.isEmpty else { return .zero }
    let childProposal = ProposedViewSize(width: proposal.width, height: nil)
    var maxWidth: CGFloat = 0
    var totalHeight: CGFloat = 0
    var previousWasRule = false

    for index in subviews.indices {
      let subview = subviews[index]
      let size = subview.sizeThatFits(childProposal)
      let currentIsRule = subview[PreferenceRuleLayoutKey.self]
      if index > 0 {
        totalHeight += (previousWasRule || currentIsRule) ? ruleSpacing : spacing
      }
      maxWidth = max(maxWidth, size.width)
      totalHeight += size.height
      previousWasRule = currentIsRule
    }

    return CGSize(width: maxWidth, height: totalHeight)
  }

  func placeSubviews(
    in bounds: CGRect,
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) {
    guard !subviews.isEmpty else { return }
    let childProposal = ProposedViewSize(width: bounds.width, height: nil)
    var y = bounds.minY
    var previousWasRule = false

    for index in subviews.indices {
      let subview = subviews[index]
      let size = subview.sizeThatFits(childProposal)
      let currentIsRule = subview[PreferenceRuleLayoutKey.self]
      if index > 0 {
        y += (previousWasRule || currentIsRule) ? ruleSpacing : spacing
      }
      let inset = currentIsRule ? groupedInset ?? 0 : 0
      subview.place(
        at: CGPoint(x: bounds.minX + inset, y: y),
        anchor: .topLeading,
        proposal: ProposedViewSize(width: max(0, bounds.width - 2 * inset), height: size.height)
      )
      y += size.height
      previousWasRule = currentIsRule
    }
  }
}

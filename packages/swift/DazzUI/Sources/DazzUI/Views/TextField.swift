import FluentIcons
import SwiftUI

#if os(macOS)
  import AppKit
#endif

/// Whether the control is reporting a problem.

/// An erroring control is re-tinted rather than given a second palette, so its
/// border, wash, ink and focus glow all move together.

// MARK: - The shared box

/// The colours the text controls' shared box paints in one state.
///
/// The box is a recessed card — one step below the paper — that lifts to the
/// paper on focus behind an accent border and a soft accent wash. That
/// card→paper transition *is* the focus signal; a field that stays white can
/// only signal with its ring.

// MARK: - TextField

/// A text control: a line of text, or a box of it.
///
/// `multiline` is the axis rather than a view of its own, because the box, the
/// states and the tinting are one design either way. What it changes: the box
/// takes the container corner rather than the control corner — a theme that
/// makes controls pills would otherwise turn a growing box into a lozenge —
/// the leading opens up, because this is the one text control whose text
/// wraps, and the height becomes a floor rather than the control height.
///
/// Named `TextField` rather than prefixed, and reached as
/// `DazzUI.TextField` where `SwiftUI.TextField` is also in scope.

// MARK: - Select

/// One entry in a ``Select``.

/// Options set under a heading, the way `<optgroup>` groups them.

/// What a ``Select``'s list holds: an option, or a group of them under a
/// heading. React's `options` takes the two mixed, in the order they are
/// listed — a flat "Unassigned" above a "People" and an "Agents" group.

/// How wide a ``Select``'s box is.

/// A dropdown in the shape of a ``TextField``.
///
/// A Select is a TextField with a chevron, so it shares the box outright: the
/// same height, the same corner, the same border recipe, the same focus lift.
/// Its list is the ``MenuSheet``, the panel a ``Menu`` and a ``Combobox``
/// open, with a tick on the chosen row and, where the options are grouped,
/// each group under its heading.
///
/// The trigger is drawn here rather than handed to `SwiftUI.Menu` as a label.
/// On macOS that menu flattens its label into a native pop-up button — a title
/// and an image — so the box's height and padding are dropped and the chevron
/// is moved to the leading edge, whatever the label's own layout says.
///
/// It fills the width offered, as the stylesheet's `width: 100%` has it; a
/// select that should be as wide as what it says, or as its longest choice,
/// asks with `width`.

// MARK: - FieldValue

/// A value in the shape of an input, for a row that reports rather than edits.
///
/// Not a disabled input: nothing here was ever editable, so nothing is greyed
/// out to say it stopped being.

public enum TextFieldSize: String, CaseIterable, Sendable {
  case small
  case medium
  case large

  /// The shared size profile the box's geometry and type come off.
  public var controlSize: ControlSize {
    switch self {
    case .small: return .small
    case .medium: return .medium
    case .large: return .large
    }
  }
}
public enum TextFieldState: String, CaseIterable, Sendable {
  case `default`
  case error
}
public func tintFor(_ state: TextFieldState, _ tint: Tint) -> Tint {
  state == .error ? .danger : tint
}
extension EnvironmentValues {
  // InputGroup owns the surface and focus ring of its entire row.
  var allowsFieldGlass: Bool {
    isGlassActive && isEnabled && !inInputGroup
  }
}

struct FieldStyle: Equatable {
  let surface: Color
  let border: Color
  let content: Color
  let glow: Color
  let glowing: Bool

  init(
    vars: ThemeVariables, tint: Tint, invalid: Bool, enabled: Bool, focused: Bool,
    mac: Bool = false, inline: Bool = false
  ) {
    let ramp = vars.ramp(tint)

    // The stylesheet writes base, `:focus`, `[aria-invalid]` and `:disabled`
    // at equal specificity in that order, so the later rule wins: disabled
    // outranks the error tone, which outranks the focused lift.
    if !enabled {
      self.surface = vars.controlColor(.normal, .surface, tint: tint, state: .disabled)
      self.content = vars.controlColor(.normal, .content, tint: tint, state: .disabled)
    } else if invalid {
      self.surface = ramp[50]
      self.content = ramp[800]
    } else {
      self.surface = inline ? .clear : (mac || focused ? vars.colorSurface : vars.colorSurfaceMuted)
      self.content = vars.colorContent
    }

    if inline && enabled && !invalid {
      self.border = .clear
    } else {
      self.border = invalid || (focused && enabled) ? ramp[600] : vars.colorBorderStrong
    }
    // The error rule replaces no box-shadow, so a focused field glows whatever
    // tone it is in — and erroring, it is already on the danger ramp.
    self.glow = mac && !invalid ? vars.focusRing : ramp[600].opacity(vars.focusGlowAlpha)
    self.glowing = focused && enabled
  }

  /// Entered text is body weight rather than the profile's label weight — a
  /// query typed in semibold reads as shouting — and takes the semantic code
  /// face where the value is a key, an ID, or a URL.
  static func font(size: CGFloat, mono: Bool, vars: ThemeVariables) -> Font {
    mono
      ? vars.codeFont(size: size, weight: vars.bodySmall.weight)
      : .system(size: size, weight: vars.bodySmall.weight)
  }

  /// A face the caller chose, as a host's class sets `font-family`,
  /// `font-size` and `font-weight` on the field; mono still takes the code
  /// face, in the chosen size and weight.
  static func font(_ style: TypeStyle, mono: Bool, vars: ThemeVariables) -> Font {
    mono
      ? vars.codeFont(size: style.size, weight: style.weight)
      : style.resolvedFont(weight: style.weight)
  }
}
extension View {
  /// The box the text controls share, and share deliberately: a Select is an
  /// TextField with a chevron and a FieldValue is one that was never editable, so
  /// the three drifting apart would be the bug rather than the feature.
  func fieldChrome(
    _ style: FieldStyle,
    cornerRadius: CGFloat,
    vars: ThemeVariables,
    grouped: Bool = false,
    glass: Bool = false
  ) -> some View {
    self
      .foregroundStyle(style.content)
      .background(grouped || glass ? Color.clear : style.surface)
      .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .circular))
      #if os(macOS)
        // Keep the editor, caret and validation ring independent of the material.
        .background {
          if #available(macOS 26.0, *), glass && !grouped {
            ControlGlass(
              radius: cornerRadius,
              tint: style.surface.opacity(style.glowing ? 0.55 : 0.2),
              interactive: false
            )
          }
        }
      #endif
      .border(grouped ? .clear : style.border, width: vars.strokeHairline, cornerRadius: cornerRadius)
      // A wash rather than the system ring: the field's focus signal is its
      // own tint, which is what makes an erroring field glow danger.
      .focusRing(
        visible: !grouped && style.glowing,
        color: style.glow,
        cornerRadius: cornerRadius,
        width: vars.focusWidth
      )
      .animation(vars.motion, value: style)
  }
}
public struct TextField: View {
  @Binding public var text: String
  public var placeholder: String
  public var size: TextFieldSize
  public var state: TextFieldState
  public var tint: Tint
  /// Set the mono face — for a key, an ID, or a URL.
  public var mono: Bool
  public var enabled: Bool
  public var clearable: Bool
  public var showCount: Bool
  public var autoGrow: Bool
  /// Draw as a box that grows rather than as a single line.
  public var multiline: Bool
  /// Hide what is typed — React's `type="password"`. A secure field is one
  /// line, so it is not also `multiline`.
  public var secure: Bool
  /// The face, size and weight the text is set in — what a host's class
  /// sets on React's field, a task's title in `titleSmall`, say. `nil` is
  /// the field's own: the size profile's, at body weight. The line height
  /// stays the field's, so a single line keeps the control height.
  public var typeStyle: TypeStyle?
  /// How many lines a multiline field opens at — the textarea's `rows`, two
  /// unless set, as a textarea's are. The box is never shorter than its
  /// floor, `spacing-20`.
  public var rows: Int
  /// Optional leading adornment view (e.g. a search or key icon).
  public var leading: AnyView?
  /// Optional trailing adornment view (e.g. a unit label, badge, or clear button).
  public var trailing: AnyView?
  /// Renders without box chrome (no background fill, hairline border, or focus
  /// ring) for inline titles or plain multiline note/translation editors.
  public var borderless: Bool
  /// When true on a multiline field on macOS, plain Return invokes `onSubmit`
  /// (only when no IME composition is active) while Shift+Return inserts a newline.
  public var submitOnReturn: Bool
  /// Invoked when the user submits the field.
  public var onSubmit: (() -> Void)?

  @Environment(\.theme) private var theme
  @Environment(\.inInputGroup) private var grouped
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @FocusState private var focused: Bool

  public init(
    text: Binding<String>,
    placeholder: String = "",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    mono: Bool = false,
    enabled: Bool = true,
    multiline: Bool = false,
    clearable: Bool = false,
    showCount: Bool = false,
    autoGrow: Bool = false,
    secure: Bool = false,
    typeStyle: TypeStyle? = nil,
    rows: Int = 2,
    leading: (any View)? = nil,
    trailing: (any View)? = nil,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    onSubmit: (() -> Void)? = nil
  ) {
    self._text = text
    self.placeholder = placeholder
    self.size = size
    self.state = state
    self.tint = tint
    self.mono = mono
    self.enabled = enabled
    self.multiline = multiline
    self.clearable = clearable
    self.showCount = showCount
    self.autoGrow = autoGrow
    self.secure = secure
    self.typeStyle = typeStyle
    self.rows = rows
    self.leading = leading.map { AnyView($0) }
    self.trailing = trailing.map { AnyView($0) }
    self.borderless = borderless
    self.submitOnReturn = submitOnReturn
    self.onSubmit = onSubmit
  }

  /// Convenience initializer accepting `@ViewBuilder` `leading` and `trailing` adornments.
  public init<Leading: View, Trailing: View>(
    text: Binding<String>,
    placeholder: String = "",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    mono: Bool = false,
    enabled: Bool = true,
    multiline: Bool = false,
    clearable: Bool = false,
    showCount: Bool = false,
    autoGrow: Bool = false,
    secure: Bool = false,
    typeStyle: TypeStyle? = nil,
    rows: Int = 2,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    onSubmit: (() -> Void)? = nil,
    @ViewBuilder leading: () -> Leading,
    @ViewBuilder trailing: () -> Trailing
  ) {
    self.init(
      text: text,
      placeholder: placeholder,
      size: size,
      state: state,
      tint: tint,
      mono: mono,
      enabled: enabled,
      multiline: multiline,
      clearable: clearable,
      showCount: showCount,
      autoGrow: autoGrow,
      secure: secure,
      typeStyle: typeStyle,
      rows: rows,
      leading: Leading.self == EmptyView.self ? nil : leading(),
      trailing: Trailing.self == EmptyView.self ? nil : trailing(),
      borderless: borderless,
      submitOnReturn: submitOnReturn,
      onSubmit: onSubmit
    )
  }

  /// Convenience initializer accepting a `@ViewBuilder` `leading` adornment.
  public init<Leading: View>(
    text: Binding<String>,
    placeholder: String = "",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    mono: Bool = false,
    enabled: Bool = true,
    multiline: Bool = false,
    clearable: Bool = false,
    showCount: Bool = false,
    autoGrow: Bool = false,
    secure: Bool = false,
    typeStyle: TypeStyle? = nil,
    rows: Int = 2,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    onSubmit: (() -> Void)? = nil,
    @ViewBuilder leading: () -> Leading
  ) {
    self.init(
      text: text,
      placeholder: placeholder,
      size: size,
      state: state,
      tint: tint,
      mono: mono,
      enabled: enabled,
      multiline: multiline,
      clearable: clearable,
      showCount: showCount,
      autoGrow: autoGrow,
      secure: secure,
      typeStyle: typeStyle,
      rows: rows,
      leading: Leading.self == EmptyView.self ? nil : leading(),
      trailing: nil,
      borderless: borderless,
      submitOnReturn: submitOnReturn,
      onSubmit: onSubmit
    )
  }

  /// Convenience initializer accepting a `@ViewBuilder` `trailing` adornment.
  public init<Trailing: View>(
    text: Binding<String>,
    placeholder: String = "",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    mono: Bool = false,
    enabled: Bool = true,
    multiline: Bool = false,
    clearable: Bool = false,
    showCount: Bool = false,
    autoGrow: Bool = false,
    secure: Bool = false,
    typeStyle: TypeStyle? = nil,
    rows: Int = 2,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    onSubmit: (() -> Void)? = nil,
    @ViewBuilder trailing: () -> Trailing
  ) {
    self.init(
      text: text,
      placeholder: placeholder,
      size: size,
      state: state,
      tint: tint,
      mono: mono,
      enabled: enabled,
      multiline: multiline,
      clearable: clearable,
      showCount: showCount,
      autoGrow: autoGrow,
      secure: secure,
      typeStyle: typeStyle,
      rows: rows,
      leading: nil,
      trailing: Trailing.self == EmptyView.self ? nil : trailing(),
      borderless: borderless,
      submitOnReturn: submitOnReturn,
      onSubmit: onSubmit
    )
  }

  public var body: some View {
    let vars = theme.vars
    let metrics = vars.metrics(size.controlSize)
    let ramp = tintFor(state, tint)

    let glass = allowsGlass && enabled && state != .error && !borderless && !multiline
    let hintInk = glass ? vars.colorContentMuted : vars.colorContentFaint

    let editor = ZStack(alignment: multiline ? .topLeading : .leading) {
      #if !os(Windows) && !os(Linux) && !os(WASI)
        if text.isEmpty {
          Text(placeholder).foregroundStyle(hintInk)
        }
      #endif
      Group {
        if secure && !multiline {
          SwiftUI.SecureField(nativePlaceholder, text: $text)
            .onSubmit { onSubmit?() }
        } else {
          SwiftUI.TextField(
            nativePlaceholder,
            text: $text,
            axis: multiline ? .vertical : .horizontal
          )
          .onSubmit {
            if !multiline { onSubmit?() }
          }
        }
      }
      .textFieldStyle(.plain)
      .focused($focused)
      .disabled(!enabled)
      .frame(
        maxWidth: .infinity,
        maxHeight: (multiline || borderless) ? nil : .infinity,
        alignment: multiline ? .topLeading : .leading
      )
    }
    .font(
      typeStyle.map { FieldStyle.font($0, mono: mono, vars: vars) }
        ?? FieldStyle.font(size: metrics.content.size, mono: mono, vars: vars)
    )

    let canClear = clearable && !multiline && enabled && !text.isEmpty
    let adorned = Group {
      if leading != nil || trailing != nil || (clearable && !multiline) {
        HStack(alignment: multiline ? .top : .center, spacing: vars.spacing2) {
          if let leading {
            leading
              .environment(\.dazzIconSize, metrics.iconSize)
              .foregroundStyle(hintInk)
          }
          editor
          if canClear {
            IconButton(label: "Clear", icon: .dismiss12Regular, size: .small) {
              text = ""
              focused = true
            }
          }
          if let trailing {
            trailing
              .environment(\.dazzIconSize, metrics.iconSize)
              .foregroundStyle(hintInk)
          }
        }
      } else {
        editor
      }
    }

    let sized = Group {
      if multiline {
        let line = proseLine(metrics: metrics)
        // The textarea's height: `rows` lines, its padding and its border,
        // and never under the floor its `min-height` sets.
        let height = max(
          vars.spacing20,
          line.lineHeight * CGFloat(max(1, rows)) + vars.spacing25 * 2 + vars.strokeHairline * 2
        )
        adorned
          .lineBox(line)
          .fixedSize(horizontal: false, vertical: autoGrow)
          .frame(maxWidth: .infinity, alignment: .topLeading)
          .padding(.bottom, showCount ? vars.captionSmall.lineHeight + vars.spacing1 : 0)
          .padding(.vertical, borderless ? 0 : vars.spacing25)
          .padding(.horizontal, borderless ? 0 : metrics.paddingInline)
          .frame(minHeight: borderless ? line.lineHeight * CGFloat(max(1, rows)) : height, alignment: .topLeading)
          .overlay(alignment: .bottomTrailing) {
            if showCount {
              Text(String(text.count))
                .font(vars.captionSmall.font)
                .foregroundStyle(vars.colorContentSecondary)
                .accessibilityLabel("\(text.count) characters")
                .padding(.bottom, borderless ? 0 : vars.spacing15)
                .padding(.trailing, borderless ? 0 : metrics.paddingInline)
                .allowsHitTesting(false)
            }
          }
      } else {
        adorned
          .lineLimit(1)
          .padding(.horizontal, borderless ? 0 : metrics.paddingInline)
          // Single-line controls take the shared control height, so a form can
          // mix them with buttons without the rows stepping. It wins over the
          // profile's block padding, which is what the stylesheet's `height`
          // does too.
          .frame(height: borderless ? nil : metrics.size)
      }
    }
    // The whole box is the field's, as a textarea's is: a press anywhere in it
    // — below a multiline field's last line, in its padding — focuses the
    // text. Behind the text, so a press on the text itself places the caret.
    .background {
      Color.clear
        .contentShape(Rectangle())
        .onTapGesture { if enabled { focused = true } }
    }
    .background {
      #if os(macOS)
        if multiline && submitOnReturn && focused && enabled, let onSubmit {
          IMESafeReturnKeyMonitor(active: true, onSubmit: onSubmit)
        }
      #endif
    }

    return Group {
      if borderless {
        sized.foregroundStyle(enabled ? vars.colorContent : vars.colorContentFaint)
      } else {
        sized.fieldChrome(
          FieldStyle(
            vars: vars,
            tint: ramp,
            invalid: state == .error,
            enabled: enabled,
            focused: focused,
            mac: theme.usesMacControls
          ),
          // A growing box takes the container corner; a single line takes the
          // field corner, one step above the buttons' in every drawn family.
          cornerRadius: multiline ? vars.radiusLarge : vars.controlFieldRadius,
          vars: vars, grouped: grouped, glass: glass
        )
      }
    }
    .preference(key: GroupFocus.self, value: grouped && focused)
  }

  private var nativePlaceholder: String {
    #if os(Windows) || os(Linux) || os(WASI)
      placeholder
    #else
      ""
    #endif
  }

  /// `line-height: 1.6` — prose leading, stated as a multiple in the
  /// stylesheet rather than held as a token.
  private static var proseLeading: CGFloat { 1.6 }

  /// The face a multiline field's lines are set in, in its prose line box.
  private func proseLine(metrics: ControlMetrics) -> TypeStyle {
    let vars = theme.vars
    let face =
      typeStyle
      ?? TypeStyle(
        family: vars.bodySmall.family,
        size: metrics.content.size,
        weight: vars.bodySmall.weight,
        lineHeight: 0
      )
    return TypeStyle(
      family: face.family,
      size: face.size,
      weight: face.weight,
      lineHeight: face.size * Self.proseLeading
    )
  }
}
public struct SelectOption<Value: Hashable>: Identifiable {
  public var value: Value
  public var label: String
  public var enabled: Bool

  public init(value: Value, label: String, enabled: Bool = true) {
    self.value = value
    self.label = label
    self.enabled = enabled
  }

  public var id: Value { value }
}
public struct SelectGroup<Value: Hashable> {
  public var label: String
  public var options: [SelectOption<Value>]

  public init(_ label: String, options: [SelectOption<Value>]) {
    self.label = label
    self.options = options
  }
}
public enum SelectEntry<Value: Hashable> {
  case option(SelectOption<Value>)
  case group(SelectGroup<Value>)

  /// A flat option.
  public static func option(value: Value, label: String, enabled: Bool = true) -> Self {
    .option(SelectOption(value: value, label: label, enabled: enabled))
  }

  /// Options under a heading.
  public static func group(_ label: String, options: [SelectOption<Value>]) -> Self {
    .group(SelectGroup(label, options: options))
  }

  fileprivate var options: [SelectOption<Value>] {
    switch self {
    case .option(let option): return [option]
    case .group(let group): return group.options
    }
  }
}
public enum SelectWidth: Sendable {
  /// The width offered, as the stylesheet's `width: 100%` makes it — the
  /// default, in a form or a column of a set width.
  case fill
  /// As wide as the value shown, as `width: auto` makes it — a select in a
  /// toolbar, beside the controls it filters.
  case value
  /// As wide as the longest option, so choosing a shorter one does not make
  /// it jump — the stylesheet's `min-width` set to the longest choice.
  case longestOption
}
public struct Select<Value: Hashable>: View {
  public var entries: [SelectEntry<Value>]
  @Binding public var selection: Value
  public var size: TextFieldSize
  public var state: TextFieldState
  public var tint: Tint
  public var enabled: Bool
  /// How wide the box is.
  public var width: SelectWidth
  /// What the field says while its selection matches no option — React's
  /// `placeholder`, in the faint ink a placeholder is.
  public var placeholder: String

  @Environment(\.theme) private var theme
  @Environment(\.menuPresentation) private var presentation
  @Environment(\.isPreferenceAccessory) private var accessory
  @Environment(\.inInputGroup) private var grouped
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @FocusState private var focused: Bool
  @State private var open = false

  /// A list of options and groups of them, in the order they are listed.
  public init(
    options: [SelectEntry<Value>],
    selection: Binding<Value>,
    placeholder: String = "Choose…",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    enabled: Bool = true,
    width: SelectWidth = .fill
  ) {
    self.entries = options
    self._selection = selection
    self.placeholder = placeholder
    self.size = size
    self.state = state
    self.tint = tint
    self.enabled = enabled
    self.width = width
  }

  /// A flat list of options.
  public init(
    options: [SelectOption<Value>],
    selection: Binding<Value>,
    placeholder: String = "Choose…",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    enabled: Bool = true,
    width: SelectWidth = .fill
  ) {
    self.init(
      options: options.map { SelectEntry.option($0) },
      selection: selection,
      placeholder: placeholder,
      size: size,
      state: state,
      tint: tint,
      enabled: enabled,
      width: width
    )
  }

  /// Every option, out of its group.
  public var options: [SelectOption<Value>] {
    entries.flatMap(\.options)
  }

  public var body: some View {
    let vars = theme.vars

    trigger
      // Modal, as Base UI's select is: the form behind waits for a choice.
      .floatingPanel(
        isPresented: Binding(get: { open && !presentation.usesNativeMenus }, set: { open = $0 }),
        gap: vars.spacing1, modal: true
      ) { anchor in
        AnchoredMenuSheet(width: anchor.width) { list }
      }
      .nativeMenu(
        isPresented: $open,
        hasEntries: !entries.isEmpty,
        entries: { nativeEntries }
      )
      .onChange(of: enabled) { if !$0 { open = false } }
  }

  private var trigger: some View {
    let vars = theme.vars
    let metrics = vars.metrics(size.controlSize)
    let chosen = selectedOption()
    let chosenLabel = chosen?.label ?? placeholder
    let inline = theme.usesMacControls && accessory
    let glass = allowsGlass && enabled && state != .error && !inline
    let chevronSize = min(vars.spacing5, metrics.size)

    return Pressable(
      action: { open.toggle() },
      enabled: enabled,
      cornerRadius: vars.controlFieldRadius
    ) { interaction in
      let tracking = enabled && (interaction.hovered || open)
      HStack(spacing: inline ? vars.spacing3 : vars.spacing2) {
        ZStack(alignment: .leading) {
          if width == .longestOption {
            // Every label, unseen, so the box is the longest one's width.
            ForEach(options) { option in
              Text(option.label).hidden()
            }
            Text(placeholder).hidden()
          }
          if let chosen {
            Text(chosen.label)
          } else {
            Text(placeholder).foregroundStyle(glass ? vars.colorContentMuted : vars.colorContentFaint)
          }
        }
        .lineLimit(1)
        .truncationMode(.tail)
        .frame(maxWidth: width == .fill && !accessory ? .infinity : nil, alignment: .leading)
        if theme.usesMacControls {
          Icon(.chevronUpDown16Regular, size: vars.iconMedium)
            .frame(width: inline ? chevronSize : nil, height: inline ? chevronSize : nil)
            .background {
              if inline {
                Circle().fill(tracking ? vars.colorSurfaceSunken : vars.colorSurfaceInset)
              }
            }
        } else {
          Icon(.chevronDown12Regular, size: vars.iconSmall)
            .foregroundStyle(vars.colorContentSubtle)
        }
      }
      .font(FieldStyle.font(size: metrics.content.size, mono: false, vars: vars))
      .padding(.horizontal, (inline ? vars.spacing1 : metrics.paddingInline) + (accessory ? vars.strokeHairline : 0))
      .frame(height: metrics.size)
      // The trigger of an open list is not idle, so it lifts while the list
      // is open as well as while it holds the focus.
      .fieldChrome(
        FieldStyle(
          vars: vars,
          tint: tintFor(state, tint),
          invalid: state == .error,
          enabled: enabled,
          focused: focused || open,
          mac: theme.usesMacControls,
          inline: inline
        ),
        cornerRadius: vars.controlFieldRadius,
        vars: vars, grouped: grouped, glass: glass
      )
      .rule(grouped ? vars.colorBorderStrong : .clear, edge: .trailing, width: vars.strokeHairline)
      .glassPress(glass && interaction.pressed)
      .preference(key: GlassMemberPressed.self, value: grouped && interaction.enabled && interaction.pressed)
    }
    .focused($focused)
    .preference(key: GroupFocus.self, value: grouped && (focused || open))
    .accessibilityValue(chosenLabel)
  }

  @ViewBuilder private var list: some View {
    let vars = theme.vars

    ForEach(Array(entries.enumerated()), id: \.offset) { index, entry in
      switch entry {
      case .option(let option):
        row(option)
      case .group(let group):
        VStack(spacing: 0) {
          MenuGroupLabel(title: group.label)
          ForEach(group.options) { option in row(option) }
        }
        // `.dz-popup__group + .dz-popup__group`: a group that follows a group
        // stands a step off it.
        .padding(.top, index > 0 && entries[index - 1].isGroup ? vars.spacing1 : 0)
      }
    }
  }

  private func row(_ option: SelectOption<Value>) -> some View {
    MenuRow(
      item: MenuItem(
        option.label,
        checked: option.value == selection,
        disabled: !option.enabled
      ),
      tint: theme.usesMacControls ? tint : .neutral
    ) {
      selection = option.value
      open = false
    }
  }

  internal var nativeEntries: [NativeMenuEntry] {
    entries.flatMap { entry in
      switch entry {
      case .option(let option): return [nativeEntry(option)]
      case .group(let group):
        return [.heading(group.label)] + group.options.map(nativeEntry)
      }
    }
  }

  private func nativeEntry(_ option: SelectOption<Value>) -> NativeMenuEntry {
    .item(
      MenuItem(option.label, checked: option.value == selection, disabled: !option.enabled) {
        selection = option.value
      })
  }

  private func selectedOption() -> SelectOption<Value>? {
    for entry in entries {
      switch entry {
      case .option(let option):
        if option.value == selection { return option }
      case .group(let group):
        if let match = group.options.first(where: { $0.value == selection }) {
          return match
        }
      }
    }
    return nil
  }

  private var selectedLabel: String {
    selectedOption()?.label ?? placeholder
  }
}
extension Select {
  /// The earlier spelling of `width`: `true` is `.fill`, and `false` the
  /// longest option's width this select used to take by default.
  @available(*, deprecated, message: "Use width: — .fill, .value or .longestOption")
  public init(
    options: [SelectOption<Value>],
    selection: Binding<Value>,
    placeholder: String = "Choose…",
    size: TextFieldSize = .medium,
    state: TextFieldState = .default,
    tint: Tint = .primary,
    enabled: Bool = true,
    fullWidth: Bool
  ) {
    self.init(
      options: options,
      selection: selection,
      placeholder: placeholder,
      size: size,
      state: state,
      tint: tint,
      enabled: enabled,
      width: fullWidth ? .fill : .longestOption
    )
  }
}
extension SelectEntry {
  fileprivate var isGroup: Bool {
    if case .group = self { return true }
    return false
  }
}
public struct FieldValue<Content: View>: View {
  public var size: TextFieldSize
  /// Set the mono face — for a key, an ID, or a URL.
  public var mono: Bool
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(
    size: TextFieldSize = .medium,
    mono: Bool = false,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.size = size
    self.mono = mono
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    let metrics = vars.metrics(size.controlSize)

    content()
      .font(FieldStyle.font(size: metrics.content.size, mono: mono, vars: vars))
      .lineLimit(1)
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.horizontal, metrics.paddingInline)
      .frame(height: metrics.size)
      .fieldChrome(
        FieldStyle(vars: vars, tint: .primary, invalid: false, enabled: true, focused: false),
        cornerRadius: vars.controlFieldRadius,
        vars: vars
      )
  }
}
extension FieldValue where Content == Text {
  /// A reported value that is a plain string.
  public init(_ value: String, size: TextFieldSize = .medium, mono: Bool = false) {
    self.init(size: size, mono: mono, content: { Text(value) })
  }
}

#if os(macOS)
  /// Intercepts plain Return (without Shift) inside a focused multiline
  /// `TextField` only when the active `NSTextInputClient` has no IME marked text.
  private struct IMESafeReturnKeyMonitor: NSViewRepresentable {
    let active: Bool
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSView {
      let view = NSView()
      context.coordinator.update(active: active, onSubmit: onSubmit, view: view)
      return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
      context.coordinator.update(active: active, onSubmit: onSubmit, view: nsView)
    }

    static func dismantleNSView(_ nsView: NSView, coordinator: Coordinator) {
      coordinator.stop()
    }

    @MainActor
    final class Coordinator {
      private var monitor: Any?
      private var active = false
      private var onSubmit: () -> Void = {}
      private weak var anchorView: NSView?

      func update(active: Bool, onSubmit: @escaping () -> Void, view: NSView) {
        self.active = active
        self.onSubmit = onSubmit
        self.anchorView = view
        if active && monitor == nil {
          start()
        } else if !active && monitor != nil {
          stop()
        }
      }

      private func start() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
          guard let self, self.active else { return event }
          guard event.keyCode == 36 || event.keyCode == 76 else { return event }
          let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
          guard !modifiers.contains(.shift),
            !modifiers.contains(.command),
            !modifiers.contains(.control),
            !modifiers.contains(.option)
          else { return event }
          if let window = self.anchorView?.window, event.window !== window {
            return event
          }
          if let client = event.window?.firstResponder as? NSTextInputClient,
            client.hasMarkedText()
          {
            return event
          }
          self.onSubmit()
          return nil
        }
      }

      func stop() {
        if let monitor {
          NSEvent.removeMonitor(monitor)
        }
        monitor = nil
      }

      deinit {
        if let monitor {
          NSEvent.removeMonitor(monitor)
        }
      }
    }
  }
#endif

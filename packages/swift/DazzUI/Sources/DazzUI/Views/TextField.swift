import class NativeAPI.Clipboard
import SwiftUI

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
    vars: ThemeVariables, tint: Tint, invalid: Bool, enabled: Bool, focused: Bool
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
      self.surface = focused ? vars.colorSurface : vars.colorSurfaceMuted
      self.content = vars.colorContent
    }

    self.border = invalid || (focused && enabled) ? ramp[600] : vars.colorBorderStrong
    // The error rule replaces no box-shadow, so a focused field glows whatever
    // tone it is in — and erroring, it is already on the danger ramp.
    self.glow = ramp[600].opacity(vars.focusGlowAlpha)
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
  /// Optional upper row limit for a multiline field. When set, the editor
  /// grows up to `maxRows` lines (never below `rows`) and scrolls internally
  /// once content exceeds the limit.
  public var maxRows: Int?
  /// Alias for ``maxRows`` for callers using line-based terminology.
  public var maxLines: Int? {
    get { maxRows }
    set { maxRows = newValue }
  }
  /// Explicit line height in points. Overrides default prose leading on
  /// multiline fields and vertically centers each line within its line box.
  /// When `nil`, falls back to `typeStyle?.lineHeight` (if positive) and then
  /// to the default `1.6x` prose leading.
  public var lineHeight: CGFloat?
  /// Optional leading adornment view (e.g. a search or key icon).
  public var leading: AnyView?
  /// Optional trailing adornment view (e.g. a unit label, badge, or clear button).
  public var trailing: AnyView?
  /// Renders without box chrome (no background fill, hairline border, or focus
  /// ring) for inline titles or plain multiline note/translation editors.
  public var borderless: Bool
  /// When true on a multiline field, plain Return invokes `onSubmit`
  /// (only when no IME composition is active) while Shift+Return inserts a newline.
  public var submitOnReturn: Bool
  /// When true, Cmd+Return (macOS) or Ctrl+Return (Windows/Linux) invokes
  /// `onSubmit` when no IME composition is active.
  public var submitOnMetaReturn: Bool
  /// When true (the default) on a multiline field, Tab and Shift+Tab leave
  /// the editor instead of trapping keyboard focus, while Option/Alt+Tab
  /// still inserts a literal tab character.
  public var tabEscapesFocus: Bool
  /// Changing this value programmatically requests keyboard focus for the field.
  public var focusToken: Int
  /// Optional external `@FocusState` binding for caller-owned focus control.
  public var externalFocus: FocusState<Bool>.Binding?
  /// Invoked when the user submits the field.
  public var onSubmit: (() -> Void)?
  /// Invoked when Escape is pressed while focused and no IME composition is active.
  public var onEscape: (() -> Void)?
  /// Optional override invoked when Tab (`false`) or Shift+Tab (`true`) escapes
  /// focus on a multiline field. Return `true` to consume the key event.
  public var onTabEscape: ((Bool) -> Bool)?
  /// Optional paste interceptor invoked on Cmd/Ctrl+V and window-level paste
  /// events with `NativeAPI.Clipboard.shared`. Return `true` to consume the
  /// paste event, or `false` to let the native text input handle it.
  public var onPaste: ((Clipboard) -> Bool)?

  @Environment(\.theme) private var theme
  @Environment(\.inInputGroup) private var grouped
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @FocusState private var internalFocused: Bool
  @State private var isComposing = false
  @State private var lastAppliedFocusToken = 0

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
    maxRows: Int? = nil,
    lineHeight: CGFloat? = nil,
    leading: (any View)? = nil,
    trailing: (any View)? = nil,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    submitOnMetaReturn: Bool = false,
    tabEscapesFocus: Bool = true,
    focusToken: Int = 0,
    focused: FocusState<Bool>.Binding? = nil,
    onSubmit: (() -> Void)? = nil,
    onEscape: (() -> Void)? = nil,
    onTabEscape: ((Bool) -> Bool)? = nil,
    onPaste: ((Clipboard) -> Bool)? = nil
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
    self.maxRows = maxRows
    self.lineHeight = lineHeight
    self.leading = leading.map { AnyView($0) }
    self.trailing = trailing.map { AnyView($0) }
    self.borderless = borderless
    self.submitOnReturn = submitOnReturn
    self.submitOnMetaReturn = submitOnMetaReturn
    self.tabEscapesFocus = tabEscapesFocus
    self.focusToken = focusToken
    self.externalFocus = focused
    self.onSubmit = onSubmit
    self.onEscape = onEscape
    self.onTabEscape = onTabEscape
    self.onPaste = onPaste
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
    maxRows: Int? = nil,
    lineHeight: CGFloat? = nil,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    submitOnMetaReturn: Bool = false,
    tabEscapesFocus: Bool = true,
    focusToken: Int = 0,
    focused: FocusState<Bool>.Binding? = nil,
    onSubmit: (() -> Void)? = nil,
    onEscape: (() -> Void)? = nil,
    onTabEscape: ((Bool) -> Bool)? = nil,
    onPaste: ((Clipboard) -> Bool)? = nil,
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
      maxRows: maxRows,
      lineHeight: lineHeight,
      leading: Leading.self == EmptyView.self ? nil : leading(),
      trailing: Trailing.self == EmptyView.self ? nil : trailing(),
      borderless: borderless,
      submitOnReturn: submitOnReturn,
      submitOnMetaReturn: submitOnMetaReturn,
      tabEscapesFocus: tabEscapesFocus,
      focusToken: focusToken,
      focused: focused,
      onSubmit: onSubmit,
      onEscape: onEscape,
      onTabEscape: onTabEscape,
      onPaste: onPaste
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
    maxRows: Int? = nil,
    lineHeight: CGFloat? = nil,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    submitOnMetaReturn: Bool = false,
    tabEscapesFocus: Bool = true,
    focusToken: Int = 0,
    focused: FocusState<Bool>.Binding? = nil,
    onSubmit: (() -> Void)? = nil,
    onEscape: (() -> Void)? = nil,
    onTabEscape: ((Bool) -> Bool)? = nil,
    onPaste: ((Clipboard) -> Bool)? = nil,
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
      maxRows: maxRows,
      lineHeight: lineHeight,
      leading: Leading.self == EmptyView.self ? nil : leading(),
      trailing: nil,
      borderless: borderless,
      submitOnReturn: submitOnReturn,
      submitOnMetaReturn: submitOnMetaReturn,
      tabEscapesFocus: tabEscapesFocus,
      focusToken: focusToken,
      focused: focused,
      onSubmit: onSubmit,
      onEscape: onEscape,
      onTabEscape: onTabEscape,
      onPaste: onPaste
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
    maxRows: Int? = nil,
    lineHeight: CGFloat? = nil,
    borderless: Bool = false,
    submitOnReturn: Bool = false,
    submitOnMetaReturn: Bool = false,
    tabEscapesFocus: Bool = true,
    focusToken: Int = 0,
    focused: FocusState<Bool>.Binding? = nil,
    onSubmit: (() -> Void)? = nil,
    onEscape: (() -> Void)? = nil,
    onTabEscape: ((Bool) -> Bool)? = nil,
    onPaste: ((Clipboard) -> Bool)? = nil,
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
      maxRows: maxRows,
      lineHeight: lineHeight,
      leading: nil,
      trailing: Trailing.self == EmptyView.self ? nil : trailing(),
      borderless: borderless,
      submitOnReturn: submitOnReturn,
      submitOnMetaReturn: submitOnMetaReturn,
      tabEscapesFocus: tabEscapesFocus,
      focusToken: focusToken,
      focused: focused,
      onSubmit: onSubmit,
      onEscape: onEscape,
      onTabEscape: onTabEscape,
      onPaste: onPaste
    )
  }

  private var isFocused: Bool {
    externalFocus?.wrappedValue ?? internalFocused
  }

  private func setFocused(_ value: Bool) {
    if let externalFocus {
      externalFocus.wrappedValue = value
    } else {
      internalFocused = value
    }
  }

  private func applyFocusTokenIfNeeded(_ token: Int) {
    guard token != lastAppliedFocusToken else { return }
    lastAppliedFocusToken = token
    if enabled {
      setFocused(true)
    }
  }

  public var body: some View {
    let vars = theme.vars
    let metrics = vars.metrics(size.controlSize)
    let ramp = tintFor(state, tint)

    let glass = allowsGlass && enabled && state != .error && !borderless && !multiline
    let hintInk = enabled ? vars.colorContentMuted : vars.colorContentFaint
    let clampedRows = max(1, rows)
    let clampedMaxRows = maxRows.map { max(clampedRows, $0) }
    let showsHint = Self.showsPlaceholder(
      text: text,
      placeholder: placeholder,
      isComposing: isComposing
    )

    let editor = ZStack(alignment: multiline ? .topLeading : .leading) {
      // Keep the editor in the same slot while the placeholder appears
      // and disappears so native input and selection stay attached.
      Group {
        if secure && !multiline {
          SwiftUI.SecureField("", text: $text)
            .onSubmit { onSubmit?() }
        } else {
          textInputField(clampedRows: clampedRows, clampedMaxRows: clampedMaxRows)
        }
      }
      .textFieldStyle(.plain)
      .focused(externalFocus ?? $internalFocused)
      .disabled(!enabled)
      .frame(
        maxWidth: .infinity,
        maxHeight: (multiline || borderless) ? nil : .infinity,
        alignment: multiline ? .topLeading : .leading
      )
      if showsHint {
        Text(placeholder)
          .foregroundStyle(hintInk)
          .lineLimit(multiline ? clampedMaxRows : 1)
          .allowsHitTesting(false)
      }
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
            IconButton(label: "Clear", icon: .close, size: .small) {
              text = ""
              setFocused(true)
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
        let layout = Self.multilineMetrics(
          rows: rows,
          maxRows: maxRows,
          line: line,
          borderless: borderless,
          showCount: showCount,
          vars: vars
        )
        adorned
          .lineSpacing(layout.lineSpacing)
          .padding(.vertical, layout.halfLeading)
          .frame(maxWidth: .infinity, alignment: .topLeading)
          .padding(.bottom, showCount ? vars.captionSmall.lineHeight + vars.spacing1 : 0)
          .padding(.vertical, borderless ? 0 : vars.spacing25)
          .padding(.horizontal, borderless ? 0 : metrics.paddingInline)
          .frame(minHeight: layout.minHeight, maxHeight: layout.maxHeight, alignment: .topLeading)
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
          // Pin the vertical axis outside the clamped frame so flexible parents
          // (such as `FillHeightLayout` + `VStack`) let the box hug its content
          // between `minHeight` and `maxHeight` instead of stretching to `maxHeight`.
          .fixedSize(horizontal: false, vertical: autoGrow || layout.maxHeight != nil)
      } else {
        let singleHeight = Self.resolvedSingleLineHeight(
          explicit: lineHeight,
          typeStyle: typeStyle,
          borderless: borderless,
          controlHeight: metrics.size
        )
        adorned
          .lineLimit(1)
          .padding(.horizontal, borderless ? 0 : metrics.paddingInline)
          // Single-line controls take the shared control height, so a form can
          // mix them with buttons without the rows stepping. It wins over the
          // profile's block padding, which is what the stylesheet's `height`
          // does too.
          .frame(minHeight: borderless ? singleHeight : nil, alignment: .leading)
          .frame(height: borderless ? nil : singleHeight)
      }
    }
    // The whole box is the field's, as a textarea's is: a press anywhere in it
    // — below a multiline field's last line, in its padding — focuses the
    // text. Behind the text, so a press on the text itself places the caret.
    .background {
      Color.clear
        .contentShape(Rectangle())
        .onTapGesture { if enabled { setFocused(true) } }
    }
    .editorCommands(active: isFocused && enabled, composing: $isComposing) { command in
      handleEditorCommand(command)
    }
    .onAppear {
      if focusToken != 0 {
        applyFocusTokenIfNeeded(focusToken)
      }
    }
    .onChange(of: focusToken) { newToken in
      applyFocusTokenIfNeeded(newToken)
    }
    .onChange(of: isFocused) { nowFocused in
      if !nowFocused && isComposing {
        isComposing = false
      }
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
            focused: isFocused
          ),
          // A growing box takes the container corner; a single line takes the
          // field corner, one step above the buttons' in every drawn family.
          cornerRadius: multiline ? vars.radiusLarge : vars.radiusMedium,
          vars: vars, grouped: grouped, glass: glass
        )
      }
    }
    .preference(key: GroupFocus.self, value: grouped && isFocused)
  }

  @ViewBuilder
  private func textInputField(clampedRows: Int, clampedMaxRows: Int?) -> some View {
    if multiline {
      if let clampedMaxRows {
        SwiftUI.TextField("", text: $text, axis: .vertical)
          .lineLimit(clampedRows...clampedMaxRows)
      } else {
        SwiftUI.TextField("", text: $text, axis: .vertical)
      }
    } else {
      SwiftUI.TextField("", text: $text, axis: .horizontal)
        .onSubmit { onSubmit?() }
    }
  }

  internal func handleEditorCommand(
    _ command: EditorCommand,
    clipboard: Clipboard = .shared
  ) -> Bool {
    switch command {
    case .submit:
      guard multiline, submitOnReturn, let onSubmit else { return false }
      onSubmit()
      return true
    case .metaSubmit:
      guard submitOnMetaReturn, let onSubmit else { return false }
      onSubmit()
      return true
    case .cancel:
      guard let onEscape else { return false }
      onEscape()
      return true
    case .tab:
      guard multiline else { return false }
      if tabEscapesFocus {
        return onTabEscape?(false) ?? false
      }
      text.append("\t")
      return true
    case .backtab:
      guard multiline else { return false }
      if tabEscapesFocus {
        return onTabEscape?(true) ?? false
      }
      return false
    case .insertTab:
      // Let Option/Alt+Tab pass through to the text input system to insert a tab.
      return false
    case .paste:
      guard let onPaste else { return false }
      return onPaste(clipboard)
    case .erase, .up, .down, .copy, .selectAll:
      return false
    }
  }

  internal struct MultilineMetrics: Equatable {
    let minRows: Int
    let maxRows: Int?
    let lineHeight: CGFloat
    let lineSpacing: CGFloat
    let halfLeading: CGFloat
    let minHeight: CGFloat
    let maxHeight: CGFloat?
  }

  /// Placeholder hides immediately as soon as any text is entered or an IME
  /// preedit composition begins.
  internal static func showsPlaceholder(
    text: String,
    placeholder: String,
    isComposing: Bool
  ) -> Bool {
    text.isEmpty && !isComposing && !placeholder.isEmpty
  }

  internal static func resolvedLineHeight(
    explicit: CGFloat?,
    typeStyle: TypeStyle?,
    fallbackSize: CGFloat
  ) -> CGFloat {
    if let explicit, explicit.isFinite, explicit > 0 {
      return explicit
    }
    if let typeStyle, typeStyle.lineHeight.isFinite, typeStyle.lineHeight > 0 {
      return typeStyle.lineHeight
    }
    return fallbackSize * proseLeading
  }

  internal static func resolvedSingleLineHeight(
    explicit: CGFloat?,
    typeStyle: TypeStyle?,
    borderless: Bool,
    controlHeight: CGFloat
  ) -> CGFloat? {
    let customHeight: CGFloat?
    if let explicit, explicit.isFinite, explicit > 0 {
      customHeight = explicit
    } else if borderless, let typeStyle, typeStyle.lineHeight.isFinite, typeStyle.lineHeight > 0 {
      customHeight = typeStyle.lineHeight
    } else {
      customHeight = nil
    }
    if borderless {
      return customHeight
    }
    if let customHeight {
      return max(controlHeight, customHeight)
    }
    return controlHeight
  }

  internal static func multilineMetrics(
    rows: Int,
    maxRows: Int?,
    line: TypeStyle,
    borderless: Bool,
    showCount: Bool,
    vars: ThemeVariables
  ) -> MultilineMetrics {
    let minRows = max(1, rows)
    let clampedMaxRows = maxRows.map { max(minRows, $0) }
    let lineSpacing = max(0, line.lineHeight - line.naturalLineHeight)
    let halfLeading = lineSpacing / 2
    let countReserve = showCount ? vars.captionSmall.lineHeight + vars.spacing1 : 0
    let chromeVertical = borderless ? 0 : (vars.spacing25 * 2 + vars.strokeHairline * 2)

    let rawMinHeight = line.lineHeight * CGFloat(minRows) + chromeVertical + countReserve
    let minHeight = borderless ? rawMinHeight : max(vars.spacing20, rawMinHeight)
    let maxHeight = clampedMaxRows.map { ceiling in
      max(minHeight, line.lineHeight * CGFloat(ceiling) + chromeVertical + countReserve)
    }
    return MultilineMetrics(
      minRows: minRows,
      maxRows: clampedMaxRows,
      lineHeight: line.lineHeight,
      lineSpacing: lineSpacing,
      halfLeading: halfLeading,
      minHeight: minHeight,
      maxHeight: maxHeight
    )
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
    let resolvedHeight = Self.resolvedLineHeight(
      explicit: lineHeight,
      typeStyle: typeStyle,
      fallbackSize: face.size
    )
    return TypeStyle(
      family: face.family,
      size: face.size,
      weight: face.weight,
      lineHeight: resolvedHeight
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
  /// `placeholder`, in the muted placeholder ink.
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
    let glass = allowsGlass && enabled && state != .error

    return Pressable(
      action: { open.toggle() },
      enabled: enabled,
      cornerRadius: vars.radiusMedium
    ) { interaction in
      HStack(spacing: vars.spacing2) {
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
            Text(placeholder).foregroundStyle(enabled ? vars.colorContentMuted : vars.colorContentFaint)
          }
        }
        .lineLimit(1)
        .truncationMode(.tail)
        .frame(maxWidth: width == .fill && !accessory ? .infinity : nil, alignment: .leading)
        Icon(.chevronDown, size: vars.iconSmall)
          .foregroundStyle(vars.colorContentSubtle)
      }
      .font(FieldStyle.font(size: metrics.content.size, mono: false, vars: vars))
      .padding(.horizontal, metrics.paddingInline + (accessory ? vars.strokeHairline : 0))
      .frame(height: metrics.size)
      // The trigger of an open list is not idle, so it lifts while the list
      // is open as well as while it holds the focus.
      .fieldChrome(
        FieldStyle(
          vars: vars,
          tint: tintFor(state, tint),
          invalid: state == .error,
          enabled: enabled,
          focused: focused || open
        ),
        cornerRadius: vars.radiusMedium,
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
      tint: .neutral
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
        cornerRadius: vars.radiusMedium,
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

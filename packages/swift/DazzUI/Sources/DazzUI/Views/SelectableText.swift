import class NativeAPI.Clipboard
import SwiftUI

/// A read-only, selectable text view with customizable line height and
/// programmatic `selectAll` support across macOS, Windows, and Linux.
///
/// Users can drag-select arbitrary spans via native text selection, or callers
/// can increment `selectAllTrigger` (or press `⌘A` / `Ctrl+A` while focused) to
/// highlight the full string so an immediate `⌘C` / `Ctrl+C` writes it to
/// `NativeAPI.Clipboard.shared`.
public struct SelectableText: View {
  public var text: String
  /// Optional semantic or custom `TypeStyle`. Defaults to `theme.vars.bodySmall`.
  public var typeStyle: TypeStyle?
  /// Explicit line height in points. Overrides `lineHeightMultiple` and
  /// `typeStyle?.lineHeight` when positive and finite, vertically centering
  /// each line within its line box.
  public var lineHeight: CGFloat?
  /// Optional line-height multiple (e.g. `1.5`), applied to the resolved font
  /// size whenever `lineHeight` is `nil`.
  public var lineHeightMultiple: CGFloat?
  /// Optional foreground ink. Defaults to `theme.vars.colorContent`.
  public var color: Color?
  /// Uses the theme's monospaced code font face when `true`.
  public var mono: Bool
  /// Multiline alignment for wrapped prose.
  public var alignment: TextAlignment
  /// Optional maximum number of lines (`nil` allows unlimited wrapping).
  public var lineLimit: Int?
  /// Changing this token programmatically focuses the text and selects all of
  /// its content (ignored when `text` is empty).
  public var selectAllTrigger: Int
  /// Invoked whenever programmatic or keyboard select-all activates.
  public var onSelectAll: ((String) -> Void)?

  @Environment(\.theme) private var theme
  @FocusState private var isFocused: Bool
  @State private var isAllSelected = false
  @State private var lastSelectAllTrigger = 0

  public init(
    _ text: String,
    typeStyle: TypeStyle? = nil,
    lineHeight: CGFloat? = nil,
    lineHeightMultiple: CGFloat? = nil,
    color: Color? = nil,
    mono: Bool = false,
    alignment: TextAlignment = .leading,
    lineLimit: Int? = nil,
    selectAllTrigger: Int = 0,
    onSelectAll: ((String) -> Void)? = nil
  ) {
    self.text = text
    self.typeStyle = typeStyle
    self.lineHeight = lineHeight
    self.lineHeightMultiple = lineHeightMultiple
    self.color = color
    self.mono = mono
    self.alignment = alignment
    self.lineLimit = lineLimit
    self.selectAllTrigger = selectAllTrigger
    self.onSelectAll = onSelectAll
  }

  public var body: some View {
    let vars = theme.vars
    let baseStyle = typeStyle ?? vars.bodySmall
    let metrics = Self.resolvedLineMetrics(
      explicit: lineHeight,
      multiple: lineHeightMultiple,
      typeStyle: baseStyle
    )
    let resolvedFont: Font =
      mono
      ? vars.codeFont(size: baseStyle.size, weight: baseStyle.weight)
      : baseStyle.resolvedFont(weight: baseStyle.weight)

    Text(verbatim: text)
      .font(resolvedFont)
      .foregroundStyle(color ?? vars.colorContent)
      .multilineTextAlignment(alignment)
      .lineLimit(lineLimit)
      .lineSpacing(metrics.lineSpacing)
      .padding(.vertical, metrics.halfLeading)
      .textSelection(.enabled)
      .background(
        isAllSelected ? vars.selection : Color.clear,
        in: RoundedRectangle(cornerRadius: vars.radiusTiny, style: .circular)
      )
      .frame(maxWidth: .infinity, alignment: frameAlignment)
      .contentShape(Rectangle())
      .simultaneousGesture(
        TapGesture().onEnded {
          if isAllSelected {
            isAllSelected = false
          }
        }
      )
      .focusable()
      .focused($isFocused)
      .focusRing(
        visible: isFocused && !isAllSelected,
        color: vars.focusRing,
        cornerRadius: vars.radiusTiny,
        width: vars.focusWidth
      )
      .editorCommands(active: isFocused || isAllSelected) { command in
        handleEditorCommand(command, isAllSelected: &isAllSelected) { value in
          _ = Clipboard.shared.writeText(value)
        }
      }
      .accessibilityAddTraits(isAllSelected ? [.isStaticText, .isSelected] : [.isStaticText])
      .onAppear {
        if selectAllTrigger != 0 {
          applySelectAllTriggerIfNeeded(selectAllTrigger)
        }
      }
      .onChange(of: selectAllTrigger) { newTrigger in
        applySelectAllTriggerIfNeeded(newTrigger)
      }
      .onChange(of: text) { newText in
        if newText.isEmpty && isAllSelected {
          isAllSelected = false
        }
      }
      .onChange(of: isFocused) { focused in
        if !focused && isAllSelected {
          isAllSelected = false
        }
      }
  }

  private var frameAlignment: Alignment {
    switch alignment {
    case .leading: return .leading
    case .center: return .center
    case .trailing: return .trailing
    }
  }

  private func applySelectAllTriggerIfNeeded(_ trigger: Int) {
    let activated = Self.handleSelectAllTrigger(
      currentTrigger: trigger,
      lastAppliedTrigger: &lastSelectAllTrigger,
      text: text
    )
    if activated {
      isFocused = true
      isAllSelected = true
      onSelectAll?(text)
    } else if text.isEmpty {
      isAllSelected = false
    }
  }

  internal struct LineMetrics: Equatable {
    let lineHeight: CGFloat
    let lineSpacing: CGFloat
    let halfLeading: CGFloat
  }

  internal static func resolvedLineHeight(
    explicit: CGFloat?,
    multiple: CGFloat?,
    typeStyle: TypeStyle
  ) -> CGFloat {
    if let explicit, explicit.isFinite, explicit > 0 {
      return explicit
    }
    if let multiple, multiple.isFinite, multiple > 0 {
      return typeStyle.size * multiple
    }
    if typeStyle.lineHeight.isFinite, typeStyle.lineHeight > 0 {
      return typeStyle.lineHeight
    }
    return typeStyle.size * 1.5
  }

  internal static func resolvedLineMetrics(
    explicit: CGFloat?,
    multiple: CGFloat?,
    typeStyle: TypeStyle
  ) -> LineMetrics {
    let targetHeight = resolvedLineHeight(
      explicit: explicit,
      multiple: multiple,
      typeStyle: typeStyle
    )
    let spacing = max(0, targetHeight - typeStyle.naturalLineHeight)
    return LineMetrics(
      lineHeight: targetHeight,
      lineSpacing: spacing,
      halfLeading: spacing / 2
    )
  }

  internal static func handleSelectAllTrigger(
    currentTrigger: Int,
    lastAppliedTrigger: inout Int,
    text: String
  ) -> Bool {
    guard currentTrigger != lastAppliedTrigger else { return false }
    lastAppliedTrigger = currentTrigger
    return !text.isEmpty
  }

  internal func handleEditorCommand(
    _ command: EditorCommand,
    isAllSelected: inout Bool,
    copyText: (String) -> Void
  ) -> Bool {
    switch command {
    case .selectAll:
      guard !text.isEmpty else { return false }
      isAllSelected = true
      onSelectAll?(text)
      return true
    case .copy:
      guard isAllSelected, !text.isEmpty else { return false }
      copyText(text)
      return true
    case .cancel:
      guard isAllSelected else { return false }
      isAllSelected = false
      return true
    default:
      return false
    }
  }
}

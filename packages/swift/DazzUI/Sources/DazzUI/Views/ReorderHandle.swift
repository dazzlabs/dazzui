import SwiftUI

// MARK: - Pure Reorder Helpers

/// Pure index and drag-step utilities shared by ``ReorderHandle`` and
/// ``ReorderableList``.
public enum ReorderList {
  /// Moves the item at `sourceIndex` to `destinationIndex` (clamped to valid
  /// bounds). Returns `true` when the array order changed.
  @discardableResult
  public static func move<T>(
    _ items: inout [T],
    from sourceIndex: Int,
    to destinationIndex: Int
  ) -> Bool {
    guard items.indices.contains(sourceIndex) else { return false }
    let clamped = min(max(destinationIndex, 0), items.count - 1)
    guard clamped != sourceIndex else { return false }
    let element = items.remove(at: sourceIndex)
    items.insert(element, at: clamped)
    return true
  }

  /// Shifts the item at `index` by `delta` (`-1` up, `+1` down), clamped to
  /// array bounds. Returns the new index when the item moved, or `nil` when
  /// the move was a no-op.
  @discardableResult
  public static func move<T>(
    _ items: inout [T],
    at index: Int,
    by delta: Int
  ) -> Int? {
    guard delta != 0, items.indices.contains(index) else { return nil }
    let target = min(max(index + delta, 0), items.count - 1)
    guard move(&items, from: index, to: target) else { return nil }
    return target
  }

  /// Shifts the identifiable item matching `id` by `delta` (`-1` up, `+1`
  /// down). Returns the new index when the item moved, or `nil` otherwise.
  @discardableResult
  public static func move<T: Identifiable>(
    _ items: inout [T],
    id: T.ID,
    by delta: Int
  ) -> Int? {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return nil }
    return move(&items, at: index, by: delta)
  }

  /// Converts a vertical pointer drag translation (in points) into a whole
  /// number of row steps, crossing each slot boundary at `thresholdRatio` of
  /// `rowHeight` (default `0.5`).
  public static func dragStepOffset(
    translation: CGFloat,
    rowHeight: CGFloat,
    thresholdRatio: CGFloat = 0.5
  ) -> Int {
    guard translation.isFinite, rowHeight.isFinite, rowHeight > 0 else { return 0 }
    let ratio = thresholdRatio.isFinite ? min(max(thresholdRatio, 0.05), 0.95) : 0.5
    let magnitude = abs(translation)
    let threshold = rowHeight * ratio
    guard magnitude >= threshold else { return 0 }
    let steps = Int(((magnitude - threshold) / rowHeight).rounded(.down)) + 1
    return translation < 0 ? -steps : steps
  }

  /// Computes the visual offset of a dragged row after `committedSteps` slots
  /// have already been applied to the underlying list.
  public static func residualDragOffset(
    translation: CGFloat,
    committedSteps: Int,
    rowHeight: CGFloat
  ) -> CGFloat {
    guard translation.isFinite, rowHeight.isFinite, rowHeight > 0 else { return 0 }
    return translation - CGFloat(committedSteps) * rowHeight
  }
}

// MARK: - ReorderHandle

/// A keyboard-accessible and pointer-draggable grip for reordering rows in a
/// vertical list.
///
/// - Keyboard: focus with Tab or click, then press `↑` or `↓` to step the row
///   up or down one slot at a time. Pass a parent-owned `focusedID` binding so
///   keyboard focus stays attached to the moving row across steps.
/// - Pointer: drag vertically on the handle; live incremental moves are
///   emitted through `onMove` in global pointer coordinates without requiring
///   platform-specific drag-and-drop APIs.
/// - Accessibility: exposes adjustable increment/decrement and explicit Move Up
///   / Move Down actions.
public struct ReorderHandle<ID: Hashable>: SwiftUI.View {
  /// Stable row identifier used when binding to a parent-owned `focusedID`.
  public var id: ID
  /// Accessible name describing the row and its reorder affordance.
  public var label: String
  /// Optional parent-owned focus binding keyed by row ID so focus follows the
  /// row across repeated `↑` / `↓` steps.
  public var focusedID: FocusState<ID?>.Binding?
  /// Size of the grip glyph in points.
  public var iconSize: CGFloat
  /// Approximate vertical pitch of a row in points, used to translate pointer
  /// drag distances into live step moves.
  public var rowHeight: CGFloat
  /// Accessible name for the Move Up custom action.
  public var moveUpLabel: String
  /// Accessible name for the Move Down custom action.
  public var moveDownLabel: String
  /// Invoked when a pointer drag starts on the handle.
  public var onDragStart: (() -> Void)?
  /// Invoked continuously during a pointer drag with the residual visual
  /// vertical offset (in points) relative to the row's current slot.
  public var onDragChanged: ((CGFloat) -> Void)?
  /// Invoked when a pointer drag ends or cancels.
  public var onDragEnd: (() -> Void)?
  /// Invoked with `-1` to move up one slot or `+1` to move down one slot (or
  /// multi-step delta on fast drags).
  public var onMove: (Int) -> Void

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @FocusState private var localFocused: Bool
  @State private var hovered = false
  @State private var dragging = false
  @State private var committedDragSteps = 0

  public init(
    id: ID,
    label: String,
    focusedID: FocusState<ID?>.Binding? = nil,
    iconSize: CGFloat = 16,
    rowHeight: CGFloat = 36,
    moveUpLabel: String = "Move up",
    moveDownLabel: String = "Move down",
    onDragStart: (() -> Void)? = nil,
    onDragChanged: ((CGFloat) -> Void)? = nil,
    onDragEnd: (() -> Void)? = nil,
    onMove: @escaping (Int) -> Void
  ) {
    self.id = id
    self.label = label
    self.focusedID = focusedID
    self.iconSize = iconSize
    self.rowHeight = rowHeight
    self.moveUpLabel = moveUpLabel
    self.moveDownLabel = moveDownLabel
    self.onDragStart = onDragStart
    self.onDragChanged = onDragChanged
    self.onDragEnd = onDragEnd
    self.onMove = onMove
  }

  private var isFocused: Bool {
    if let focusedID {
      return focusedID.wrappedValue == id
    }
    return localFocused
  }

  private func requestFocus() {
    if let focusedID {
      focusedID.wrappedValue = id
    } else {
      localFocused = true
    }
  }

  private func clearFocus() {
    if let focusedID {
      if focusedID.wrappedValue == id {
        focusedID.wrappedValue = nil
      }
    } else if localFocused {
      localFocused = false
    }
  }

  public var body: some SwiftUI.View {
    let vars = theme.vars
    let boxSize = max(20, iconSize + 4)
    let ringWidth = accessibilityPreferences.increaseContrast
      ? max(vars.focusWidth, 2.5)
      : vars.focusWidth

    Icon(.dotsSixVertical, size: iconSize)
      .foregroundStyle(
        (isFocused || hovered || dragging) ? vars.colorContent : vars.colorContentMuted
      )
      .frame(width: boxSize, height: boxSize)
      .contentShape(Rectangle())
      .onHover { hovered = $0 }
      .gesture(dragGesture)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(label)
      .accessibilityAdjustableAction { direction in
        switch direction {
        case .increment:
          onMove(-1)
        case .decrement:
          onMove(1)
        @unknown default:
          break
        }
      }
      .accessibilityAction(named: moveUpLabel) {
        onMove(-1)
      }
      .accessibilityAction(named: moveDownLabel) {
        onMove(1)
      }
      .modifier(
        ReorderHandleKeyboardModifier(
          focused: focusedID == nil ? $localFocused : nil,
          focusedID: focusedID,
          itemID: id,
          isFocused: isFocused,
          cornerRadius: vars.radiusSmall,
          color: vars.focusRing,
          width: ringWidth,
          onFocus: requestFocus,
          onStep: onMove
        )
      )
      .onDisappear {
        if dragging {
          dragging = false
          committedDragSteps = 0
          onDragChanged?(0)
          onDragEnd?()
        }
      }
  }

  private var dragGesture: some Gesture {
    DragGesture(minimumDistance: 4, coordinateSpace: .global)
      .onChanged { value in
        if !dragging {
          dragging = true
          committedDragSteps = 0
          clearFocus()
          onDragStart?()
        }
        let targetSteps = ReorderList.dragStepOffset(
          translation: value.translation.height,
          rowHeight: rowHeight
        )
        let delta = targetSteps - committedDragSteps
        if delta != 0 {
          committedDragSteps = targetSteps
          onMove(delta)
        }
        let residual = ReorderList.residualDragOffset(
          translation: value.translation.height,
          committedSteps: committedDragSteps,
          rowHeight: rowHeight
        )
        onDragChanged?(residual)
      }
      .onEnded { _ in
        if dragging {
          dragging = false
          committedDragSteps = 0
          onDragChanged?(0)
          onDragEnd?()
        }
      }
  }
}

public extension ReorderHandle where ID == Int {
  /// Convenience initializer for handles that manage their own local focus
  /// state without a parent-owned `focusedID` binding.
  init(
    label: String = "Reorder",
    iconSize: CGFloat = 16,
    rowHeight: CGFloat = 36,
    moveUpLabel: String = "Move up",
    moveDownLabel: String = "Move down",
    onDragStart: (() -> Void)? = nil,
    onDragChanged: ((CGFloat) -> Void)? = nil,
    onDragEnd: (() -> Void)? = nil,
    onMove: @escaping (Int) -> Void
  ) {
    self.init(
      id: 0,
      label: label,
      focusedID: nil,
      iconSize: iconSize,
      rowHeight: rowHeight,
      moveUpLabel: moveUpLabel,
      moveDownLabel: moveDownLabel,
      onDragStart: onDragStart,
      onDragChanged: onDragChanged,
      onDragEnd: onDragEnd,
      onMove: onMove
    )
  }
}

private struct ReorderHandleKeyboardModifier<ID: Hashable>: ViewModifier {
  var focused: FocusState<Bool>.Binding?
  var focusedID: FocusState<ID?>.Binding?
  let itemID: ID
  let isFocused: Bool
  let cornerRadius: CGFloat
  let color: Color
  let width: CGFloat
  let onFocus: () -> Void
  let onStep: (Int) -> Void

  @ViewBuilder
  private func bindFocus<V: SwiftUI.View>(_ view: V) -> some SwiftUI.View {
    if let focusedID {
      view.focused(focusedID, equals: itemID)
    } else if let focused {
      view.focused(focused)
    } else {
      view
    }
  }

  @ViewBuilder
  func body(content: Content) -> some SwiftUI.View {
    #if os(macOS)
      if #available(macOS 14.0, *) {
        bindFocus(
          content
            .simultaneousGesture(TapGesture().onEnded(onFocus))
            .focusable(interactions: .edit)
        )
        .onKeyPress(keys: [.upArrow, .downArrow], phases: [.down, .repeat]) { press in
          switch press.key {
          case .upArrow:
            onStep(-1)
            return .handled
          case .downArrow:
            onStep(1)
            return .handled
          default:
            return .ignored
          }
        }
        .focusEffectDisabled()
        .focusRing(
          visible: isFocused,
          color: color,
          cornerRadius: cornerRadius,
          width: width
        )
      } else {
        bindFocus(
          content
            .simultaneousGesture(TapGesture().onEnded(onFocus))
            .focusable()
        )
        .onMoveCommand { direction in
          switch direction {
          case .up: onStep(-1)
          case .down: onStep(1)
          default: break
          }
        }
      }
    #else
      bindFocus(
        content
          .simultaneousGesture(TapGesture().onEnded(onFocus))
          .focusable()
      )
      .onMoveCommand { direction in
        switch direction {
        case .up: onStep(-1)
        case .down: onStep(1)
        default: break
        }
      }
      .focusRing(
        visible: isFocused,
        color: color,
        cornerRadius: cornerRadius,
        width: width
      )
    #endif
  }
}

// MARK: - ReorderableList

/// Context supplied to each row inside ``ReorderableList``.
public struct ReorderRowContext<ID: Hashable> {
  public let id: ID
  public let index: Int
  public let count: Int
  public let isDragging: Bool
  public let dragOffset: CGFloat
  public let focusedID: FocusState<ID?>.Binding
  public let rowHeight: CGFloat
  public let onDragStart: () -> Void
  public let onDragChanged: (CGFloat) -> Void
  public let onDragEnd: () -> Void
  public let move: (Int) -> Void

  public var canMoveUp: Bool { index > 0 }
  public var canMoveDown: Bool { index + 1 < count }

  /// Builds a ``ReorderHandle`` already wired to this row's focus, drag, and
  /// keyboard reorder state.
  public func handle(
    label: String,
    iconSize: CGFloat = 16,
    moveUpLabel: String = "Move up",
    moveDownLabel: String = "Move down"
  ) -> ReorderHandle<ID> {
    ReorderHandle(
      id: id,
      label: label,
      focusedID: focusedID,
      iconSize: iconSize,
      rowHeight: rowHeight,
      moveUpLabel: moveUpLabel,
      moveDownLabel: moveDownLabel,
      onDragStart: onDragStart,
      onDragChanged: onDragChanged,
      onDragEnd: onDragEnd,
      onMove: move
    )
  }
}

/// Vertical stack container that coordinates focus retention, live drag
/// elevation/offsets, and keyboard `↑`/`↓` reordering for a list of
/// `Identifiable` items.
public struct ReorderableList<Element: Identifiable, RowContent: SwiftUI.View>: SwiftUI.View {
  @Binding public var items: [Element]
  public var spacing: CGFloat
  public var rowHeight: CGFloat
  public var onReorder: ((_ from: Int, _ to: Int) -> Void)?
  @ViewBuilder public var rowContent: (Element, ReorderRowContext<Element.ID>) -> RowContent

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
  @FocusState private var focusedID: Element.ID?
  @State private var draggingID: Element.ID?
  @State private var dragOffset: CGFloat = 0

  public init(
    items: Binding<[Element]>,
    spacing: CGFloat = 0,
    rowHeight: CGFloat = 36,
    onReorder: ((_ from: Int, _ to: Int) -> Void)? = nil,
    @ViewBuilder rowContent: @escaping (Element, ReorderRowContext<Element.ID>) -> RowContent
  ) {
    self._items = items
    self.spacing = spacing
    self.rowHeight = rowHeight
    self.onReorder = onReorder
    self.rowContent = rowContent
  }

  private var reduceMotion: Bool {
    accessibilityPreferences.reduceMotion || systemReduceMotion
  }

  public var body: some SwiftUI.View {
    let total = items.count
    let pitch = rowHeight + spacing

    VStack(alignment: .leading, spacing: spacing) {
      ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
        let isDragging = draggingID == item.id
        let context = ReorderRowContext<Element.ID>(
          id: item.id,
          index: index,
          count: total,
          isDragging: isDragging,
          dragOffset: isDragging ? dragOffset : 0,
          focusedID: $focusedID,
          rowHeight: pitch,
          onDragStart: {
            draggingID = item.id
            dragOffset = 0
          },
          onDragChanged: { offset in
            if draggingID == item.id {
              dragOffset = offset
            }
          },
          onDragEnd: {
            if draggingID == item.id {
              draggingID = nil
              dragOffset = 0
            }
          },
          move: { delta in
            moveItem(id: item.id, by: delta)
          }
        )

        rowContent(item, context)
          .offset(y: isDragging ? dragOffset : 0)
          .zIndex(isDragging ? 1 : 0)
      }
    }
    .animation(reduceMotion ? nil : theme.vars.motion, value: items.map(\.id))
  }

  private func moveItem(id: Element.ID, by delta: Int) {
    guard let fromIndex = items.firstIndex(where: { $0.id == id }) else { return }
    let perform = {
      if let toIndex = ReorderList.move(&items, at: fromIndex, by: delta) {
        onReorder?(fromIndex, toIndex)
      }
    }
    if reduceMotion {
      perform()
    } else {
      withAnimation(theme.vars.motion) {
        perform()
      }
    }
  }
}

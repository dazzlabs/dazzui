import SwiftUI
import FluentIcons

/// Date segments use the same local Gregorian calendar as the popup.
public struct DatePicker: View {
  @Binding private var value: Date
  private let enabled: Bool
  private let hasEvent: ((Date) -> Bool)?
  @State private var open = false
  @Environment(\.theme) private var theme

  public init(value: Binding<Date>, enabled: Bool = true, hasEvent: ((Date) -> Bool)? = nil) {
    _value = value
    self.enabled = enabled
    self.hasEvent = hasEvent
  }

  public var body: some View {
    let calendar = Foundation.Calendar(identifier: .gregorian)
    let year = calendar.component(.year, from: value)
    let month = calendar.component(.month, from: value)
    let day = calendar.component(.day, from: value)
    SegmentBox(enabled: enabled) {
      DateSegment("Year", year, 1000...9999) { set($0, month, day) }
      Text("/")
      DateSegment("Month", month, 1...12) { set(year, $0, day) }
      Text("/")
      DateSegment("Day", day, 1...(calendar.range(of: .day, in: .month, for: value)?.count ?? 31)) {
        set(year, month, $0)
      }
      IconButton(label: "Choose date", icon: .calendar16Regular, size: .small, enabled: enabled) {
        open.toggle()
      }
      .preference(key: PickerActivity.self, value: open)
      .floatingPanel(isPresented: $open, align: .end, gap: theme.vars.spacing1, modal: false) {
        PopoverPanel {
          Calendar(selection: Binding(get: { value }, set: { next in
            guard let next else { return }
            set(calendar.component(.year, from: next), calendar.component(.month, from: next),
                calendar.component(.day, from: next))
            open = false
          }), hasEvent: hasEvent)
        }
      }
    }
    .onChange(of: enabled) { if !$0 { open = false } }
  }

  private func set(_ year: Int, _ month: Int, _ day: Int) {
    let calendar = Foundation.Calendar(identifier: .gregorian)
    var date = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: value)
    date.year = year
    date.month = month
    date.day = 1
    guard let start = calendar.date(from: date),
          let count = calendar.range(of: .day, in: .month, for: start)?.count else { return }
    date.day = min(day, count)
    if let result = calendar.date(from: date) { value = result }
  }
}

public struct TimePicker: View {
  @Binding private var value: Date
  private let seconds: Bool
  private let hour12: Bool
  private let choices: [Int]
  private let enabled: Bool

  public init(value: Binding<Date>, seconds: Bool = false, hour12: Bool = false,
              choices: [Int] = [], enabled: Bool = true) {
    _value = value
    self.seconds = seconds
    self.hour12 = hour12
    self.enabled = enabled
    var seen = Set<Int>()
    self.choices = choices.filter { (0..<1440).contains($0) && seen.insert($0).inserted }
  }

  private func display(_ hour: Int) -> Int { hour12 ? (hour + 11) % 12 + 1 : hour }
  private func period(_ hour: Int) -> String { hour >= 12 ? "PM" : "AM" }

  public var body: some View {
    let calendar = Foundation.Calendar(identifier: .gregorian)
    let hour = calendar.component(.hour, from: value)
    let minute = calendar.component(.minute, from: value)
    let second = calendar.component(.second, from: value)
    SegmentBox(enabled: enabled) {
      DateSegment("Hours", display(hour), hour12 ? 1...12 : 0...23) {
        set(hour12 ? $0 % 12 + (hour >= 12 ? 12 : 0) : $0, minute, second)
      }
      Text(":")
      DateSegment("Minutes", minute, 0...59) { set(hour, $0, second) }
      if seconds {
        Text(":")
        DateSegment("Seconds", second, 0...59) { set(hour, minute, $0) }
      }
      if hour12 {
        SwiftUI.Button(period(hour)) { set((hour + 12) % 24, minute, second) }
          .buttonStyle(.plain)
      }
      if !choices.isEmpty {
        Menu(items: choices.map { total in
          let h = total / 60, m = total % 60
          let label = String(format: "%02d:%02d", display(h), m) + (hour12 ? " " + period(h) : "")
          return MenuItem(label, checked: h == hour && m == minute, onSelect: { set(h, m, 0) })
        }) { trigger in
          IconButton(label: "Choose time", icon: .chevronDown12Regular, size: .small,
                     enabled: enabled, action: trigger.toggle)
            .preference(key: PickerActivity.self, value: trigger.open)
        }
      }
    }
  }

  private func set(_ h: Int, _ m: Int, _ s: Int) {
    let calendar = Foundation.Calendar(identifier: .gregorian)
    if let next = calendar.date(bySettingHour: h, minute: m, second: s, of: value) {
      value = next
    }
  }
}

// AppKit segment editors and the popup own focus independently of the row.
private struct PickerActivity: PreferenceKey {
  static let defaultValue = false
  static func reduce(value: inout Bool, nextValue: () -> Bool) {
    value = nextValue() || value
  }
}

private struct SegmentBox<Content: View>: View {
  let enabled: Bool
  @ViewBuilder var content: () -> Content
  @Environment(\.theme) private var theme
  @Environment(\.allowsFieldGlass) private var allowsGlass
  @FocusState private var focused: Bool
  @State private var active = false

  var body: some View {
    let vars = theme.vars
    let metrics = vars.metrics(.medium)
    let glass = allowsGlass && enabled
    HStack(spacing: 0, content: content)
      .font(FieldStyle.font(size: metrics.content.size, mono: false, vars: vars).monospacedDigit())
      .focused($focused)
      .padding(.horizontal, max(0, metrics.paddingInline - vars.spacing1))
      .frame(height: metrics.size)
      .onPreferenceChange(PickerActivity.self) { active = $0 }
      .fieldChrome(
        FieldStyle(
          vars: vars, tint: .primary, invalid: false, enabled: enabled,
          focused: focused || (glass && active)
        ),
        cornerRadius: vars.controlFieldRadius, vars: vars, glass: glass
      )
      .fixedSize()
      .disabled(!enabled)
  }
}

private struct DateSegment: View {
  let label: String
  let number: Int
  let range: ClosedRange<Int>
  let change: (Int) -> Void
  @Environment(\.theme) private var theme
  @State private var draft: String?
  @FocusState private var focused: Bool

  init(_ label: String, _ number: Int, _ range: ClosedRange<Int>, change: @escaping (Int) -> Void) {
    self.label = label
    self.number = number
    self.range = range
    self.change = change
  }

  var body: some View {
    let digits = String(range.upperBound).count
    Text(String(repeating: "0", count: digits)).padding(.horizontal, theme.vars.spacing1).hidden().overlay {
      #if os(macOS)
      SegmentEditor(label: label, number: number, range: range, change: change, step: step,
                    size: theme.vars.metrics(.medium).content.size, focused: $focused)
        .overlay {
          if focused { RoundedRectangle(cornerRadius: theme.vars.radiusTiny).stroke(theme.vars.focusRing) }
        }
      #else
      SwiftUI.TextField("", text: Binding(get: {
        draft ?? String(format: "%0*d", digits, number)
      }, set: { text in
        guard text.count <= digits && text.allSatisfy(\.isNumber) else { return }
        draft = text
        if text.count == digits { commit() }
      }))
      .textFieldStyle(.plain)
      .multilineTextAlignment(.center)
      .focused($focused)
      .accessibilityLabel(label)
      .onSubmit { commit() }
      .onChange(of: focused) { if !$0 { commit() } }
      #endif
    }
    .preference(key: PickerActivity.self, value: focused)
    .accessibilityAdjustableAction { step($0 == .increment ? 1 : -1) }
  }

  private func commit() {
    if let draft, let value = Int(draft), range.contains(value) { change(value) }
    draft = nil
  }

  private func step(_ delta: Int) {
    let next = (draft.flatMap(Int.init) ?? number) + delta
    change(next > range.upperBound ? range.lowerBound : next < range.lowerBound ? range.upperBound : next)
    draft = nil
  }
}

#if os(macOS)
/// The native text editor consumes the arrow keys before onMoveCommand.
/// Handle editing commands in the field delegate, after input composition.
private struct SegmentEditor: NSViewRepresentable {
  let label: String
  let number: Int
  let range: ClosedRange<Int>
  let change: (Int) -> Void
  let step: (Int) -> Void
  let size: CGFloat
  let focused: FocusState<Bool>.Binding
  @Environment(\.isEnabled) private var enabled
  @Environment(\.theme) private var theme

  var display: String { String(format: "%0*d", String(range.upperBound).count, number) }
  func makeCoordinator() -> Coordinator { Coordinator(self) }

  func makeNSView(context: Context) -> NSTextField {
    let field = NSTextField()
    field.isBordered = false
    field.drawsBackground = false
    field.focusRingType = .none
    field.alignment = .center
    field.usesSingleLineMode = true
    field.cell?.wraps = false
    field.cell?.isScrollable = true
    field.delegate = context.coordinator
    field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return field
  }

  func updateNSView(_ field: NSTextField, context: Context) {
    let changed = context.coordinator.owner.number != number
    context.coordinator.owner = self
    field.font = .monospacedDigitSystemFont(ofSize: size, weight: .regular)
    field.textColor = NSColor(enabled ? theme.vars.colorContent : theme.vars.colorContentFaint)
    field.isEnabled = enabled
    field.setAccessibilityLabel(label)
    if changed || field.currentEditor() == nil { field.stringValue = display }
  }

  final class Coordinator: NSObject, NSTextFieldDelegate {
    var owner: SegmentEditor
    init(_ owner: SegmentEditor) { self.owner = owner }

    func controlTextDidBeginEditing(_ notification: Notification) {
      owner.focused.wrappedValue = true
    }
    func controlTextDidChange(_ notification: Notification) {
      guard let field = notification.object as? NSTextField,
            field.stringValue.count >= String(owner.range.upperBound).count else { return }
      commit(field)
      field.selectText(nil)
    }
    func controlTextDidEndEditing(_ notification: Notification) {
      owner.focused.wrappedValue = false
      if let field = notification.object as? NSTextField { commit(field) }
    }
    func commit(_ field: NSTextField) {
      if let number = Int(field.stringValue), owner.range.contains(number) {
        owner.change(number)
        field.stringValue = String(format: "%0*d", String(owner.range.upperBound).count, number)
      } else {
        field.stringValue = owner.display
      }
    }
    func control(_ control: NSControl, textView: NSTextView, doCommandBy command: Selector) -> Bool {
      guard !textView.hasMarkedText() else { return false }
      switch command {
      case #selector(NSResponder.moveUp(_:)): owner.step(1)
      case #selector(NSResponder.moveDown(_:)): owner.step(-1)
      case #selector(NSResponder.cancelOperation(_:)): control.stringValue = owner.display
      default: return false
      }
      textView.selectAll(nil)
      return true
    }
  }
}
#endif

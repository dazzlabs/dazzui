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
          let time = twoDigits(display(h)) + ":" + twoDigits(m)
          let label = time + (hour12 ? " " + period(h) : "")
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

// Segment editors and the popup own focus independently of the row.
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
        cornerRadius: vars.radiusMedium, vars: vars, glass: glass
      )
      .fixedSize()
      .disabled(!enabled)
  }
}

private func twoDigits(_ value: Int) -> String {
  (value < 10 ? "0" : "") + String(value)
}

/// A full segment starts a new value at the inserted digits, regardless of caret position.
func dateSegmentDraft(_ input: String, replacing display: String, digits: Int) -> String? {
  guard input.allSatisfy(\.isNumber), input.count <= digits * 2 else { return nil }
  if input.count <= digits { return input }
  let inserted = input.difference(from: display).insertions.compactMap { change -> Character? in
    if case .insert(_, let digit, _) = change { return digit }
    return nil
  }
  return inserted.count <= digits ? String(inserted) : nil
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
    let display = draft ?? String(repeating: "0", count: max(0, digits - String(number).count)) + String(number)
    Text(String(repeating: "0", count: digits)).padding(.horizontal, theme.vars.spacing1).hidden().overlay {
      SwiftUI.TextField("", text: Binding(get: { display }, set: { input in
        guard let text = dateSegmentDraft(input, replacing: display, digits: digits) else { return }
        draft = text
        if text.count == digits { commit() }
      }))
      .textFieldStyle(.plain)
      .multilineTextAlignment(.center)
      .focused($focused)
      .accessibilityLabel(label)
      .onSubmit { commit() }
      .onChange(of: focused) { if !$0 { commit() } }
      .editorCommands(active: focused) { command in
        switch command {
        case .up: step(1)
        case .down: step(-1)
        case .cancel: draft = nil
        default: return false
        }
        return true
      }
      .overlay {
        if focused {
          RoundedRectangle(cornerRadius: theme.vars.radiusTiny)
            .stroke(theme.vars.focusRing).allowsHitTesting(false)
        }
      }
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

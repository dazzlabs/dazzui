#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension MobileDatePicker: SwiftUI.View {
  public var body: some SwiftUI.View {
    MobileDatePickerBody(label: label, isoDate: $isoDate, compact: compact)
  }
}

private struct MobileDatePickerBody: SwiftUI.View {
  let label: String
  @SwiftUI.Binding var isoDate: String
  let compact: Bool
  @Environment(\.isEnabled) private var isEnabled

  var body: some SwiftUI.View {
    let binding = SwiftUI.Binding<Date>(
      get: { isoDateToLocalDate(isoDate) },
      set: { date in
        let next = localDateToISODate(date)
        if isEnabled && next != isoDate { isoDate = next }
      }
    )
    let picker = SwiftUI.DatePicker(label, selection: binding, displayedComponents: [.date])
    if compact {
      picker.datePickerStyle(.compact)
    } else {
      picker
    }
  }
}

private func isoDateToLocalDate(_ isoDate: String) -> Date {
  let parts = isoDate.split(separator: "-")
  guard parts.count == 3,
    let year = Int(parts[0]),
    let month = Int(parts[1]),
    let day = Int(parts[2])
  else {
    return Date(timeIntervalSince1970: MobileDateCodec.defaultEpochSeconds)
  }
  var comps = DateComponents()
  comps.year = year
  comps.month = month
  comps.day = day
  comps.hour = 12
  return Calendar(identifier: .gregorian).date(from: comps)
    ?? Date(timeIntervalSince1970: MobileDateCodec.epochSeconds(fromISODate: isoDate))
}

private func localDateToISODate(_ date: Date) -> String {
  let comps = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
  let year = comps.year ?? 2026
  let month = comps.month ?? 6
  let day = comps.day ?? 15
  let y = year < 1000 ? String(format: "%04d", max(0, year)) : "\(year)"
  let m = month < 10 ? "0\(month)" : "\(month)"
  let d = day < 10 ? "0\(day)" : "\(day)"
  return "\(y)-\(m)-\(d)"
}
#endif

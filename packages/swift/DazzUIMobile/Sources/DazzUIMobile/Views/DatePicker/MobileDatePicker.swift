/// Pure-Swift ISO-8601 (`YYYY-MM-DD`) <-> Unix epoch seconds conversion with zero Foundation dependency.
public enum MobileDateCodec {
  /// Default fallback date (`2026-06-15`) in Unix epoch seconds (UTC midnight).
  public static let defaultEpochSeconds: Double =
    Double(daysFromCivil(year: 2026, month: 6, day: 15)) * 86_400.0

  /// Parse an ISO `YYYY-MM-DD` date string into UTC midnight Unix epoch seconds.
  public static func epochSeconds(fromISODate isoDate: String) -> Double {
    let parts = isoDate.split(separator: "-")
    guard parts.count == 3,
      let year = Int(parts[0]),
      let month = Int(parts[1]),
      let day = Int(parts[2]),
      (1...12).contains(month),
      (1...31).contains(day)
    else {
      return defaultEpochSeconds
    }
    return Double(daysFromCivil(year: year, month: month, day: day)) * 86_400.0
  }

  /// Format Unix epoch seconds into a UTC ISO `YYYY-MM-DD` string.
  public static func isoDate(fromEpochSeconds epochSeconds: Double) -> String {
    let wholeDays: Int
    if epochSeconds >= 0 {
      wholeDays = Int(epochSeconds / 86_400.0)
    } else {
      let truncated = Int(epochSeconds / 86_400.0)
      wholeDays = (Double(truncated) * 86_400.0 == epochSeconds) ? truncated : truncated - 1
    }
    let (year, month, day) = civilFromDays(wholeDays)
    return "\(pad4(year))-\(pad2(month))-\(pad2(day))"
  }

  private static func daysFromCivil(year: Int, month: Int, day: Int) -> Int {
    let y = year - (month <= 2 ? 1 : 0)
    let era = (y >= 0 ? y : y - 399) / 400
    let yoe = y - era * 400
    let doy = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146_097 + doe - 719_468
  }

  private static func civilFromDays(_ daysSinceEpoch: Int) -> (year: Int, month: Int, day: Int) {
    let z = daysSinceEpoch + 719_468
    let era = (z >= 0 ? z : z - 146_096) / 146_097
    let doe = z - era * 146_097
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365
    let y = yoe + era * 400
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
    let mp = (5 * doy + 2) / 153
    let d = doy - (153 * mp + 2) / 5 + 1
    let m = mp + (mp < 10 ? 3 : -9)
    return (y + (m <= 2 ? 1 : 0), m, d)
  }

  private static func pad2(_ value: Int) -> String {
    value < 10 ? "0\(value)" : "\(value)"
  }

  private static func pad4(_ value: Int) -> String {
    if value >= 1000 { return "\(value)" }
    if value >= 100 { return "0\(value)" }
    if value >= 10 { return "00\(value)" }
    return "000\(max(0, value))"
  }
}

/// Cross-platform ISO-8601 (`YYYY-MM-DD`) calendar date picker.
/// In compact mode, opens the system picker from a labelled date instead of embedding it.
public struct MobileDatePicker {
  let label: String
  @Binding var isoDate: String
  let compact: Bool

  public init(_ label: String, isoDate: Binding<String>, compact: Bool = false) {
    self.label = label
    self._isoDate = isoDate
    self.compact = compact
  }
}

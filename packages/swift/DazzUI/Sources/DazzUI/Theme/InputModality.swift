import class NativeAPI.Application
import class NativeAPI.DeviceInfo
import SwiftUI

/// Whether the active surface is driven primarily by a fine pointer (mouse /
/// trackpad) or direct touch (touchscreen / stylus control screen).
///
/// Desktop layouts keep their design-system geometry unchanged in both modes;
/// touch mode widens invisible hit targets on thin handles (`Splitter`,
/// `Sidebar`, `Slider`) and enables touch affordances such as
/// swipe-to-dismiss drawers and tap-to-toggle preview cards.
public enum InputModality: String, CaseIterable, Sendable {
  case pointer
  case touch
}

public enum TouchDeviceDetection {
  /// Cached runtime detection of the host hardware's primary input modality.
  public static let detectedModality: InputModality = detectModality()

  /// Parses Linux `/proc/bus/input/devices` content and returns `true` when at
  /// least one direct-input device (`INPUT_PROP_DIRECT`, bit 1 of `B: PROP=`)
  /// is present.
  public static func hasLinuxDirectTouchDevice(in procInputDevices: String) -> Bool {
    for rawLine in procInputDevices.split(whereSeparator: \.isNewline) {
      let line = rawLine.trimmedHorizontalWhitespace
      guard line.hasPrefix("B: PROP=") else { continue }
      let hexText = line.dropFirst("B: PROP=".count)
      // Linux prints the property bitmask as space-separated hex words,
      // most-significant word first; the last word holds bits 0..63 where
      // INPUT_PROP_DIRECT is bit 1 (0x2).
      if let lastWord = hexText.split(separator: " ").last,
         let mask = UInt64(lastWord, radix: 16),
         (mask & 0x2) != 0
      {
        return true
      }
    }
    return false
  }

  internal static func detectModality(
    environmentValue: String?,
    isTouchInputDetectionSupported: () -> Bool,
    hasTouchInput: () -> Bool
  ) -> InputModality {
    if let raw = environmentValue?
      .trimmedWhitespace
      .lowercased(),
      !raw.isEmpty
    {
      if raw == "1" || raw == "true" || raw == "yes" || raw == "touch" {
        return .touch
      }
      if raw == "0" || raw == "false" || raw == "no" || raw == "pointer" {
        return .pointer
      }
    }

    guard isTouchInputDetectionSupported() else { return .pointer }
    return hasTouchInput() ? .touch : .pointer
  }

  private static func detectModality() -> InputModality {
    detectModality(
      environmentValue: Application.shared.getEnvironmentVariable("DAZZUI_TOUCH"),
      isTouchInputDetectionSupported: { DeviceInfo.shared.isTouchInputDetectionSupported() },
      hasTouchInput: { DeviceInfo.shared.hasTouchInput() }
    )
  }
}

private struct InputModalityKey: EnvironmentKey {
  static let defaultValue: InputModality = TouchDeviceDetection.detectedModality
}

public extension EnvironmentValues {
  /// The active input modality (`.pointer` or `.touch`).
  var inputModality: InputModality {
    get { self[InputModalityKey.self] }
    set { self[InputModalityKey.self] = newValue }
  }

  /// Convenience flag indicating whether the current subtree targets a
  /// touchscreen / direct-input control screen.
  var isTouchDevice: Bool {
    get { inputModality == .touch }
    set { inputModality = newValue ? .touch : .pointer }
  }
}

public extension View {
  /// Overrides the input modality for this view subtree.
  func inputModality(_ modality: InputModality) -> some View {
    environment(\.inputModality, modality)
  }

  /// Overrides touchscreen mode for this view subtree.
  func touchDevice(_ isTouch: Bool) -> some View {
    environment(\.inputModality, isTouch ? .touch : .pointer)
  }
}

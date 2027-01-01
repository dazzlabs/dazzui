import NativeAPI

/// Posts polite or high-priority announcements to the operating system's
/// assistive technologies (e.g. VoiceOver on macOS).
///
/// Calls are throttled against duplicate back-to-back messages so rapid state
/// updates (such as streaming chunks or repeated saves) do not flood spoken
/// output.
@MainActor
public enum AccessibilityAnnouncement {
  public enum Priority {
    case polite
    case high
  }

  public static func post(_ message: String, priority: Priority = .polite) {
    AccessibilityAnnouncer.shared.post(
      message,
      priority: priority == .high ? .high : .normal
    )
  }
}

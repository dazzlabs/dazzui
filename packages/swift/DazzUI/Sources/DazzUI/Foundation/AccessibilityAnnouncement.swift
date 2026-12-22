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

  private static var lastPost: (message: String, time: ContinuousClock.Instant)?

  public static func post(_ message: String, priority: Priority = .polite) {
    guard let start = message.firstIndex(where: { !$0.isWhitespace }),
      let end = message.lastIndex(where: { !$0.isWhitespace })
    else { return }
    let trimmed = String(message[start...end])
    let now = ContinuousClock.now
    if let lastPost, trimmed == lastPost.message,
      lastPost.time.duration(to: now) < .milliseconds(350)
    {
      return
    }
    let manager = AccessibilityManager.shared
    if manager.isAnnouncementSupported(),
      manager.announce(trimmed, priority: priority == .high ? .high : .normal)
    {
      lastPost = (trimmed, now)
    }
  }
}

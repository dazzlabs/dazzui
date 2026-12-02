import Foundation

#if os(macOS)
  import AppKit
#endif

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

  private static var lastMessage: String = ""
  private static var lastPostedAt: TimeInterval = 0
  private static let duplicateWindow: TimeInterval = 0.35

  public static func post(_ message: String, priority: Priority = .polite) {
    let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }

    let now = Date().timeIntervalSinceReferenceDate
    if trimmed == lastMessage && (now - lastPostedAt) < duplicateWindow {
      return
    }
    lastMessage = trimmed
    lastPostedAt = now

    #if os(macOS)
      guard NSApp != nil else { return }
      let level: NSAccessibilityPriorityLevel = (priority == .high) ? .high : .medium
      let userInfo: [NSAccessibility.NotificationUserInfoKey: Any] = [
        .announcement: trimmed,
        .priority: level.rawValue,
      ]
      let target: Any = NSApp.keyWindow ?? NSApp.mainWindow ?? (NSApp as Any)
      NSAccessibility.post(
        element: target,
        notification: .announcementRequested,
        userInfo: userInfo
      )
    #endif
  }
}

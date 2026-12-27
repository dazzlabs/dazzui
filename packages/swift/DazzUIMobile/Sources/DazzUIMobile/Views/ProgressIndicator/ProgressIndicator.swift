#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose
typealias ProgressCenterPayload = any ComposeElement
#elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI
typealias ProgressCenterPayload = any ArkUIElement
#else
import SwiftUI
typealias ProgressCenterPayload = AnyView
#endif

private func eraseProgressCenter<Content: View>(_ content: Content) -> ProgressCenterPayload {
  #if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
  content
  #elseif DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
  content
  #else
  AnyView(content)
  #endif
}

/// Linear or circular progress presentation.
public enum MobileProgressStyle: String, CaseIterable, Equatable, Hashable, Sendable {
  case linear
  case circular
}

/// Cross-platform determinate (linear or circular/gauge) and indeterminate progress indicator.
public struct ProgressIndicator {
  let value: Double?
  let total: Double
  let label: String?
  let style: MobileProgressStyle
  let tone: MobileTone
  let size: Double?
  let lineWidth: Double?
  let centerContent: ProgressCenterPayload?

  var positiveSize: Double? {
    size.flatMap { $0 > 0 ? $0 : nil }
  }

  var positiveLineWidth: Double? {
    lineWidth.flatMap { $0 > 0 ? $0 : nil }
  }

  var hasCustomCircularRing: Bool {
    style == .circular && (positiveSize != nil || positiveLineWidth != nil || centerContent != nil)
  }

  var resolvedDiameter: Double {
    positiveSize ?? (centerContent != nil ? 48.0 : 44.0)
  }

  var resolvedLineWidth: Double {
    positiveLineWidth ?? max(3.0, (resolvedDiameter * 0.08).rounded())
  }

  public init(
    _ label: String? = nil,
    value: Double? = nil,
    total: Double = 1.0,
    style: MobileProgressStyle? = nil,
    tone: MobileTone = .accent,
    size: Double? = nil,
    lineWidth: Double? = nil
  ) {
    self.label = label
    self.value = value
    self.total = total
    self.style = style ?? (value == nil || size != nil || lineWidth != nil ? .circular : .linear)
    self.tone = tone
    self.size = size.map { max($0, 0) }
    self.lineWidth = lineWidth.map { max($0, 0) }
    self.centerContent = nil
  }

  public init<Center: View>(
    _ label: String? = nil,
    value: Double? = nil,
    total: Double = 1.0,
    tone: MobileTone = .accent,
    size: Double,
    lineWidth: Double? = nil,
    @ViewBuilder center: () -> Center
  ) {
    self.label = label
    self.value = value
    self.total = total
    self.style = .circular
    self.tone = tone
    self.size = max(size, 0)
    self.lineWidth = lineWidth.map { max($0, 0) }
    self.centerContent = eraseProgressCenter(center())
  }
}

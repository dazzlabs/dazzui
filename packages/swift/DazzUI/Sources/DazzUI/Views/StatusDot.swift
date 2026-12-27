import SwiftUI

/// A semantic mark. Supply a label when its meaning is absent from nearby text.
public struct StatusDot: View {
  public var status: TabStatus
  public var busy: Bool
  public var label: String?
  @Environment(\.theme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var pulse = false
  public init(_ status: TabStatus = .neutral, busy: Bool = false, label: String? = nil) {
    self.status = status
    self.busy = busy
    self.label = label
  }
  public var body: some View {
    let v = theme.vars
    let active = busy && !reduceMotion
    Circle().fill(dot(status, v)).frame(width: v.spacing15, height: v.spacing15)
      .opacity(active && pulse ? 0.35 : 1)
      .task(id: active) {
        if active {
          withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
            pulse = true
          }
        } else {
          pulse = false
        }
      }
      .accessibilityElement().accessibilityLabel(label ?? "").accessibilityHidden(label == nil)
  }
  private func dot(_ status: TabStatus, _ vars: ThemeVariables) -> Color {
    switch status {
    case .neutral: vars.colorBorderMuted
    case .primary: vars.controlColor(.filled, .surface, tint: .primary, state: .normal)
    case .success: vars.colorStatusSuccess
    case .warning: vars.colorStatusWarning
    case .danger: vars.colorDanger[500]
    }
  }
}

public struct Indicator<Content: View>: View {
  @Environment(\.theme) private var theme
  private let dot: StatusDot?
  private let count: Int?
  private let maxCount: Int
  private let badgeTint: Tint
  private let alignment: Alignment
  private let label: String?
  private let badgeOffset: CGSize?
  private let content: Content

  /// Formats a numeric badge count, returning `nil` for non-positive counts.
  public static func badgeText(for count: Int, maxCount: Int = 99) -> String? {
    guard count > 0 else { return nil }
    let limit = max(1, maxCount)
    return count > limit ? "\(limit)+" : String(count)
  }

  internal static func tint(for status: TabStatus) -> Tint {
    switch status {
    case .neutral: return .neutral
    case .primary: return .primary
    case .success: return .success
    case .warning: return .warning
    case .danger: return .danger
    }
  }

  public init(
    _ status: TabStatus,
    busy: Bool = false,
    label: String? = nil,
    count: Int? = nil,
    maxCount: Int = 99,
    alignment: Alignment = .bottomTrailing,
    @ViewBuilder content: () -> Content
  ) {
    self.dot = count == nil ? StatusDot(status, busy: busy, label: label) : nil
    self.count = count
    self.maxCount = maxCount
    self.badgeTint = Self.tint(for: status)
    self.alignment = alignment
    self.label = label
    self.badgeOffset = nil
    self.content = content()
  }

  /// Displays a numeric count badge when `count` is positive, hiding it otherwise.
  public init(
    count: Int?,
    maxCount: Int = 99,
    tint: Tint = .primary,
    alignment: Alignment = .topTrailing,
    label: String? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.dot = nil
    self.count = count
    self.maxCount = maxCount
    self.badgeTint = tint
    self.alignment = alignment
    self.label = label
    self.badgeOffset = nil
    self.content = content()
  }

  internal init(
    count: Int?,
    maxCount: Int = 99,
    tint: Tint = .primary,
    alignment: Alignment = .topTrailing,
    label: String? = nil,
    badgeOffset: CGSize,
    @ViewBuilder content: () -> Content
  ) {
    self.dot = nil
    self.count = count
    self.maxCount = maxCount
    self.badgeTint = tint
    self.alignment = alignment
    self.label = label
    self.badgeOffset = badgeOffset
    self.content = content()
  }

  public var body: some View {
    content.overlay(alignment: alignment) {
      if let count {
        if let text = Self.badgeText(for: count, maxCount: maxCount) {
          CountBadge(text: text, tint: badgeTint, label: label)
            .offset(badgeOffset ?? defaultBadgeOffset(theme.vars))
            .allowsHitTesting(false)
        }
      } else if let dot {
        dot.padding(theme.vars.spacing05)
          .background(theme.vars.colorSurface, in: Circle())
          .allowsHitTesting(false)
      }
    }
  }

  private func defaultBadgeOffset(_ vars: ThemeVariables) -> CGSize {
    let x: CGFloat =
      switch alignment.horizontal {
      case .leading: -vars.spacing1
      case .trailing: vars.spacing1
      default: 0
      }
    let y: CGFloat =
      switch alignment.vertical {
      case .top: -vars.spacing1
      case .bottom: vars.spacing1
      default: 0
      }
    return CGSize(width: x, height: y)
  }
}

private struct CountBadge: View {
  let text: String
  let tint: Tint
  let label: String?
  @Environment(\.theme) private var theme

  var body: some View {
    let vars = theme.vars
    let height = vars.spacing35
    let fontSize = max(9.5, vars.labelTiny.size - 1)
    let fill = vars.controlColor(.filled, .surface, tint: tint, state: .normal)
    let ink = vars.controlColor(.filled, .content, tint: tint, state: .normal)

    Text(text)
      .font(.system(size: fontSize, weight: .bold).monospacedDigit())
      .lineLimit(1)
      .fixedSize()
      .foregroundStyle(ink)
      .padding(.horizontal, vars.spacing1)
      .frame(minWidth: height, minHeight: height)
      .background(fill, in: Capsule())
      .padding(vars.strokeHairline)
      .background(vars.colorSurface, in: Capsule())
      .accessibilityElement()
      .accessibilityLabel(label ?? text)
      .accessibilityHidden(label == nil)
  }
}

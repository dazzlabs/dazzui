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
  private let dot: StatusDot
  private let content: Content
  public init(
    _ status: TabStatus, busy: Bool = false, label: String? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.dot = StatusDot(status, busy: busy, label: label)
    self.content = content()
  }
  public var body: some View {
    content.overlay(alignment: .bottomTrailing) {
      dot.padding(theme.vars.spacing05).background(theme.vars.colorSurface, in: Circle())
        .allowsHitTesting(false)
    }
  }
}

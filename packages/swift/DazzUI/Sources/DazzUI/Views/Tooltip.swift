import SwiftUI

/// Which edge of its control a ``Tooltip`` hangs from.
public enum TooltipSide: String, CaseIterable, Sendable {
  case top
  case bottom
  case left
  case right
}

/// How a ``Tooltip`` aligns along the edge it hangs from.
public enum TooltipAlignment: String, CaseIterable, Sendable {
  case start
  case center
  case end
}

/// Shares the opening delay across a group of tooltips.
///
/// Once one label has appeared, moving through the controls in this subtree
/// opens the next one immediately. This is the toolbar behaviour React gets
/// from its tooltip provider.
public struct TooltipProvider<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @StateObject private var delayContext = TooltipDelayContext()

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some View {
    content()
      .environment(\.tooltipDelayContext, delayContext)
  }
}

/// A tooltip's register: what the tooltips inside it call to say they exist.
///
/// A control that owns a hint already — ``IconButton`` — does not want a
/// second hint opened around it, so an outer tooltip with a tooltip inside
/// stands down, the way React's and ArkUI's do.
///
/// Kept as an identity-equatable reference box so putting it into the SwiftUI
/// environment never invalidates the subtree on parent redraws.
@MainActor
private final class TooltipScopeBox: Equatable {
  private var nested: Set<Namespace.ID> = []
  var onHasNestedChange: ((Bool) -> Void)?

  var hasNested: Bool { !nested.isEmpty }

  func setMounted(_ id: Namespace.ID, _ mounted: Bool) {
    let wasEmpty = nested.isEmpty
    if mounted {
      nested.insert(id)
    } else {
      nested.remove(id)
    }
    let isEmpty = nested.isEmpty
    if wasEmpty != isEmpty {
      onHasNestedChange?(!isEmpty)
    }
  }

  nonisolated static func == (lhs: TooltipScopeBox, rhs: TooltipScopeBox) -> Bool {
    lhs === rhs
  }
}

/// Holds the in-flight open/close delay task without triggering SwiftUI state
/// invalidations when the task handle is replaced or cancelled.
@MainActor
private final class TooltipScheduler {
  private var task: Task<Void, Never>?

  func schedule(_ operation: @escaping @MainActor () async -> Void) {
    task?.cancel()
    task = Task { @MainActor in
      await operation()
    }
  }

  func cancel() {
    task?.cancel()
    task = nil
  }

  deinit {
    task?.cancel()
  }
}

private struct TooltipScopeKey: EnvironmentKey {
  static let defaultValue: TooltipScopeBox? = nil
}

private extension EnvironmentValues {
  var tooltipScope: TooltipScopeBox? {
    get { self[TooltipScopeKey.self] }
    set { self[TooltipScopeKey.self] = newValue }
  }
}

/// The short label a control surfaces on hover or keyboard focus.
///
/// It is only a reminder of what the control means. The control must still
/// carry its own accessible name; the tooltip is hidden from accessibility so
/// that name is not announced twice.
public struct Tooltip<Label: View, Content: View>: View {
  public var side: TooltipSide
  public var align: TooltipAlignment
  /// Seconds before the label opens on first hover.
  public var delay: Double
  /// Seconds the label remains visible after hover or focus leaves.
  public var closeDelay: Double
  public var disabled: Bool
  /// Lets a control surface the label from keyboard focus as well as hover.
  public var presented: Bool
  @ViewBuilder public var label: () -> Label
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.tooltipDelayContext) private var delayContext
  @Environment(\.tooltipScope) private var parentScope
  @State private var hovered = false
  @State private var open = false
  @State private var portalMounted = false
  /// Whether any tooltip is mounted inside this one, which takes precedence over it.
  @State private var hasNested = false
  @Namespace private var id
  @State private var scopeBox = TooltipScopeBox()
  @State private var scheduler = TooltipScheduler()

  public init(
    side: TooltipSide = .top,
    align: TooltipAlignment = .center,
    delay: Double = 0.6,
    closeDelay: Double = 0,
    disabled: Bool = false,
    presented: Bool = false,
    @ViewBuilder label: @escaping () -> Label,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.side = side
    self.align = align
    self.delay = delay
    self.closeDelay = closeDelay
    self.disabled = disabled
    self.presented = presented
    self.label = label
    self.content = content
  }

  public var body: some View {
    scheduled(
      presentation(
        content()
          .onHover { inside in
            let next = inside && !disabled
            if hovered != next { hovered = next }
          }
          // Only the control is scoped: a label is a label, and a tooltip in
          // one is about something else.
          .environment(\.tooltipScope, scopeBox)
      )
    )
    .onAppear {
      scopeBox.onHasNestedChange = { hasNested = $0 }
      if hasNested != scopeBox.hasNested { hasNested = scopeBox.hasNested }
      parentScope?.setMounted(id, true)
      if shouldPresent { schedulePresentation(true) }
    }
    .onDisappear {
      scheduler.cancel()
      parentScope?.setMounted(id, false)
    }
  }

  private func presentation<V: View>(_ anchor: V) -> some View {
    anchor.modifier(
      FloatingPanelModifier(
        isPresented: $portalMounted, side: popoverSide, align: popoverAlign,
        gap: theme.vars.spacing1, modal: false, tooltip: true
      ) { _ in
        TooltipLayout(maxWidth: theme.vars.toastMaxWidth) { panel }
          .opacity(open ? 1 : 0)
          .animation(theme.vars.motion, value: open)
          .allowsHitTesting(false)
      }
    )
  }

  private var popoverSide: PopoverSide {
    switch side {
    case .top: return .top
    case .bottom: return .bottom
    case .left: return .leading
    case .right: return .trailing
    }
  }

  private var popoverAlign: PopoverAlign {
    switch align {
    case .start: return .start
    case .center: return .center
    case .end: return .end
    }
  }

  private func scheduled<V: View>(_ view: V) -> some View {
    view.onChange(of: shouldPresent) { present in
      schedulePresentation(present)
    }
  }

  private func schedulePresentation(_ present: Bool) {
    if present {
      let openingDelay = delayContext?.isPrimed == true ? 0 : max(0, delay)
      scheduler.schedule {
        guard await wait(openingDelay) else { return }
        guard shouldPresent else { return }
        delayContext?.markOpened()
        portalMounted = true
        withAnimation(theme.vars.motion) { open = true }
      }
    } else if open {
      let delaySeconds = max(0, closeDelay)
      scheduler.schedule {
        guard await wait(delaySeconds) else { return }
        guard !shouldPresent else { return }
        withAnimation(theme.vars.motion) { open = false }
        guard await wait(theme.vars.motionDuration), !shouldPresent else { return }
        portalMounted = false
      }
    } else {
      scheduler.cancel()
    }
  }

  private var shouldPresent: Bool {
    !disabled && !hasNested && (hovered || presented)
  }

  private var panel: some View {
    let vars = theme.vars

    return label()
      .font(vars.labelTiny.font)
      .foregroundStyle(vars.colorContent)
      .multilineTextAlignment(.leading)
      .padding(.vertical, vars.spacing1 + vars.spacing05)
      .padding(.horizontal, vars.spacing2)
      .background(vars.colorSurfaceRaised)
      .clipShape(
        RoundedRectangle(cornerRadius: vars.radiusSmall, style: .circular)
      )
      .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: vars.radiusSmall)
      .tokenShadow(vars.shadowSm)
      .allowsHitTesting(false)
      .accessibilityHidden(true)
  }

  private func wait(_ seconds: Double) async -> Bool {
    guard seconds > 0 else { return !Task.isCancelled }
    do {
      try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
      return !Task.isCancelled
    } catch {
      return false
    }
  }
}

public extension Tooltip where Label == Text {
  /// A tooltip whose label is a plain string.
  init(
    _ label: String,
    side: TooltipSide = .top,
    align: TooltipAlignment = .center,
    delay: Double = 0.6,
    closeDelay: Double = 0,
    disabled: Bool = false,
    presented: Bool = false,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.init(
      side: side,
      align: align,
      delay: delay,
      closeDelay: closeDelay,
      disabled: disabled,
      presented: presented,
      label: { Text(label) },
      content: content
    )
  }
}

/// Measure at the ideal width and wrap only when the label exceeds the cap.
private struct TooltipLayout: Layout {
  let maxWidth: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    guard let label = subviews.first else { return .zero }
    let ideal = label.sizeThatFits(.unspecified)
    return ideal.width > maxWidth
      ? label.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil)) : ideal
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    subviews.first?.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size))
  }
}

private final class TooltipDelayContext: ObservableObject {
  private var lastOpenedAt: ContinuousClock.Instant?

  // A brief grace period is what makes moving along one toolbar immediate
  // without making an unrelated tooltip later in the session skip its delay.
  private let gracePeriod: Double = 0.8

  var isPrimed: Bool {
    guard let lastOpenedAt else { return false }
    return lastOpenedAt.duration(to: .now) <= .seconds(gracePeriod)
  }

  func markOpened() {
    lastOpenedAt = .now
  }
}

private struct TooltipDelayContextKey: EnvironmentKey {
  static let defaultValue: TooltipDelayContext? = nil
}

private extension EnvironmentValues {
  var tooltipDelayContext: TooltipDelayContext? {
    get { self[TooltipDelayContextKey.self] }
    set { self[TooltipDelayContextKey.self] = newValue }
  }
}

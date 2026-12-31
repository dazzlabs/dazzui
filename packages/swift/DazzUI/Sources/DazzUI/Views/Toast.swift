import SwiftUI

/// Which edge a ``ToastViewport``'s stack hangs from.
public enum ToastPlacement: String, CaseIterable, Sendable {
  case bottom
  case top
}

/// A transient receipt for something that happened out of view.
///
/// Single-line by default; set `multiline: true` to wrap longer warnings,
/// permission notices, or error descriptions cleanly within `maxWidth`.
/// Lifetime belongs to the host, so the system stays stateless, but the
/// contract worth keeping is: a few seconds for a plain notice, longer when
/// it carries an action, and a failure stays until it is dismissed.
public struct Toast<Leading: View, Message: View, Trailing: View>: View {
  /// Which colour ramp the leading glyph is drawn from.
  public var tint: Tint
  /// Allows the message to wrap across multiple lines within ``maxWidth``.
  public var multiline: Bool
  /// Optional width ceiling in points; defaults to `theme.vars.toastMaxWidth`.
  public var maxWidth: CGFloat?
  /// Leading slot — a glyph, or a ``Spinner`` for work still in flight.
  @ViewBuilder public var leading: () -> Leading
  @ViewBuilder public var message: () -> Message
  /// Trailing affordance — undo, retry.
  @ViewBuilder public var trailing: () -> Trailing
  /// Renders the dismiss button; wire it to remove the toast.
  public var onDismiss: (() -> Void)?
  /// Accessible name of the dismiss button.
  public var dismissLabel: String

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.isGlassActive) private var glass
  @State private var landed = false

  public init(
    tint: Tint = .neutral,
    multiline: Bool = false,
    maxWidth: CGFloat? = nil,
    onDismiss: (() -> Void)? = nil,
    dismissLabel: String = "Dismiss",
    @ViewBuilder leading: @escaping () -> Leading,
    @ViewBuilder message: @escaping () -> Message,
    @ViewBuilder trailing: @escaping () -> Trailing
  ) {
    self.tint = tint
    self.multiline = multiline
    self.maxWidth = maxWidth
    self.onDismiss = onDismiss
    self.dismissLabel = dismissLabel
    self.leading = leading
    self.message = message
    self.trailing = trailing
  }

  internal static func resolvedMaxWidth(_ explicit: CGFloat?, defaultMaxWidth: CGFloat) -> CGFloat {
    if let explicit, explicit.isFinite, explicit > 0 {
      return explicit
    }
    return defaultMaxWidth
  }

  public var body: some View {
    let vars = theme.vars
    let hairline = vars.strokeHairline
    let effectiveMaxWidth = Self.resolvedMaxWidth(maxWidth, defaultMaxWidth: vars.toastMaxWidth)
    let multilineSpacing = max(
      0,
      vars.labelMedium.size * messageLeading - vars.labelMedium.naturalLineHeight
    )

    let row = HStack(alignment: multiline ? .top : .center, spacing: vars.spacing25) {
      leading()
        .environment(\.dazzIconSize, vars.iconMedium)
        .foregroundStyle(vars.ramp(tint)[600])
        .padding(.top, multiline ? vars.spacing05 : 0)
      if multiline {
        message()
          .font(vars.labelMedium.font)
          .lineSpacing(multilineSpacing)
          .multilineTextAlignment(.leading)
          .fixedSize(horizontal: false, vertical: true)
          .foregroundStyle(vars.colorContent)
          .padding(.vertical, vars.spacing05)
      } else {
        message()
          .font(vars.labelMedium.font)
          .lineLimit(1)
          .truncationMode(.tail)
          // Match the single CSS line box — the message sets its own 1.4
          // leading rather than the label face's — before its padding.
          .frame(height: vars.labelMedium.size * messageLeading)
          .foregroundStyle(vars.colorContent)
          .padding(.vertical, vars.spacing05)
      }
      trailing()
        .surfaceMaterial(.standard)
        .environment(\.onControlGlass, glass)
      if let onDismiss {
        ToastDismiss(label: dismissLabel, action: onDismiss)
          .environment(\.onControlGlass, glass)
      }
    }
    // CSS's border participates in the box; our stroke is an overlay, so its
    // width is reserved in the inset instead — the same correction Button and
    // Badge make.
    .padding(.vertical, (multiline ? vars.spacing2 : vars.spacing15) + hairline)
    // Asymmetric on purpose: the text gets breathing room, the dismiss button
    // sits tight in the corner it lives in.
    .padding(.leading, vars.spacing3 + hairline)
    .padding(.trailing, (multiline ? vars.spacing2 : vars.spacing15) + hairline)
    // Both bounds are on the padded box, the way `box-sizing: border-box`
    // states them: the minimum height counts the padding rather than adding
    // to it, and the maximum width caps the whole toast rather than its text.
    .frame(minHeight: vars.spacing9)

    let sized = Group {
      if multiline {
        ToastMaxWidthLayout(maxWidth: effectiveMaxWidth) {
          row
        }
      } else {
        row
          .frame(maxWidth: effectiveMaxWidth)
          // `width: max-content` with that cap: the toast is as wide as what it
          // holds, so the stack needs no magic width, and only a message past the
          // cap truncates. A `maxWidth` frame alone would take whatever width it
          // was offered, which in a viewport is all of it.
          .fixedSize(horizontal: true, vertical: false)
      }
    }

    return sized
      .clipShape(RoundedRectangle(cornerRadius: vars.radiusBig, style: .circular))
      .background {
        #if os(macOS)
          if #available(macOS 26, *), glass {
            ControlGlass(radius: vars.radiusBig, tint: nil, interactive: false)
          } else {
            standardSurface
          }
        #else
          standardSurface
        #endif
      }
      .opacity(landed ? 1 : 0)
      .scaleEffect(landed ? 1 : entryScale)
      .offset(y: landed ? 0 : entryRise)
      .animation(entry, value: landed)
      .onAppear { landed = true }
      .accessibilityElement(children: .combine)
  }

  private var standardSurface: some View {
    let vars = theme.vars
    return RoundedRectangle(cornerRadius: vars.radiusBig, style: .circular)
      .fill(vars.colorSurfaceOverlay)
      .border(vars.colorBorderStrong, width: vars.strokeHairline, cornerRadius: vars.radiusBig)
      .tokenShadow(vars.shadowMd)
  }

  /// The arrival: a short overshooting curve, skipped outright when the reader
  /// has asked for less motion.
  private var entry: Animation? {
    reduceMotion ? nil : .timingCurve(0.21, 0.9, 0.35, 1.05, duration: 0.26)
  }

  private var entryScale: CGFloat { 0.98 }

  private var entryRise: CGFloat { theme.vars.spacing25 }

  /// `line-height: 1.4` on the message: the one place the toast overrides the
  /// label face's own leading, because a single line in a 36pt box has to sit
  /// on the centre of it.
  private var messageLeading: CGFloat { 1.4 }
}

public extension Toast where Leading == EmptyView, Trailing == EmptyView {
  /// A toast that is only its message.
  init(
    tint: Tint = .neutral,
    multiline: Bool = false,
    maxWidth: CGFloat? = nil,
    onDismiss: (() -> Void)? = nil,
    dismissLabel: String = "Dismiss",
    @ViewBuilder message: @escaping () -> Message
  ) {
    self.init(
      tint: tint,
      multiline: multiline,
      maxWidth: maxWidth,
      onDismiss: onDismiss,
      dismissLabel: dismissLabel,
      leading: { EmptyView() },
      message: message,
      trailing: { EmptyView() }
    )
  }
}

public extension Toast
where Leading == EmptyView, Message == Text, Trailing == EmptyView {
  /// A toast whose message is a plain string.
  init(
    _ text: String,
    tint: Tint = .neutral,
    multiline: Bool = false,
    maxWidth: CGFloat? = nil,
    onDismiss: (() -> Void)? = nil,
    dismissLabel: String = "Dismiss"
  ) {
    self.init(
      tint: tint,
      multiline: multiline,
      maxWidth: maxWidth,
      onDismiss: onDismiss,
      dismissLabel: dismissLabel,
      message: { Text(text) }
    )
  }
}

/// Fits a multiline toast snugly when its natural single-line width fits inside
/// `maxWidth`, and wraps it cleanly at `maxWidth` when wider.
private struct ToastMaxWidthLayout: Layout {
  let maxWidth: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    guard let child = subviews.first else { return .zero }
    let limit: CGFloat
    if let proposedWidth = proposal.width, proposedWidth.isFinite, proposedWidth > 0 {
      limit = min(proposedWidth, maxWidth)
    } else {
      limit = maxWidth
    }
    let natural = child.sizeThatFits(.unspecified)
    if natural.width <= limit {
      return natural
    }
    return child.sizeThatFits(ProposedViewSize(width: limit, height: nil))
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    subviews.first?.place(
      at: bounds.origin,
      anchor: .topLeading,
      proposal: ProposedViewSize(width: bounds.width, height: bounds.height)
    )
  }
}

/// The dismiss glyph: quiet ink that takes the neutral row wash under the
/// pointer, rather than a control chip that would compete with the action
/// beside it.
private struct ToastDismiss: View {
  let label: String
  let action: () -> Void

  @Environment(\.theme) private var theme
  @FocusState private var focused: Bool

  var body: some View {
    let vars = theme.vars

    Pressable(action: action, cornerRadius: vars.radiusSmall) { state in
      Icon(.close, size: vars.iconSmall)
        .foregroundStyle(
          state.hovered || state.pressed ? vars.colorContent : vars.colorContentSubtle
        )
        .frame(width: vars.controlSmallSize, height: vars.controlSmallSize)
        .controlSurfaceItem(
          state, cornerRadius: vars.radiusSmall,
          standardBackground: state.hovered || state.pressed
            ? vars.controlColor(.normal, .surface, tint: .neutral, state: .hovered)
            : .clear
        )
        .animation(vars.motion, value: state.controlState)
    }
    .accessibilityLabel(label)
    .focused($focused)
    .focusRing(
      visible: focused,
      color: vars.focusRing,
      cornerRadius: vars.radiusSmall,
      width: vars.focusWidth
    )
  }
}

/// Where a window's toasts land.
///
/// The stack hangs from one edge and is transparent to the pointer between its
/// toasts, so the page underneath stays usable while one is on screen. Order
/// is the host's: SwiftUI has no `column-reverse` for arbitrary builder
/// content, so a top-placed viewport shows what it is given in the order it is
/// given.
public struct ToastViewport<Content: View>: View {
  public var placement: ToastPlacement
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(
    placement: ToastPlacement = .bottom,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.placement = placement
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars

    VStack(spacing: vars.spacing2) {
      content()
    }
    .padding(vars.spacing4)
    .frame(
      maxWidth: .infinity,
      maxHeight: .infinity,
      alignment: placement == .bottom ? .bottom : .top
    )
  }
}

/// What a toast offers to do about the thing it reports.
public struct ToastAction {
  public let label: String
  public let action: () -> Void

  public init(_ label: String, action: @escaping () -> Void) {
    self.label = label
    self.action = action
  }
}

/// A toast to raise: what happened, and how it is shown.
///
/// Unless `timeout` says otherwise a danger toast stays until dismissed, one
/// with an action stays long enough to be acted on, and any other leaves
/// after five seconds — React's timings.
public struct ToastOptions {
  public var title: String
  public var tint: Tint
  public var action: ToastAction?
  public var dismissable: Bool
  public var timeout: Double?
  /// Optional leading Fluent icon.
  public var icon: IconGlyph?
  /// Shows a ``Spinner`` in the leading slot while work is in flight.
  public var loading: Bool
  /// Optional custom leading view (takes precedence over `icon` when provided).
  public var leading: AnyView?
  /// Allows the toast message to wrap across multiple lines within ``maxWidth``.
  public var multiline: Bool
  /// Optional maximum width override in points.
  public var maxWidth: CGFloat?

  public init(
    title: String,
    tint: Tint = .neutral,
    action: ToastAction? = nil,
    dismissable: Bool = true,
    timeout: Double? = nil,
    icon: IconGlyph? = nil,
    loading: Bool = false,
    leading: (any View)? = nil,
    multiline: Bool = false,
    maxWidth: CGFloat? = nil
  ) {
    self.title = title
    self.tint = tint
    self.action = action
    self.dismissable = dismissable
    self.timeout = timeout
    self.icon = icon
    self.loading = loading
    self.leading = leading.map { AnyView($0) }
    self.multiline = multiline
    self.maxWidth = maxWidth
  }

  var resolvedTimeout: Double {
    timeout ?? (tint == .danger || loading ? 0 : action != nil ? 8 : 5)
  }
}

/// The toasts raised under a ``ToastProvider``, oldest first.
///
/// Auto-dismiss timers pause while the pointer hovers a toast and resume with
/// the remaining duration when the pointer leaves.
@MainActor
public final class Toaster: ObservableObject {
  public struct Raised: Identifiable {
    public let id: Int
    public let options: ToastOptions
  }

  private struct TimerState {
    var remaining: Duration
    var startedAt: ContinuousClock.Instant?
    var paused: Bool
    var task: Task<Void, Never>?
  }

  @Published public private(set) var toasts: [Raised] = []
  internal var onToastsChange: (() -> Void)?
  private var next = 0
  private var timers: [Int: TimerState] = [:]

  public init() {}

  /// Raises a toast and returns its id, for ``close(_:)``.
  @discardableResult
  public func add(_ options: ToastOptions) -> Int {
    let id = next
    next += 1
    toasts.append(Raised(id: id, options: options))
    onToastsChange?()
    let timeout = options.resolvedTimeout
    if timeout.isFinite && timeout > 0 {
      startTimer(id: id, remaining: .seconds(timeout))
    }
    return id
  }

  /// Pauses the auto-dismiss timer for `id` (for example while the user hovers
  /// the toast to read it or click its action).
  public func pause(_ id: Int) {
    guard var state = timers[id], !state.paused else { return }
    state.task?.cancel()
    state.task = nil
    if let startedAt = state.startedAt {
      let elapsed = startedAt.duration(to: .now)
      state.remaining = max(.zero, state.remaining - elapsed)
    }
    state.startedAt = nil
    state.paused = true
    timers[id] = state
  }

  /// Resumes a paused auto-dismiss timer with its remaining duration.
  public func resume(_ id: Int) {
    guard let state = timers[id], state.paused else { return }
    guard state.remaining > .zero else {
      close(id)
      return
    }
    startTimer(id: id, remaining: state.remaining)
  }

  /// Whether the auto-dismiss timer for `id` is currently paused.
  public func isPaused(_ id: Int) -> Bool {
    timers[id]?.paused == true
  }

  /// Dismisses one toast, or every toast when `id` is nil.
  public func close(_ id: Int? = nil) {
    if let id {
      timers[id]?.task?.cancel()
      timers.removeValue(forKey: id)
      toasts.removeAll { $0.id == id }
      onToastsChange?()
    } else {
      for state in timers.values {
        state.task?.cancel()
      }
      timers.removeAll()
      toasts.removeAll()
      onToastsChange?()
    }
  }

  private func startTimer(id: Int, remaining: Duration) {
    let task = Task { @MainActor [weak self] in
      try? await Task.sleep(for: remaining)
      guard !Task.isCancelled else { return }
      self?.close(id)
    }
    timers[id] = TimerState(
      remaining: remaining,
      startedAt: .now,
      paused: false,
      task: task
    )
  }
}

private struct ToasterKey: EnvironmentKey {
  static let defaultValue: Toaster? = nil
}

public extension EnvironmentValues {
  /// The toaster the nearest ``ToastProvider`` holds.
  var toaster: Toaster? {
    get { self[ToasterKey.self] }
    set { self[ToasterKey.self] = newValue }
  }
}

/// Holds a ``Toaster`` without publishing `toasts` mutations to ``ToastProvider``,
/// so raising or dismissing a toast only invalidates ``ToasterStack`` instead of
/// the entire subtree under the provider.
@MainActor
private final class ToasterHolder: ObservableObject {
  let toaster = Toaster()
}

/// Where toasts are raised from: anything inside reaches `\.toaster`, and a
/// ``ToasterViewport`` inside shows what was raised.
public struct ToastProvider<Content: View>: View {
  @ViewBuilder public var content: () -> Content
  @StateObject private var holder = ToasterHolder()

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some View {
    content().environment(\.toaster, holder.toaster)
  }
}

/// The provider's toasts, stacked across the window's bottom edge — or its
/// top, newest nearest the edge. It draws nothing where it stands: the stack
/// is the window's, handed to its overlay.
public struct ToasterViewport: View {
  public var placement: ToastPlacement
  @_spi(Playground) public var viewportBackground: AnyView?

  @Environment(\.toaster) private var toaster
  @Environment(\.overlayStack) private var stack
  @Environment(\.theme) private var theme
  @State private var id = UUID()

  public init(placement: ToastPlacement = .bottom) {
    self.placement = placement
  }

  public var body: some View {
    Group {
      if let toaster {
        ToasterStack(toaster: toaster, placement: placement, stack: stack, id: id, viewportBackground: viewportBackground)
      }
    }
    .onDisappear { stack?.hide(id) }
  }
}

private struct ToastScope: Equatable {
  let theme: Theme
  let surfaceMaterial: SurfaceMaterial
  let iconSet: IconSet
  let accessibilityPrefs: AccessibilityDisplayPreferences
}

private struct ToasterStack: View {
  @ObservedObject var toaster: Toaster
  let placement: ToastPlacement
  let stack: OverlayStack?
  let id: UUID
  let viewportBackground: AnyView?

  @Environment(\.theme) private var theme
  @Environment(\.surfaceMaterial) private var surfaceMaterial
  @Environment(\.iconSet) private var iconSet
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPrefs

  private var currentScope: ToastScope {
    ToastScope(
      theme: theme,
      surfaceMaterial: surfaceMaterial,
      iconSet: iconSet,
      accessibilityPrefs: accessibilityPrefs
    )
  }

  var body: some View {
    Color.clear
      .frame(width: 0, height: 0)
      .onAppear { publish(scope: currentScope) }
      .onChange(of: toaster.toasts.map(\.id)) { _ in publish(scope: currentScope) }
      .onChange(of: currentScope) { scope in publish(scope: scope) }
  }

  private func publish(scope: ToastScope) {
    guard let stack else { return }
    let toasts = placement == .top ? Array(toaster.toasts.reversed()) : toaster.toasts
    stack.show(
      id,
      AnyView(
        ToastViewport(placement: placement) {
          ForEach(toasts) { raised in
            Toast(
              tint: raised.options.tint,
              multiline: raised.options.multiline,
              maxWidth: raised.options.maxWidth,
              onDismiss: raised.options.dismissable ? { toaster.close(raised.id) } : nil,
              leading: {
                if raised.options.loading {
                  Spinner(size: .small, tint: raised.options.tint)
                } else if let leading = raised.options.leading {
                  leading
                } else if let icon = raised.options.icon {
                  Icon(icon)
                }
              },
              message: { Text(raised.options.title) },
              trailing: {
                if let action = raised.options.action {
                  Button(size: .small, variant: .plain, tint: raised.options.tint) {
                    action.action()
                    toaster.close(raised.id)
                  } label: {
                    Text(action.label)
                  }
                }
              }
            )
            .onHover { hovering in
              if hovering {
                toaster.pause(raised.id)
              } else {
                toaster.resume(raised.id)
              }
            }
          }
        }
        .fixedSize(horizontal: false, vertical: true)
        .background { viewportBackground }
        .frame(maxHeight: .infinity, alignment: placement == .bottom ? .bottom : .top)
        .allowsHitTesting(!toasts.isEmpty)
        .theme(scope.theme)
        .surfaceMaterial(scope.surfaceMaterial)
        .environment(\.iconSet, scope.iconSet)
        .environment(\.accessibilityDisplayPreferences, scope.accessibilityPrefs)
      )
    )
  }
}

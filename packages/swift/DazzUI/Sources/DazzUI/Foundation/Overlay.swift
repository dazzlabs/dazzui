import SwiftUI

/// What the window draws over all of itself: a dialog, a drawer, the
/// toasts. A view deep in the hierarchy cannot draw past its own frame, so
/// it hands the layer to the window instead, the way the web portals one to
/// the document's body.
@MainActor
public final class OverlayStack: ObservableObject {
  public struct Layer: Identifiable {
    public let id: UUID
    let content: AnyView
  }

  @Published public private(set) var layers: [Layer] = []

  public init() {}

  /// Shows a layer, or replaces the one already shown under this id.
  public func show(_ id: UUID, _ content: AnyView) {
    let layer = Layer(id: id, content: content)
    if let index = layers.firstIndex(where: { $0.id == id }) {
      layers[index] = layer
    } else {
      layers.append(layer)
    }
  }

  public func hide(_ id: UUID) {
    layers.removeAll { $0.id == id }
  }
}

private struct OverlayStackKey: EnvironmentKey {
  static let defaultValue: OverlayStack? = nil
}

/// Closes the dialog or drawer the view is drawn in.
public struct CloseOverlayAction {
  let action: () -> Void

  public init(_ action: @escaping () -> Void) {
    self.action = action
  }

  public func callAsFunction() { action() }
}

private struct CloseOverlayKey: EnvironmentKey {
  static let defaultValue: CloseOverlayAction? = nil
}

public extension EnvironmentValues {
  /// The window's overlay stack, when it has one.
  var overlayStack: OverlayStack? {
    get { self[OverlayStackKey.self] }
    set { self[OverlayStackKey.self] = newValue }
  }

  /// Closes the dialog or drawer this view is drawn in; nil outside one.
  var closeOverlay: CloseOverlayAction? {
    get { self[CloseOverlayKey.self] }
    set { self[CloseOverlayKey.self] = newValue }
  }
}

public extension View {
  /// Makes this view — the window's content — the one dialogs, drawers and
  /// toasts are drawn over.
  func overlayHost() -> some View {
    modifier(OverlayHost())
  }

  /// Presents a dialog over the window, on the scrim, while `isPresented`
  /// holds. A press on the scrim or Escape dismisses it unless
  /// `dismissible` is false; a view inside can close it through
  /// `\.closeOverlay`.
  func dialog<Panel: View>(
    isPresented: Binding<Bool>,
    dismissible: Bool = true,
    @ViewBuilder content: @escaping () -> Panel
  ) -> some View {
    modifier(
      Presenting(isPresented: isPresented, dismissible: dismissible) { visibility, close in
        DialogLayer(
          visibility: visibility,
          dismissible: dismissible,
          close: close,
          content: content
        )
      }
    )
  }

  /// Presents a drawer over the window, from `side`, on a scrim that
  /// dismisses it.
  func drawer<Panel: View>(
    isPresented: Binding<Bool>,
    dismissible: Bool = true,
    @ViewBuilder content: @escaping () -> Panel
  ) -> some View {
    modifier(
      Presenting(isPresented: isPresented, dismissible: dismissible) { visibility, close in
        DrawerLayer(
          visibility: visibility,
          dismissible: dismissible,
          close: close,
          content: content
        )
      }
    )
  }
}

/// Owns the window's ``OverlayStack`` without publishing layer mutations to
/// ``OverlayHost`` itself, so opening or closing a dialog, drawer or toast
/// only re-evaluates ``OverlayLayers`` instead of the entire window content.
@MainActor
private final class OverlayStackHolder: ObservableObject {
  let stack = OverlayStack()
}

private struct OverlayHost: ViewModifier {
  @StateObject private var holder = OverlayStackHolder()

  func body(content: Content) -> some View {
    content
      .environment(\.overlayStack, holder.stack)
      .overlay {
        OverlayLayers(stack: holder.stack)
      }
  }
}

private struct OverlayLayers: View {
  @ObservedObject var stack: OverlayStack

  var body: some View {
    if !stack.layers.isEmpty {
      ZStack {
        ForEach(stack.layers) { layer in layer.content }
      }
    }
  }
}

@MainActor
private final class OverlayVisibility: ObservableObject {
  @Published var visible = false
}

private struct DialogLayer<Panel: View>: View {
  @ObservedObject var visibility: OverlayVisibility
  let dismissible: Bool
  let close: () -> Void
  let content: () -> Panel

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @Environment(\.accessibilityReduceTransparency) private var systemReduceTransparency

  var body: some View {
    let vars = theme.vars
    let scrimOpacity = DialogScrim<EmptyView>.resolvedOpacity(
      baseAlpha: Double(vars.dialogScrimAlpha),
      reduceTransparency: accessibilityPreferences.reduceTransparency || systemReduceTransparency
    )
    ZStack {
      vars.dialogScrimColor
        .opacity(scrimOpacity)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture { if dismissible { close() } }
        .opacity(visibility.visible ? 1 : 0)
        .transition(.opacity.animation(vars.motion))
        .animation(vars.motion, value: visibility.visible)
      content()
        .padding(vars.spacing6)
        .opacity(visibility.visible ? 1 : 0)
        .scaleEffect(visibility.visible ? 1 : vars.dialogTransitionScale)
        .transition(
          .opacity.combined(with: .scale(scale: vars.dialogTransitionScale)).animation(vars.motion)
        )
        .animation(vars.motion, value: visibility.visible)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .allowsHitTesting(visibility.visible)
  }
}

private struct DrawerLayer<Panel: View>: View {
  @ObservedObject var visibility: OverlayVisibility
  let dismissible: Bool
  let close: () -> Void
  let content: () -> Panel

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @Environment(\.accessibilityReduceTransparency) private var systemReduceTransparency

  var body: some View {
    let vars = theme.vars
    let scrimOpacity = DialogScrim<EmptyView>.resolvedOpacity(
      baseAlpha: Double(vars.dialogScrimAlpha),
      reduceTransparency: accessibilityPreferences.reduceTransparency || systemReduceTransparency
    )
    ZStack {
      vars.dialogScrimColor
        .opacity(scrimOpacity)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture { if dismissible { close() } }
        .opacity(visibility.visible ? 1 : 0)
        .transition(.opacity.animation(vars.motion))
        .animation(vars.motion, value: visibility.visible)
      content()
        .opacity(visibility.visible ? 1 : 0)
        .transition(.opacity.animation(vars.motion))
        .animation(vars.motion, value: visibility.visible)
    }
    .allowsHitTesting(visibility.visible)
  }
}

/// Compare the theme and presentation together, then pass the new snapshot
/// into onChange. Reading the modifier's captured environment there can
/// otherwise replay the previous render's values into the portal. A theme's
/// equality covers its name, sizing and the metrics it was resolved against.
private struct OverlayScope: Equatable {
  let theme: Theme
  let presentation: MenuPresentation
  let surfaceMaterial: SurfaceMaterial
  let iconSet: IconSet
  let accessibilityPrefs: AccessibilityDisplayPreferences
  let locale: Locale
}

@MainActor
private final class PortalLayerBox: ObservableObject {
  @Published var tick: UInt64 = 0
  var render: (() -> AnyView)?
}

private struct PortalLayerView: View {
  @ObservedObject var box: PortalLayerBox

  var body: some View {
    let _ = box.tick
    box.render?()
  }
}

private struct Presenting<Layer: View>: ViewModifier {
  @Binding var isPresented: Bool
  let dismissible: Bool
  let layer: (_ visibility: OverlayVisibility, _ close: @escaping () -> Void) -> Layer

  @Environment(\.overlayStack) private var stack
  @Environment(\.theme) private var theme
  @Environment(\.menuPresentation) private var presentation
  @Environment(\.surfaceMaterial) private var surfaceMaterial
  @Environment(\.iconSet) private var iconSet
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPrefs
  @Environment(\.locale) private var locale
  @State private var id = UUID()
  @State private var box = PortalLayerBox()
  @StateObject private var visibility = OverlayVisibility()
  @State private var transitionTask: Task<Void, Never>?

  func body(content: Content) -> some View {
    let binding = $isPresented
    let close = { binding.wrappedValue = false }
    box.render = { AnyView(layer(visibility, close)) }
    if isPresented && visibility.visible {
      // Notify the portal after the current SwiftUI update has finished.
      Task { @MainActor [weak box] in
        box?.tick &+= 1
      }
    }
    return content
      .onAppear { sync(isPresented) }
      .onChange(of: isPresented) { sync($0) }
      .onChange(
        of: OverlayScope(
          theme: theme,
          presentation: presentation,
          surfaceMaterial: surfaceMaterial,
          iconSet: iconSet,
          accessibilityPrefs: accessibilityPrefs,
          locale: locale
        )
      ) { scope in
        if isPresented { sync(true, scope: scope) }
      }
      .onDisappear {
        transitionTask?.cancel()
        transitionTask = nil
        visibility.visible = false
        stack?.hide(id)
      }
  }

  private func sync(_ shown: Bool, scope: OverlayScope? = nil) {
    let scope =
      scope
      ?? OverlayScope(
        theme: theme,
        presentation: presentation,
        surfaceMaterial: surfaceMaterial,
        iconSet: iconSet,
        accessibilityPrefs: accessibilityPrefs,
        locale: locale
      )
    let resolved = scope.theme
    guard let stack else { return }
    transitionTask?.cancel()
    transitionTask = nil
    guard shown else {
      guard visibility.visible else {
        stack.hide(id)
        return
      }
      visibility.visible = false
      let durationNs = UInt64(max(0.05, resolved.vars.motionDuration + 0.03) * 1_000_000_000)
      let layerID = id
      transitionTask = Task { @MainActor in
        try? await Task.sleep(nanoseconds: durationNs)
        guard !Task.isCancelled else { return }
        stack.hide(layerID)
      }
      return
    }
    visibility.visible = true
    let binding = $isPresented
    let close = { binding.wrappedValue = false }
    box.render = { AnyView(layer(visibility, close)) }
    let drawn = PortalLayerView(box: box)
      .environment(\.theme, resolved)
      .font(resolved.vars.bodyMedium.font)
      .environment(\.colorScheme, resolved.colorScheme)
      .environment(\.locale, scope.locale)
      .menuPresentation(scope.presentation)
      .surfaceMaterial(scope.surfaceMaterial)
      .environment(\.iconSet, scope.iconSet)
      .environment(\.accessibilityDisplayPreferences, scope.accessibilityPrefs)
      .environment(\.closeOverlay, CloseOverlayAction(close))
    #if os(macOS)
      stack.show(id, AnyView(drawn.onExitCommand { if dismissible { close() } }))
    #else
      stack.show(id, AnyView(drawn))
    #endif
  }
}

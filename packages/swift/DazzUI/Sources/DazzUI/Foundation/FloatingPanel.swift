import NativeAPI
import SwiftUI

extension SwiftUI.View {
  /// Hosts a sheet above the anchor, keeping nested panels outside clipping containers.
  /// NativeAPI handles window ownership and dismissal. The shadow stays inside
  /// the overlay's transparent margin and is excluded from placement calculations.
  public func floatingPanel<Panel: SwiftUI.View>(
    isPresented: Binding<Bool>,
    side: PopoverSide = .bottom,
    align: PopoverAlign = .start,
    gap: CGFloat,
    modal: Bool,
    @ViewBuilder panel: @escaping (_ anchor: CGSize) -> Panel
  ) -> some SwiftUI.View {
    modifier(
      FloatingPanelModifier(
        isPresented: isPresented,
        side: side,
        align: align,
        gap: gap,
        modal: modal,
        panel: panel
      )
    )
  }

  /// A floating sheet whose content does not depend on the anchor's size.
  public func floatingPanel<Panel: SwiftUI.View>(
    isPresented: Binding<Bool>,
    side: PopoverSide = .bottom,
    align: PopoverAlign = .start,
    gap: CGFloat,
    modal: Bool,
    @ViewBuilder panel: @escaping () -> Panel
  ) -> some SwiftUI.View {
    floatingPanel(
      isPresented: isPresented,
      side: side,
      align: align,
      gap: gap,
      modal: modal,
      panel: { _ in panel() }
    )
  }
}

struct FloatingPanelModifier<Panel: SwiftUI.View>: ViewModifier {
  @Binding var isPresented: Bool
  let side: PopoverSide
  let align: PopoverAlign
  let gap: CGFloat
  let modal: Bool
  var tooltip = false
  let panel: (CGSize) -> Panel

  @Environment(\.theme) private var theme
  @Environment(\.menuPresentation) private var presentation
  @Environment(\.surfaceMaterial) private var surfaceMaterial
  @Environment(\.iconSet) private var iconSet
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPrefs
  @State private var useFallback = false
  @State private var anchorSize: CGSize = .zero

  func body(content: Content) -> some SwiftUI.View {
    content
      .background {
        if isPresented {
          GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            let shadows = theme.vars.shadowMd
            let inset = tooltip ? theme.vars.spacing3 : shadows.map {
              $0.blur + $0.spread + max(abs($0.x), abs($0.y))
            }.max() ?? 0
            PanelPortal(
              frame: frame, side: side, align: align, gap: gap, inset: inset,
              tooltip: tooltip, modal: modal, dismiss: { isPresented = false },
              fallback: { anchorSize = frame.size; useFallback = true },
              mounted: { if useFallback { useFallback = false } },
              panel: AnyView(
                panel(proxy.size)
                  .font(theme.vars.bodyMedium.font)
                  .environment(\.theme, theme)
                  .environment(\.colorScheme, theme.colorScheme)
                  .menuPresentation(presentation)
                  .surfaceMaterial(surfaceMaterial)
                  .environment(\.iconSet, iconSet)
                  .environment(\.accessibilityDisplayPreferences, accessibilityPrefs)
              )
            )
          }
        }
      }
      // Hosts without NativeOverlay still need outside-click and Escape dismissal.
      .popover(
        isPresented: Binding(
          get: { useFallback && isPresented && !tooltip },
          set: { if !$0 && useFallback { isPresented = false } }
        ),
        attachmentAnchor: .point(align == .center ? .center : align == .end ? .bottomTrailing : .topLeading),
        arrowEdge: side == .top ? .bottom : side == .leading ? .trailing : side == .trailing ? .leading : .top
      ) {
        panel(anchorSize).fixedSize().font(theme.vars.bodyMedium.font)
      }
      .anchored(side, align, gap: gap) {
        if useFallback && isPresented && tooltip {
          panel(anchorSize).fixedSize().allowsHitTesting(false)
        }
      }
      .zIndex(useFallback && isPresented && tooltip ? 1 : 0)
      .onChange(of: isPresented) { if !$0 { useFallback = false } }
  }
}

/// Each new panel value carries a fresh view builder, even if geometry did not change.
private final class PanelRevision: Equatable {
  static func == (lhs: PanelRevision, rhs: PanelRevision) -> Bool { lhs === rhs }
}

private struct PanelPortal: SwiftUI.View {
  let frame: CGRect
  let side: PopoverSide
  let align: PopoverAlign
  let gap: CGFloat
  let inset: CGFloat
  let tooltip: Bool
  let modal: Bool
  let dismiss: () -> Void
  let fallback: () -> Void
  let mounted: () -> Void
  let panel: AnyView

  @Environment(\.dazzWindow) private var window
  @StateObject private var anchor = HostWindowAnchor()
  @State private var presenter = PanelPresenter()
  private let revision = PanelRevision()

  var body: some SwiftUI.View {
    let parent = anchor.window ?? window
    SwiftUI.Color.clear
      .nativeWindowAnchor(anchor)
      .task(id: revision) {
        guard !Task.isCancelled else { return }
        update(parent)
      }
      .onChange(of: parent?.id) { _ in update(parent) }
      .onDisappear { presenter.close() }
  }

  private func update(_ window: NativeAPI.Window?) {
    guard let parent = window ?? anchor.window else {
      presenter.close()
      fallback()
      return
    }
    let rect = anchor.clientRect() ?? NativeAPI.Rectangle(
      x: frame.minX, y: frame.minY, width: frame.width, height: frame.height)
    let placement = NativeMenuSession.placement(
      side: side, align: align == .start ? .start : align == .center ? .center : .end)
    presenter.update(
      parent: parent, anchor: rect, placement: placement, gap: gap, inset: inset,
      tooltip: tooltip, modal: modal, dismiss: dismiss, fallback: fallback, panel: panel)
    if presenter.isPresented { mounted() }
  }
}

@MainActor
private final class PanelPresenter {
  private var overlay: NativeOverlay?
  var isPresented: Bool { overlay?.isPresented == true }
  private var shield: NativeOverlay?
  private let modalKeys = WindowShortcutRecorder()
  private var parent: NativeAPI.Window?
  private var listener: ListenerId?
  private var size: CGSize = .zero
  private var layout: ((CGSize) -> NativeAPI.Rectangle)?
  private var dismiss: (() -> Void)?

  func update(
    parent: NativeAPI.Window, anchor: NativeAPI.Rectangle, placement: NativeAPI.Placement,
    gap: CGFloat, inset: CGFloat, tooltip: Bool, modal: Bool,
    dismiss: @escaping () -> Void, fallback: () -> Void, panel: AnyView
  ) {
    if self.parent?.id != parent.id || modal != (shield != nil) { close() }
    self.dismiss = dismiss
    self.parent = parent
    layout = { size in
      let rect = parent.clientToScreen(anchor)
      let area = tooltip ? parent.contentBounds : Self.workArea(for: rect, parent: parent)
      let result = PositioningStrategy.computeAnchoredPopupLayout(
        rect, popupSize: .init(width: size.width, height: size.height),
        preferredPlacement: placement, workArea: area, margin: 0, gap: gap)
      return .init(
        x: result.bounds.x - inset, y: result.bounds.y - inset,
        width: size.width + 2 * inset, height: size.height + 2 * inset)
    }
    let content = panel.fixedSize()
      .background {
        GeometryReader { [weak self] proxy in
          SwiftUI.Color.clear
            .onAppear { self?.measure(proxy.size) }
            .onChange(of: proxy.size) { self?.measure($0) }
        }
      }
      .padding(inset)
    if let overlay {
      overlay.updateContent { content }
      place()
      return
    }

    // Modal panels intercept presses and scrolling over the underlying window.
    if modal {
      guard let shield = NativeOverlay.present(
        parent: parent,
        configuration: .init(frame: parent.contentBounds, hasShadow: false),
        content: {
          SwiftUI.Color.clear.contentShape(SwiftUI.Rectangle()).onTapGesture(perform: dismiss)
        }
      ) else {
        close()
        fallback()
        return
      }
      self.shield = shield
      // The non-activating shield leaves the editor focused. Block typing
      // there while allowing system shortcuts and NativeAPI's Escape handler.
      modalKeys.start(in: parent, stopOnBlur: false) { action in
        if NativeMenuSession.isTracking { return .passThrough }
        switch action {
        case .cancel, .other(_, false, _, _): return .passThrough
        case .recorded(let key) where key.modifiers.contains(.meta): return .passThrough
        default: return .consume
        }
      }
    }
    let origin = parent.clientToScreen(anchor)
    let config = NativeOverlayConfiguration(
      frame: .init(x: origin.x, y: origin.y, width: 1, height: 1),
      ignoresMouseEvents: tooltip, isFocusable: !tooltip && !modal, hasShadow: false,
      enablesInactiveHover: !tooltip, lightDismiss: !tooltip)
    overlay = NativeOverlay.present(
      parent: shield?.window ?? parent, configuration: config,
      onClose: { [weak self] in self?.didClose() }
    ) { content }
    guard overlay != nil else {
      close()
      fallback()
      return
    }
    // Keep the provisional frame invisible until SwiftUI has measured the content.
    overlay?.window?.setOpacity(0)
    listener = parent.addListener { [weak self] event in
      switch event {
      case .moved, .resized, .scaleFactorChanged: self?.place()
      case .closed: self?.didClose()
      default: break
      }
    }
    place()
  }

  private static func workArea(
    for rect: NativeAPI.Rectangle, parent: NativeAPI.Window
  ) -> NativeAPI.Rectangle {
    let x = rect.x + rect.width / 2
    let y = rect.y + rect.height / 2
    return DisplayManager.shared.getAll().first { display in
      let p = display.position
      let s = display.size
      return x >= p.x && x < p.x + s.width && y >= p.y && y < p.y + s.height
    }?.workArea ?? parent.contentBounds
  }

  private func measure(_ measured: CGSize) {
    let next = CGSize(width: measured.width.rounded(.up), height: measured.height.rounded(.up))
    guard size != next else { return }
    size = next
    Task { @MainActor [weak self] in self?.place() }
  }

  private func place() {
    guard let overlay, let layout, size.width > 0, size.height > 0 else { return }
    if let shield, let parent {
      var config = shield.configuration
      config.frame = parent.contentBounds
      if config != shield.configuration { shield.update(configuration: config) }
    }
    var config = overlay.configuration
    config.frame = layout(size)
    if config != overlay.configuration { overlay.update(configuration: config) }
    if overlay.window?.opacity == 0 { overlay.window?.setOpacity(1) }
  }

  private func didClose() {
    let notify = dismiss
    close()
    notify?()
  }

  func close() {
    dismiss = nil
    modalKeys.stop()
    if let listener { _ = parent?.removeListener(listener) }
    listener = nil
    parent = nil
    layout = nil
    size = .zero
    let panel = overlay
    overlay = nil
    panel?.close()
    shield?.close()
    shield = nil
  }
}

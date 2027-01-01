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
  @State private var presenter = NativePanelPresenter(
    shouldBypassModalKeyBlocking: { NativeMenuSession.isTracking }
  )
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

/// The menu a right-click opens, over the thing that was clicked.
///
/// It is the same menu a button opens — the panel and the rows are
/// ``MenuSheet`` and ``MenuRow``, so this shares the drawing rather than
/// resembling it. What is its own is where it opens: at the pointer rather
/// than against a trigger's edge.
///
/// The secondary click is caught here so the popup follows the subtree's
/// `menuPresentation`: DazzUI's sheet by default, or the platform's native menu in native
/// mode. Every affordance in a context menu must also be reachable
/// somewhere a pointer can see: a right-click is a shortcut, never the only
/// door.
import SwiftUI

import class NativeAPI.HostWindowAnchor
import typealias NativeAPI.ListenerId
import class NativeAPI.View
import class NativeAPI.Window

public struct ContextMenu<Content: SwiftUI.View>: SwiftUI.View {
  public var items: [MenuItem]
  /// Which colour ramp the row wash resolves against.
  public var tint: Tint
  /// The region that opens the menu. It is drawn as given — the catcher sits
  /// behind it — so a row, a card or a canvas keeps its own layout.
  @ViewBuilder public var content: () -> Content

  @Environment(\.menuPresentation) private var presentation
  @State private var open = false
  @State private var at: CGPoint = .zero

  public init(
    items: [MenuItem],
    tint: Tint = .neutral,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.items = items
    self.tint = tint
    self.content = content
  }

  public var body: some SwiftUI.View {
    content()
      .background {
        SecondaryClickCatcher { point in
          at = point
          open = true
        }
      }
      .overlay(alignment: .topLeading) {
        if open && !presentation.usesNativeMenus {
          Color.clear.frame(width: 1, height: 1)
            .floatingPanel(isPresented: $open, gap: 0, modal: true) {
              MenuSheet { MenuRows(items: items, tint: tint) { open = false } }
            }
            .offset(x: at.x, y: at.y)
        }
      }
      .nativeMenu(
        isPresented: $open,
        hasEntries: !items.isEmpty,
        entries: { items.map(NativeMenuEntry.item) },
        point: at
      )
  }
}

private struct SecondaryClickCatcher: SwiftUI.View {
  let onSecondaryClick: (CGPoint) -> Void
  @Environment(\.dazzWindow) private var window
  @StateObject private var anchor = HostWindowAnchor()
  @State private var listener: (view: NativeAPI.View, id: ListenerId)?

  var body: some SwiftUI.View {
    GeometryReader { proxy in
      let frame = proxy.frame(in: .global)
      let target = anchor.window ?? window
      Color.clear
        .nativeWindowAnchor(anchor)
        .onAppear { listen(in: target, frame: frame) }
        .onChange(of: target?.id) { _ in listen(in: target, frame: frame) }
        .onChange(of: frame) { listen(in: target, frame: $0) }
        .onDisappear { stop() }
    }
  }

  private func listen(in target: NativeAPI.Window?, frame: CGRect) {
    stop()
    guard let view = target?.contentView else { return }
    let id = view.addListener { event in
      guard case .pointer(_, .secondaryDown, let x, let y, _, _) = event else { return }
      let rect = anchor.clientRect()
      let bounds = rect.map { CGRect(x: $0.x, y: $0.y, width: $0.width, height: $0.height) } ?? frame
      guard bounds.contains(CGPoint(x: x, y: y)) else { return }
      onSecondaryClick(CGPoint(x: x - bounds.minX, y: y - bounds.minY))
    }
    listener = (view, id)
  }

  private func stop() {
    guard let listener else { return }
    _ = listener.view.removeListener(listener.id)
    listener.view.dispose()
    self.listener = nil
  }
}

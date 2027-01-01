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
import NativeAPI
import SwiftUI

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
      .onSecondaryClick { point in
        at = point
        open = true
      }
      .overlay(alignment: .topLeading) {
        if open && !presentation.usesNativeMenus {
          SwiftUI.Color.clear.frame(width: 1, height: 1)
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

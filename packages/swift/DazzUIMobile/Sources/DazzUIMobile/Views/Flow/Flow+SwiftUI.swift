#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension Flow: SwiftUI.View {
  public var body: some SwiftUI.View {
    MobileFlowLayout(horizontal: CGFloat(horizontalSpacing), vertical: CGFloat(verticalSpacing)) {
      content
    }
  }
}

struct MobileFlowLayout: Layout {
  let horizontal: CGFloat
  let vertical: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    arrange(width: proposal.width, subviews: subviews)
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    _ = arrange(width: bounds.width, subviews: subviews) { view, point, size in
      view.place(
        at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y),
        anchor: .topLeading,
        proposal: ProposedViewSize(size)
      )
    }
  }

  private func arrange(
    width: CGFloat?, subviews: Subviews,
    place: ((LayoutSubview, CGPoint, CGSize) -> Void)? = nil
  ) -> CGSize {
    let limit = width ?? .infinity
    var x: CGFloat = 0
    var y: CGFloat = 0
    var lineHeight: CGFloat = 0
    var usedWidth: CGFloat = 0
    for view in subviews {
      var size = view.sizeThatFits(.unspecified)
      if size.width > limit {
        size = view.sizeThatFits(ProposedViewSize(width: limit, height: nil))
      }
      if x > 0 && x + size.width > limit {
        x = 0
        y += lineHeight + vertical
        lineHeight = 0
      }
      place?(view, CGPoint(x: x, y: y), size)
      usedWidth = max(usedWidth, x + size.width)
      x += size.width + horizontal
      lineHeight = max(lineHeight, size.height)
    }
    return CGSize(width: usedWidth, height: y + lineHeight)
  }
}
#endif

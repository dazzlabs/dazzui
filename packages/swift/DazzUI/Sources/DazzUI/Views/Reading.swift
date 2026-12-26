import SwiftUI

extension View {
  @ViewBuilder
  func readingColumn(_ width: CGFloat?) -> some View {
    if let width {
      self.frame(maxWidth: width, alignment: .leading).frame(maxWidth: .infinity)
    } else {
      self
    }
  }
}

// Find the narrowest width that preserves the native line count. Only short
// headings take this path. Body text keeps SwiftUI's native line breaking.
struct BalancedHeading: Layout {
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let text = subviews[0]
    let fitted = text.sizeThatFits(proposal)
    let single = text.sizeThatFits(.unspecified).height
    guard let width = proposal.width, width.isFinite, width > 0,
      fitted.height > single, fitted.height <= 3 * single
    else { return fitted }
    var low: CGFloat = 0
    var high = width
    for _ in 0..<10 {
      let mid = (low + high) / 2
      if text.sizeThatFits(.init(width: mid, height: nil)).height > fitted.height {
        low = mid
      } else {
        high = mid
      }
    }
    return CGSize(width: high, height: fitted.height)
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: .init(bounds.size))
  }
}

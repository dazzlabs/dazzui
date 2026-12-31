import SwiftUI

/// Lays out children left to right, wrapping onto new runs when a child would
/// exceed the proposed width.
public struct WrappingLayout: Layout {
  /// Horizontal gap between consecutive items in a run.
  public var spacing: CGFloat
  /// Vertical gap between consecutive runs.
  public var lineSpacing: CGFloat
  /// Vertical alignment of items within each run.
  public var alignment: VerticalAlignment

  public init(
    spacing: CGFloat = 4,
    lineSpacing: CGFloat? = nil,
    alignment: VerticalAlignment = .top
  ) {
    self.spacing = spacing
    self.lineSpacing = lineSpacing ?? spacing
    self.alignment = alignment
  }

  public func sizeThatFits(
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) -> CGSize {
    let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
    let maxWidth = Self.resolvedMaxWidth(proposal.width)
    let runs = Self.arrange(sizes: sizes, maxWidth: maxWidth, spacing: spacing)
    return Self.measuredSize(
      runs: runs,
      proposedWidth: proposal.width,
      lineSpacing: lineSpacing
    )
  }

  public func placeSubviews(
    in bounds: CGRect,
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) {
    let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
    let runs = Self.arrange(sizes: sizes, maxWidth: bounds.width, spacing: spacing)
    let horizontalGap = max(0, spacing.isFinite ? spacing : 0)
    let verticalGap = max(0, lineSpacing.isFinite ? lineSpacing : 0)

    var y = bounds.minY
    for run in runs {
      var x = bounds.minX
      for item in run.items {
        let itemY = y + Self.verticalOffset(itemHeight: item.size.height, runHeight: run.height, alignment: alignment)
        subviews[item.index].place(
          at: CGPoint(x: x, y: itemY),
          anchor: .topLeading,
          proposal: ProposedViewSize(item.size)
        )
        x += item.size.width + horizontalGap
      }
      y += run.height + verticalGap
    }
  }

  // MARK: - Pure geometry helpers

  internal struct RunItem: Equatable {
    let index: Int
    let size: CGSize
  }

  internal struct Run: Equatable {
    var items: [RunItem] = []
    var width: CGFloat = 0
    var height: CGFloat = 0
  }

  internal static func resolvedMaxWidth(_ proposedWidth: CGFloat?) -> CGFloat {
    if let proposedWidth, proposedWidth.isFinite {
      return max(0, proposedWidth)
    }
    return .greatestFiniteMagnitude
  }

  internal static func arrange(
    sizes: [CGSize],
    maxWidth: CGFloat,
    spacing: CGFloat
  ) -> [Run] {
    let limit = maxWidth.isFinite ? max(0, maxWidth) : .greatestFiniteMagnitude
    let gap = max(0, spacing.isFinite ? spacing : 0)
    var runs: [Run] = []
    var current = Run()

    for (index, rawSize) in sizes.enumerated() {
      let size = CGSize(
        width: rawSize.width.isFinite ? max(0, rawSize.width) : 0,
        height: rawSize.height.isFinite ? max(0, rawSize.height) : 0
      )
      let nextWidth = current.items.isEmpty ? size.width : current.width + gap + size.width
      if !current.items.isEmpty && nextWidth > limit {
        runs.append(current)
        current = Run(items: [RunItem(index: index, size: size)], width: size.width, height: size.height)
      } else {
        current.items.append(RunItem(index: index, size: size))
        current.width = nextWidth
        current.height = max(current.height, size.height)
      }
    }

    if !current.items.isEmpty {
      runs.append(current)
    }
    return runs
  }

  internal static func measuredSize(
    runs: [Run],
    proposedWidth: CGFloat?,
    lineSpacing: CGFloat
  ) -> CGSize {
    let verticalGap = max(0, lineSpacing.isFinite ? lineSpacing : 0)
    let widestRun = runs.map(\.width).max() ?? 0
    let width: CGFloat
    if let proposedWidth, proposedWidth.isFinite {
      width = max(0, proposedWidth)
    } else {
      width = widestRun
    }
    let height =
      runs.map(\.height).reduce(0, +) + CGFloat(max(0, runs.count - 1)) * verticalGap
    return CGSize(width: width, height: height)
  }

  internal static func verticalOffset(
    itemHeight: CGFloat,
    runHeight: CGFloat,
    alignment: VerticalAlignment
  ) -> CGFloat {
    let slack = max(0, runHeight - itemHeight)
    if alignment == .center {
      return slack / 2
    }
    if alignment == .bottom {
      return slack
    }
    return 0
  }
}

/// Shrinks a single child to its natural single-line width when that fits
/// within `maxWidth`, and wraps it cleanly at `min(proposedWidth, maxWidth)`
/// once it grows wider.
public struct MaxWidthLayout: Layout {
  /// Maximum width ceiling in points.
  public var maxWidth: CGFloat

  public init(maxWidth: CGFloat) {
    self.maxWidth = maxWidth
  }

  public func sizeThatFits(
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) -> CGSize {
    guard let child = subviews.first else { return .zero }
    let limit = Self.resolvedLimit(proposedWidth: proposal.width, maxWidth: maxWidth)
    let natural = child.sizeThatFits(.unspecified)
    if natural.width <= limit {
      return natural
    }
    return child.sizeThatFits(ProposedViewSize(width: limit, height: nil))
  }

  public func placeSubviews(
    in bounds: CGRect,
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) {
    subviews.first?.place(
      at: bounds.origin,
      anchor: .topLeading,
      proposal: ProposedViewSize(width: bounds.width, height: bounds.height)
    )
  }

  internal static func resolvedLimit(proposedWidth: CGFloat?, maxWidth: CGFloat) -> CGFloat {
    let safeMax = maxWidth.isFinite ? max(0, maxWidth) : .greatestFiniteMagnitude
    if let proposedWidth, proposedWidth.isFinite, proposedWidth > 0 {
      return min(proposedWidth, safeMax)
    }
    return safeMax
  }
}

/// Lays its single child out at least `minHeight` tall — and unlike
/// `.frame(minHeight:)` inside a `ScrollView`, actively proposes that height
/// so stretching children take up available slack while taller content still
/// expands naturally and scrolls.
public struct FillHeightLayout: Layout {
  /// Minimum height in points proposed to the child.
  public var minHeight: CGFloat

  public init(minHeight: CGFloat) {
    self.minHeight = minHeight
  }

  public func sizeThatFits(
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) -> CGSize {
    guard let child = subviews.first else { return .zero }
    let natural = child.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
    return Self.resolvedSize(
      proposedWidth: proposal.width,
      natural: natural,
      minHeight: minHeight
    )
  }

  public func placeSubviews(
    in bounds: CGRect,
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout ()
  ) {
    subviews.first?.place(
      at: bounds.origin,
      anchor: .topLeading,
      proposal: ProposedViewSize(width: bounds.width, height: bounds.height)
    )
  }

  internal static func resolvedSize(
    proposedWidth: CGFloat?,
    natural: CGSize,
    minHeight: CGFloat
  ) -> CGSize {
    let safeMin = minHeight.isFinite ? max(0, minHeight) : 0
    let width: CGFloat
    if let proposedWidth, proposedWidth.isFinite {
      width = max(0, proposedWidth)
    } else {
      width = natural.width.isFinite ? max(0, natural.width) : 0
    }
    let naturalHeight = natural.height.isFinite ? max(0, natural.height) : 0
    return CGSize(width: width, height: max(naturalHeight, safeMin))
  }
}

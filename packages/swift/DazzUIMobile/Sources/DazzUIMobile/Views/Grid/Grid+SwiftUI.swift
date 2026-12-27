#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension ColumnGrid: SwiftUI.View {
  public var body: some SwiftUI.View {
    let gridColumns = Array(
      repeating: GridItem(.flexible(), spacing: CGFloat(spacing)),
      count: columns
    )
    LazyVGrid(columns: gridColumns, spacing: CGFloat(spacing)) {
      content
    }
    .environment(\.mobileInsideList, false)
  }
}

extension AdaptiveGrid: SwiftUI.View {
  public var body: some SwiftUI.View {
    AdaptiveGridBody(minColumnWidth: minColumnWidth, spacing: spacing, content: content)
  }
}

private struct AdaptiveGridBody<Content: SwiftUI.View>: SwiftUI.View {
  let minColumnWidth: Double
  let spacing: Double
  let content: Content
  @Environment(\.mobileInsideList) private var insideList

  var body: some SwiftUI.View {
    let gridColumns = [
      GridItem(.adaptive(minimum: CGFloat(minColumnWidth)), spacing: CGFloat(spacing)),
    ]
    let gridView = LazyVGrid(columns: gridColumns, spacing: CGFloat(spacing)) {
      content
    }
    .environment(\.mobileInsideList, false)
    if insideList {
      gridView
    } else {
      ScrollView {
        gridView
          .padding(.horizontal, 16)
          .padding(.vertical, 8)
      }
    }
  }
}
#endif

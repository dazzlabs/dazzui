#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension ColumnGrid: View {
  public var body: some View {
    ComposeGridElement(
      columns: columns,
      minColumnWidth: nil,
      spacing: spacing,
      adaptivePadding: false,
      content: content
    )
  }
}

extension AdaptiveGrid: View {
  public var body: some View {
    let fallbackCols = max(1, Int(360.0 / minColumnWidth))
    ComposeGridElement(
      columns: fallbackCols,
      minColumnWidth: minColumnWidth,
      spacing: spacing,
      adaptivePadding: true,
      content: content
    )
  }
}

private struct ComposeGridElement: ComposeElement {
  let columns: Int
  let minColumnWidth: Double?
  let spacing: Double
  let adaptivePadding: Bool
  let content: any ComposeElement

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    let context = ComposeRenderContext.current
    if !context.insideScrollable {
      var mod: ComposeModifier = context.insideColumn
        ? .empty.fillMaxWidth().weight(1)
        : .empty.fillMaxSize()
      if adaptivePadding {
        mod = mod.padding(horizontal: 16, vertical: 8)
      }
      var next = context
      next.insideScrollable = true
      return ComposeRenderContext.$current.withValue(next) {
        SwiftCompose.LazyVerticalGrid(
          columns: columns,
          horizontalSpacing: spacing,
          verticalSpacing: spacing,
          minColumnWidth: minColumnWidth,
          modifier: mod
        ) {
          content
        }.emit(into: builder)
      }
    }

    let childNodes = content.emit(into: builder)
    var rowNodes: [NativeNode] = []
    var idx = 0
    while idx < childNodes.count {
      let end = min(idx + columns, childNodes.count)
      let rowNode = builder.emitNode(
        kindId: ComposeKindID.row,
        props: [NativeProp(propId: ComposePropID.horizontalSpacing, value: .double(spacing))],
        modifiers: ComposeModifier.empty.fillMaxWidth().chain,
        buildChildren: {
          var cells: [NativeNode] = []
          for cellIndex in idx..<end {
            let cell = childNodes[cellIndex]
            cells.append(
              builder.emitNode(
                kindId: ComposeKindID.box,
                props: [],
                modifiers: ComposeModifier.empty.weight(1).chain,
                buildChildren: { [cell] }
              )
            )
          }
          if end - idx < columns {
            for _ in 0..<(columns - (end - idx)) {
              cells.append(
                builder.emitNode(
                  kindId: ComposeKindID.spacer,
                  props: [],
                  modifiers: ComposeModifier.empty.weight(1).chain
                )
              )
            }
          }
          return cells
        }
      )
      rowNodes.append(rowNode)
      idx = end
    }
    return [
      builder.emitNode(
        kindId: ComposeKindID.column,
        props: [NativeProp(propId: ComposePropID.verticalSpacing, value: .double(spacing))],
        modifiers: ComposeModifier.empty.fillMaxWidth().chain,
        buildChildren: { rowNodes }
      )
    ]
  }
}
#endif

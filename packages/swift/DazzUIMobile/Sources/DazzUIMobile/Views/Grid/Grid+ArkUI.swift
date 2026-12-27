#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension ColumnGrid: View {
  public var body: some View {
    ArkUIGridElement(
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
    ArkUIGridElement(
      columns: fallbackCols,
      minColumnWidth: minColumnWidth,
      spacing: spacing,
      adaptivePadding: true,
      content: content
    )
  }
}

private struct ArkUIGridElement: ArkUIElement {
  let columns: Int
  let minColumnWidth: Double?
  let spacing: Double
  let adaptivePadding: Bool
  let content: any ArkUIElement

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    let context = ArkUIRenderContext.current
    if !context.insideList {
      var mod: ArkUIModifier = context.insideColumn
        ? .empty.widthPercent(100).weight(1)
        : .empty.widthPercent(100)
      if adaptivePadding {
        mod = mod.padding(horizontal: 16, vertical: 8)
      }
      var next = context
      next.insideColumn = false
      return ArkUIRenderContext.$current.withValue(next) {
        SwiftArkUI.Grid(
          columns: columns,
          columnsGap: spacing,
          rowsGap: spacing,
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
        kindId: ArkUIKindID.row,
        props: [
          NativeProp(propId: ArkUIPropID.space, value: .double(spacing)),
          NativeProp(propId: ArkUIPropID.alignItems, value: .enumCode(SwiftArkUI.VerticalAlign.top.rawValue)),
        ],
        modifiers: ArkUIModifier.empty.widthPercent(100).chain,
        buildChildren: {
          var cells: [NativeNode] = []
          for cellIndex in idx..<end {
            let cell = childNodes[cellIndex]
            cells.append(
              builder.emitNode(
                kindId: ArkUIKindID.column,
                props: [
                  NativeProp(propId: ArkUIPropID.alignItems, value: .enumCode(SwiftArkUI.HorizontalAlign.start.rawValue)),
                ],
                modifiers: ArkUIModifier.empty.weight(1).chain,
                buildChildren: { [cell] }
              )
            )
          }
          if end - idx < columns {
            for _ in 0..<(columns - (end - idx)) {
              cells.append(
                builder.emitNode(
                  kindId: ArkUIKindID.blank,
                  props: [],
                  modifiers: ArkUIModifier.empty.weight(1).chain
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
        kindId: ArkUIKindID.column,
        props: [
          NativeProp(propId: ArkUIPropID.space, value: .double(spacing)),
          NativeProp(propId: ArkUIPropID.alignItems, value: .enumCode(SwiftArkUI.HorizontalAlign.start.rawValue)),
        ],
        modifiers: ArkUIModifier.empty.widthPercent(100).chain,
        buildChildren: { rowNodes }
      )
    ]
  }
}
#endif

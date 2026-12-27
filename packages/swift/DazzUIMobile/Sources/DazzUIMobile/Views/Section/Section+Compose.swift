#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Section: View {
  public var body: some View {
    ComposeSectionElement(header: header, footer: footer, content: content)
  }
}

private struct ComposeSectionElement: ComposeElement {
  let header: String?
  let footer: String?
  let content: any ComposeElement

  private static let selfOwnedSurfaceKinds: Set<UInt16> = [
    ComposeKindID.card,
    ComposeKindID.lazyColumn,
    ComposeKindID.lazyVerticalGrid,
    ComposeKindID.pullToRefreshBox,
    ComposeKindID.swipeToDismissBox,
  ]

  // A grid inside a scrolling list emits ordinary columns, rows and boxes.
  private static func ownsSurface(_ node: NativeNode) -> Bool {
    if selfOwnedSurfaceKinds.contains(node.kindId) { return true }
    switch node.kindId {
    case ComposeKindID.column, ComposeKindID.row, ComposeKindID.box:
      return node.children.contains(where: ownsSurface)
    default:
      return false
    }
  }

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    let context = ComposeRenderContext.current
    let outerNode = builder.emitNode(
      kindId: ComposeKindID.column,
      props: [NativeProp(propId: ComposePropID.verticalSpacing, value: .double(6))],
      modifiers: ComposeModifier.empty.fillMaxWidth().chain,
      buildChildren: {
        var children: [NativeNode] = []
        if let header, !header.isEmpty {
          children.append(
            contentsOf: SwiftCompose.Text(
              header,
              fontSize: 14,
              fontWeight: .medium,
              color: context.surfaces.onSurfaceVariant,
              modifier: .empty.padding(horizontal: 4, vertical: 4)
            ).emit(into: builder)
          )
        }

        let rawContentNodes = content.emit(into: builder)
        let hasOwnSurface = rawContentNodes.contains(where: Self.ownsSurface)
        let grouped = context.insideScrollable && !rawContentNodes.isEmpty && !hasOwnSurface
        let onlyListRows = grouped && rawContentNodes.allSatisfy { $0.kindId == ComposeKindID.listItem }

        var innerModifier = ComposeModifier.empty.fillMaxWidth()
        if grouped {
          innerModifier = innerModifier.clipRounded(20)
          if !onlyListRows {
            innerModifier = innerModifier.background(context.surfaces.row(dark: context.isDark)).padding(16)
          }
        }
        let innerColumn = builder.emitNode(
          kindId: ComposeKindID.column,
          props: [NativeProp(propId: ComposePropID.verticalSpacing, value: .double(onlyListRows ? 2 : 12))],
          modifiers: innerModifier.chain,
          buildChildren: { rawContentNodes }
        )

        children.append(innerColumn)

        if let footer, !footer.isEmpty {
          children.append(
            contentsOf: SwiftCompose.Text(
              footer,
              fontSize: 12,
              color: context.surfaces.onSurfaceVariant,
              modifier: .empty.padding(horizontal: 4, vertical: 2)
            ).emit(into: builder)
          )
        }
        return children
      }
    )
    return [outerNode]
  }
}
#endif

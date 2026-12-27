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
              fontSize: 13,
              fontWeight: .semiBold,
              color: context.scheme.primary,
              modifier: .empty.padding(horizontal: 4, vertical: 4)
            ).emit(into: builder)
          )
        }

        let rawContentNodes = content.emit(into: builder)
        let hasOwnSurface = rawContentNodes.contains { Self.selfOwnedSurfaceKinds.contains($0.kindId) }
        let grouped = context.insideScrollable && !rawContentNodes.isEmpty && !hasOwnSurface
        let onlyListRows = grouped && rawContentNodes.allSatisfy { $0.kindId == ComposeKindID.listItem }

        let innerModifier = (grouped && !onlyListRows)
          ? ComposeModifier.empty.fillMaxWidth().padding(16).chain
          : ComposeModifier.empty.fillMaxWidth().chain
        let innerColumn = builder.emitNode(
          kindId: ComposeKindID.column,
          props: [NativeProp(propId: ComposePropID.verticalSpacing, value: .double(onlyListRows ? 0 : 8))],
          modifiers: innerModifier,
          buildChildren: { rawContentNodes }
        )

        if grouped {
          let variant: SwiftCompose.CardVariant = onlyListRows ? .outlined : .filled
          let cardNode = builder.emitNode(
            kindId: ComposeKindID.card,
            props: [
              NativeProp(propId: ComposePropID.variant, value: .enumCode(variant.rawValue)),
              NativeProp(propId: ComposePropID.enabled, value: .bool(true)),
            ],
            modifiers: ComposeModifier.empty.fillMaxWidth().chain,
            buildChildren: { [innerColumn] }
          )
          children.append(cardNode)
        } else {
          children.append(innerColumn)
        }

        if let footer, !footer.isEmpty {
          children.append(
            contentsOf: SwiftCompose.Text(
              footer,
              fontSize: 12,
              color: context.scheme.onSurfaceVariant,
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

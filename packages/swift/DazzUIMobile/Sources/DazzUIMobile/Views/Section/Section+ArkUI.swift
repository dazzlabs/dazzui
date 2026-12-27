#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Section: View {
  public var body: some View {
    ArkUISectionElement(header: header, footer: footer, content: content)
  }
}

private struct ArkUISectionElement: ArkUIElement {
  let header: String?
  let footer: String?
  let content: any ArkUIElement

  private static let selfOwnedSurfaceKinds: Set<UInt16> = [
    ArkUIKindID.card,
    ArkUIKindID.list,
    ArkUIKindID.grid,
    ArkUIKindID.listItemGroup,
    ArkUIKindID.refresh,
    ArkUIKindID.swipeRow,
  ]

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    let context = ArkUIRenderContext.current
    if context.insideList {
      let rawContentNodes = content.emit(into: builder)
      let hasOwnSurface = rawContentNodes.contains { Self.selfOwnedSurfaceKinds.contains($0.kindId) }
      let grouped = !rawContentNodes.isEmpty && !hasOwnSurface
      let onlyListRows = grouped && rawContentNodes.allSatisfy { $0.kindId == ArkUIKindID.listItem }

      var modifier = ArkUIModifier.empty
      if grouped {
        modifier = modifier.backgroundColor(context.surfaces.card).borderRadius(16)
        if !onlyListRows { modifier = modifier.padding(16) }
      }
      var props: [NativeProp] = [
        NativeProp(propId: ArkUIPropID.space, value: .double(onlyListRows ? 0 : 8)),
      ]
      if let header {
        props.append(NativeProp(propId: ArkUIPropID.header, value: .string(header)))
      }
      let groupNode = builder.emitNode(
        kindId: ArkUIKindID.listItemGroup,
        props: props,
        modifiers: modifier.chain,
        buildChildren: {
          var groupChildren = rawContentNodes
          if let footer, !footer.isEmpty {
            let footerItem = SwiftArkUI.ListItem {
              SwiftArkUI.Text(
                footer,
                fontSize: 12,
                fontColor: context.scheme.fontSecondary,
                modifier: .empty.padding(horizontal: 4, vertical: 2)
              )
            }.emit(into: builder)
            groupChildren.append(contentsOf: footerItem)
          }
          return groupChildren
        }
      )
      return [groupNode]
    }

    return SwiftArkUI.Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let header, !header.isEmpty {
        SwiftArkUI.Text(
          header,
          fontSize: 14,
          fontWeight: .medium,
          fontColor: context.scheme.fontEmphasize
        )
      }
      content
      if let footer, !footer.isEmpty {
        SwiftArkUI.Text(footer, fontSize: 12, fontColor: context.scheme.fontSecondary)
      }
    }.emit(into: builder)
  }
}
#endif

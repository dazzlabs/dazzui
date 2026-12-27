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

  // A grid in a List lays out its cards in ordinary rows and columns.
  private static func ownsSurface(_ node: NativeNode) -> Bool {
    if selfOwnedSurfaceKinds.contains(node.kindId) { return true }
    switch node.kindId {
    case ArkUIKindID.column, ArkUIKindID.row:
      return node.children.contains(where: ownsSurface)
    default:
      return false
    }
  }

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    let context = ArkUIRenderContext.current
    if context.insideList {
      let rawContentNodes = content.emit(into: builder)
      let hasOwnSurface = rawContentNodes.contains(where: Self.ownsSurface)
      let grouped = !rawContentNodes.isEmpty && !hasOwnSurface
      let onlyListRows = grouped && rawContentNodes.allSatisfy { $0.kindId == ArkUIKindID.listItem }

      var modifier = ArkUIModifier.empty
      if grouped {
        modifier = modifier
          .backgroundColor(context.scheme.compBackgroundTertiary)
          .border(width: 1, color: context.divider)
          .borderRadius(16)
        if !onlyListRows { modifier = modifier.padding(16) }
      }
      var props: [NativeProp] = [
        NativeProp(propId: ArkUIPropID.space, value: .double(onlyListRows ? 0 : 12)),
      ]
      // ArkUI paints the group background behind its header as well as its rows.
      // Keep captions outside filled groups so the card insets apply only to controls.
      var nodes: [NativeNode] = []
      if let header, !header.isEmpty {
        if grouped {
          nodes += caption(header, isHeader: true, context: context, into: builder)
        } else {
          props.append(NativeProp(propId: ArkUIPropID.header, value: .string(header)))
        }
      }
      nodes.append(builder.emitNode(
        kindId: ArkUIKindID.listItemGroup,
        props: props,
        modifiers: modifier.chain,
        buildChildren: {
          guard onlyListRows, rawContentNodes.count > 1 else { return rawContentNodes }
          var rows: [NativeNode] = []
          for row in rawContentNodes {
            if !rows.isEmpty {
              rows += SwiftArkUI.Divider(strokeWidth: 1, color: context.divider).emit(into: builder)
            }
            rows.append(row)
          }
          return rows
        }
      ))
      if let footer, !footer.isEmpty {
        nodes += caption(footer, isHeader: false, context: context, into: builder)
      }
      return nodes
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

  private func caption(
    _ text: String, isHeader: Bool, context: ArkUIRenderContext, into builder: NativeTreeBuilder
  ) -> [NativeNode] {
    SwiftArkUI.ListItem {
      SwiftArkUI.Row(modifier: .empty.widthPercent(100).padding(horizontal: 12)) {
        SwiftArkUI.Text(
          text,
          fontSize: isHeader ? 14 : 12,
          fontWeight: isHeader ? .medium : .normal,
          fontColor: context.scheme.fontSecondary
        )
      }
    }.emit(into: builder)
  }
}
#endif

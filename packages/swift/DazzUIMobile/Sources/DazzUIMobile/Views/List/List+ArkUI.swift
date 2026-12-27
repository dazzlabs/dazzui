#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension List: View {
  public var body: some View {
    ArkUIListElement(spacing: spacing, scrollKey: scrollKey, content: content)
  }
}

private struct ArkUIListElement: ArkUIElement {
  let spacing: Double
  let scrollKey: String?
  let content: any ArkUIElement

  func emit(into builder: NativeTreeBuilder) -> [NativeNode] {
    var next = ArkUIRenderContext.current
    next.insideList = true
    return ArkUIRenderContext.$current.withValue(next) {
      var props: [NativeProp] = [
        NativeProp(propId: ArkUIPropID.space, value: .double(spacing)),
      ]
      if let scrollKey {
        props.append(NativeProp(propId: ArkUIPropID.scrollKey, value: .string(scrollKey)))
      }
      let modifier = ArkUIModifier.empty.padding(horizontal: 16, vertical: 12).chain
      let node = builder.emitNode(
        kindId: ArkUIKindID.list,
        props: props,
        modifiers: modifier,
        buildChildren: {
          let rawNodes = content.emit(into: builder)
          return rawNodes.map { child in
            if child.kindId == ArkUIKindID.listItemGroup
              || child.kindId == ArkUIKindID.listItem
              || child.kindId == ArkUIKindID.swipeRow
            {
              return child
            }
            return builder.emitNode(
              kindId: ArkUIKindID.listItem,
              props: [],
              buildChildren: { [child] }
            )
          }
        }
      )
      return [node]
    }
  }
}
#endif

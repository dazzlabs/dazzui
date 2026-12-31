#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Skeleton: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let fill = context.scheme.compBackgroundSecondary
    let radius = resolvedCornerRadius

    SwiftArkUI.Column(space: spacing, alignItems: .start, modifier: .empty.widthPercent(100)) {
      SwiftArkUI.ArkUIGroup(
        lines.map { fraction in
          SwiftArkUI.Row(
            modifier: .empty
              .widthPercent(fraction * 100)
              .height(lineHeight)
              .backgroundColor(fill)
              .borderRadius(radius)
          ) {
            EmptyArkUIElement()
          }
        }
      )
    }
  }
}
#endif

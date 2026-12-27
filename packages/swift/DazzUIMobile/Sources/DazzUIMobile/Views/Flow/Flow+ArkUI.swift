#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Flow: View {
  public var body: some View {
    SwiftArkUI.Flex(
      wrap: true,
      mainSpace: horizontalSpacing,
      crossSpace: verticalSpacing,
      modifier: .empty.widthPercent(100)
    ) {
      content
    }
  }
}
#endif

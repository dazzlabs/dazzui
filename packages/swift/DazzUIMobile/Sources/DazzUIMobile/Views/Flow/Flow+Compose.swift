#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Flow: View {
  public var body: some View {
    SwiftCompose.FlowRow(
      horizontalSpacing: horizontalSpacing,
      verticalSpacing: verticalSpacing,
      modifier: .empty.fillMaxWidth()
    ) {
      content
    }
  }
}
#endif

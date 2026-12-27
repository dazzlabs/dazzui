#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension VStack: View {
  public var body: some View {
    ComposeScoped({ $0.insideColumn = true }) {
      SwiftCompose.Column(
        verticalSpacing: spacing ?? 8,
        horizontalAlignment: mappedAlignment,
        modifier: .empty.fillMaxWidth()
      ) {
        content
      }
    }
  }

  private var mappedAlignment: SwiftCompose.HorizontalAlignment {
    switch alignment {
    case .leading: return .start
    case .center: return .centerHorizontally
    case .trailing: return .end
    }
  }
}

extension HStack: View {
  public var body: some View {
    SwiftCompose.Row(
      horizontalSpacing: spacing ?? 8,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth()
    ) {
      content
    }
  }
}
#endif

#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension VStack: View {
  public var body: some View {
    ArkUIScoped({ $0.insideColumn = true }) {
      SwiftArkUI.Column(
        space: spacing ?? 8,
        alignItems: mappedAlignment,
        modifier: .empty.widthPercent(100)
      ) {
        content
      }
    }
  }

  private var mappedAlignment: SwiftArkUI.HorizontalAlign {
    switch alignment {
    case .leading: return .start
    case .center: return .center
    case .trailing: return .end
    }
  }
}

extension HStack: View {
  public var body: some View {
    SwiftArkUI.Row(
      space: spacing ?? 8,
      alignItems: .center,
      modifier: .empty.widthPercent(100)
    ) {
      content
    }
  }
}
#endif

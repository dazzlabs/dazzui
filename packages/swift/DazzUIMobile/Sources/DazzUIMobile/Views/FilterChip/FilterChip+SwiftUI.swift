#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension FilterChip: SwiftUI.View {
  public var body: some SwiftUI.View {
    FilterChipBody(label: label, isSelected: isSelected, icon: icon, action: action)
  }
}

private struct FilterChipBody: SwiftUI.View {
  let label: String
  let isSelected: Bool
  let icon: MobileIconName?
  let action: () -> Void
  @Environment(\.mobileIconPack) private var iconPack

  var body: some SwiftUI.View {
    SwiftUI.Toggle(
      isOn: SwiftUI.Binding(get: { isSelected }, set: { if $0 != isSelected { action() } })
    ) {
      SwiftUI.HStack(spacing: 5) {
        if let icon {
          MobileVectorIconView(name: icon, size: 14, pack: iconPack)
            .frame(width: 14, height: 14)
            .accessibilityHidden(true)
        }
        SwiftUI.Text(label)
      }
    }
    .toggleStyle(.button)
    .fixedSize(horizontal: false, vertical: true)
  }
}
#endif

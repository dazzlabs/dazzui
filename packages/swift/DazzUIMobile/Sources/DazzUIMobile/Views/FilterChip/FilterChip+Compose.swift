#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension FilterChip: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    SwiftCompose.FilterChip(
      selected: isSelected,
      label: label,
      enabled: context.isEnabled,
      onClick: action,
      leadingIcon: {
        if let icon {
          composeVectorIcon(icon, size: 16, tone: nil, description: nil, context: context)
        } else {
          EmptyComposeElement()
        }
      }
    )
  }
}
#endif

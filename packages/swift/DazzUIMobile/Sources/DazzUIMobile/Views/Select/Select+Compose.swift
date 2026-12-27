#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension Select: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    ComposeSelectView(
      label: label,
      options: options,
      selection: $selection,
      enabled: context.isEnabled,
      labelColor: context.surfaces.onSurfaceVariant
    )
  }
}

private struct ComposeSelectView: View {
  let label: String
  let options: [String]
  @Binding var selection: Int
  let enabled: Bool
  let labelColor: UInt32
  @State private var isExpanded = false

  var body: some View {
    let choice = MobilePickerSelection(
      count: options.count,
      selected: selection,
      enabled: enabled
    ) { selection = $0 }
    let safeIndex = choice.index ?? 0
    let currentValue = options.isEmpty ? label : options[safeIndex]
    SwiftCompose.Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      if !label.isEmpty {
        SwiftCompose.Text(label, color: labelColor)
      }
      SwiftCompose.DropdownMenu(
        expanded: enabled && !options.isEmpty && isExpanded,
        items: options,
        onSelect: { idx in
          choice.select(idx)
          isExpanded = false
        },
        onDismiss: {
          isExpanded = false
        },
        modifier: .empty.fillMaxWidth()
      ) {
        SwiftCompose.Button(
          currentValue,
          variant: .outlined,
          enabled: enabled && !options.isEmpty,
          modifier: .empty.fillMaxWidth()
        ) {
          guard enabled, !options.isEmpty else { return }
          isExpanded.toggle()
        }
      }
    }
  }
}
#endif

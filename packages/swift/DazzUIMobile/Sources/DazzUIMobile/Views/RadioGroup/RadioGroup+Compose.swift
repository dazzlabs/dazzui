#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension RadioGroup: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let enabled = context.isEnabled
    let choice = MobilePickerSelection(
      count: options.count,
      selected: selection,
      enabled: enabled
    ) { selection = $0 }
    SwiftCompose.Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      if let label, !label.isEmpty {
        SwiftCompose.Text(
          label,
          fontSize: 13,
          fontWeight: .medium,
          color: context.surfaces.onSurfaceVariant
        )
      }
      SwiftCompose.ComposeGroup(
        options.enumerated().map { idx, option in
          var rowMod = ComposeModifier.empty.fillMaxWidth().padding(vertical: 2)
          if enabled {
            rowMod = rowMod.clickable { choice.select(idx) }
          }
          return SwiftCompose.Row(
            horizontalSpacing: 8,
            verticalAlignment: .centerVertically,
            modifier: rowMod
          ) {
            SwiftCompose.RadioButton(
              selected: idx == choice.index,
              enabled: enabled,
              onClick: { choice.select(idx) }
            )
            SwiftCompose.Text(option, modifier: .empty.weight(1))
          }
        }
      )
    }
  }
}
#endif

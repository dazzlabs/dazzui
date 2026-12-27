#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension RadioGroup: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let enabled = context.isEnabled
    let choice = MobilePickerSelection(
      count: items.count,
      selected: selection,
      enabled: enabled,
      disabledIndices: disabledIndices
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
        items.enumerated().map { idx, item in
          let itemEnabled = enabled && !item.isDisabled
          var rowMod = ComposeModifier.empty.fillMaxWidth().padding(vertical: 2)
          if itemEnabled {
            rowMod = rowMod.clickable { choice.select(idx) }
          } else if item.isDisabled && enabled {
            rowMod = rowMod.opacity(0.5)
          }
          return SwiftCompose.Row(
            horizontalSpacing: 8,
            verticalAlignment: .centerVertically,
            modifier: rowMod
          ) {
            SwiftCompose.RadioButton(
              selected: idx == choice.index,
              enabled: itemEnabled,
              onClick: { choice.select(idx) }
            )
            if let subtitle = item.subtitle, !subtitle.isEmpty {
              SwiftCompose.Column(verticalSpacing: 2, modifier: .empty.weight(1)) {
                SwiftCompose.Text(
                  item.title,
                  color: itemEnabled ? nil : context.surfaces.onSurfaceVariant
                )
                SwiftCompose.Text(
                  subtitle,
                  fontSize: 13,
                  color: context.surfaces.onSurfaceVariant
                )
              }
            } else {
              SwiftCompose.Text(
                item.title,
                color: itemEnabled ? nil : context.surfaces.onSurfaceVariant,
                modifier: .empty.weight(1)
              )
            }
          }
        }
      )
    }
  }
}
#endif

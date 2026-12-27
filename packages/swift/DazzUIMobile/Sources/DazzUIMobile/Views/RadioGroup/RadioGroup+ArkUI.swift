#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension RadioGroup: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    let choice = MobilePickerSelection(
      count: items.count,
      selected: selection,
      enabled: enabled,
      disabledIndices: disabledIndices
    ) { selection = $0 }
    let groupName = label ?? options.joined(separator: "_")
    SwiftArkUI.Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let label, !label.isEmpty {
        SwiftArkUI.Text(
          label,
          fontSize: 13,
          fontWeight: .medium,
          fontColor: context.scheme.fontSecondary
        )
      }
      SwiftArkUI.ArkUIGroup(
        items.enumerated().map { idx, item in
          let itemEnabled = enabled && !item.isDisabled
          var rowMod = ArkUIModifier.empty.widthPercent(100).padding(vertical: 4)
          if item.isDisabled && enabled {
            rowMod = rowMod.opacity(0.5)
          }
          return SwiftArkUI.Row(
            space: 10,
            alignItems: .center,
            modifier: rowMod
          ) {
            SwiftArkUI.Radio(
              checked: idx == choice.index,
              value: item.title,
              group: groupName,
              enabled: itemEnabled
            ) { isChecked in
              if isChecked { choice.select(idx) }
            }
            if let subtitle = item.subtitle, !subtitle.isEmpty {
              SwiftArkUI.Column(space: 2, alignItems: .start, modifier: .empty.weight(1)) {
                SwiftArkUI.Text(
                  item.title,
                  fontColor: itemEnabled ? nil : context.scheme.fontTertiary
                )
                SwiftArkUI.Text(
                  subtitle,
                  fontSize: 13,
                  fontColor: context.scheme.fontSecondary
                )
              }
            } else {
              SwiftArkUI.Text(
                item.title,
                fontColor: itemEnabled ? nil : context.scheme.fontTertiary,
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

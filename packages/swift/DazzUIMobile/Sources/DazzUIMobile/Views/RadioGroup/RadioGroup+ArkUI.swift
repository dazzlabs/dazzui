#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension RadioGroup: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    let choice = MobilePickerSelection(
      count: options.count,
      selected: selection,
      enabled: enabled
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
        options.enumerated().map { idx, option in
          SwiftArkUI.Row(
            space: 10,
            alignItems: .center,
            modifier: .empty.widthPercent(100).padding(vertical: 4)
          ) {
            SwiftArkUI.Radio(
              checked: idx == choice.index,
              value: option,
              group: groupName,
              enabled: enabled
            ) { isChecked in
              if isChecked { choice.select(idx) }
            }
            SwiftArkUI.Text(option, modifier: .empty.weight(1))
          }
        }
      )
    }
  }
}
#endif

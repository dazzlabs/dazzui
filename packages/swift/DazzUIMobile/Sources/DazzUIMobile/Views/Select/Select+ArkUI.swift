#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension Select: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    let choice = MobilePickerSelection(
      count: options.count,
      selected: selection,
      enabled: enabled
    ) { selection = $0 }
    let safeIndex = choice.index ?? 0
    SwiftArkUI.Column(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if !label.isEmpty {
        SwiftArkUI.Text(
          label,
          fontSize: 14,
          fontWeight: .medium,
          fontColor: context.scheme.fontSecondary
        )
      }
      SwiftArkUI.Select(
        options: options,
        selectedIndex: safeIndex,
        placeholder: label.isEmpty ? nil : label,
        enabled: enabled && !options.isEmpty,
        modifier: .empty.widthPercent(100),
        onSelect: choice.select
      )
    }
  }
}
#endif

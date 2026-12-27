#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension SegmentedPicker: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    let choice = MobilePickerSelection(
      count: options.count,
      selected: selection,
      enabled: enabled
    ) { selection = $0 }
    SwiftArkUI.SegmentButton(
      options: options,
      selectedIndex: choice.index ?? 0,
      modifier: .empty.widthPercent(100),
      onSelect: choice.select
    )
  }
}
#endif

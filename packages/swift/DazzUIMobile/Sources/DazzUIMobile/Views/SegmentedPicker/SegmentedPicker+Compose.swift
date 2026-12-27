#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension SegmentedPicker: View {
  public var body: some View {
    let enabled = ComposeRenderContext.current.isEnabled
    let choice = MobilePickerSelection(
      count: options.count,
      selected: selection,
      enabled: enabled
    ) { selection = $0 }
    SwiftCompose.SingleChoiceSegmentedButtonRow(modifier: .empty.fillMaxWidth()) {
      SwiftCompose.ComposeGroup(
        options.enumerated().map { idx, option in
          SwiftCompose.SegmentedButton(
            selected: idx == choice.index,
            label: option,
            enabled: enabled,
            onClick: { choice.select(idx) }
          )
        }
      )
    }
  }
}
#endif

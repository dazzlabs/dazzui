#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension MobileDatePicker: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let enabled = context.isEnabled
    let summary = label.isEmpty ? isoDate : "\(label): \(isoDate)"
    SwiftArkUI.Column(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if !compact && !label.isEmpty {
        SwiftArkUI.Text(
          summary,
          fontSize: 14,
          fontWeight: .medium,
          fontColor: context.scheme.fontSecondary
        )
      }
      SwiftArkUI.DatePicker(
        dialogLabel: compact ? summary : nil,
        epochSeconds: MobileDateCodec.epochSeconds(fromISODate: isoDate),
        enabled: enabled,
        modifier: .empty.widthPercent(100),
        onDateSelected: { epochSeconds in
          let next = MobileDateCodec.isoDate(fromEpochSeconds: epochSeconds)
          if enabled && next != isoDate { isoDate = next }
        }
      )
    }
  }
}
#endif

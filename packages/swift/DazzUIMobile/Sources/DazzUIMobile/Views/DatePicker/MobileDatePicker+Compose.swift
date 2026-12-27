#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension MobileDatePicker: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let enabled = context.isEnabled
    let summary = label.isEmpty ? isoDate : "\(label): \(isoDate)"
    SwiftCompose.Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
      if !compact && !label.isEmpty {
        SwiftCompose.Text(
          summary,
          fontSize: 14,
          fontWeight: .medium,
          color: context.surfaces.onSurfaceVariant
        )
      }
      SwiftCompose.DatePicker(
        dialogLabel: compact ? summary : nil,
        epochSeconds: MobileDateCodec.epochSeconds(fromISODate: isoDate),
        enabled: enabled,
        modifier: .empty.fillMaxWidth(),
        onDateSelected: { epochSeconds in
          let next = MobileDateCodec.isoDate(fromEpochSeconds: epochSeconds)
          if enabled && next != isoDate { isoDate = next }
        }
      )
    }
  }
}
#endif

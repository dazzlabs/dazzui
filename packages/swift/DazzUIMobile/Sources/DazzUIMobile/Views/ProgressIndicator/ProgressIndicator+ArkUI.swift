#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension ProgressIndicator: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let indicator = makeIndicator(tint: context.toneColor(tone))
    if let label, !label.isEmpty {
      if value == nil || style == .circular {
        SwiftArkUI.Row(space: 10, alignItems: .center, modifier: .empty.widthPercent(100)) {
          indicator
          SwiftArkUI.Text(label, fontSize: 14, fontColor: context.scheme.fontSecondary)
        }
      } else {
        SwiftArkUI.Column(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
          SwiftArkUI.Text(label, fontSize: 14, fontColor: context.scheme.fontSecondary)
          indicator
        }
      }
    } else {
      indicator
    }
  }

  private func makeIndicator(tint: UInt32) -> any ArkUIElement {
    if let value {
      return SwiftArkUI.Progress(
        value: value,
        total: total > 0 ? total : 100.0,
        type: style == .circular ? .ring : .linear,
        color: tint,
        modifier: style == .linear ? .empty.widthPercent(100) : .empty.height(36)
      )
    } else {
      return SwiftArkUI.LoadingProgress(
        color: tint,
        enableLoading: true,
        modifier: .empty.height(36)
      )
    }
  }
}
#endif

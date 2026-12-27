#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension SearchField: View {
  public var body: some View {
    let enabled = ArkUIRenderContext.current.isEnabled
    SwiftArkUI.Search(
      value: query,
      placeholder: placeholder,
      enabled: enabled,
      onChange: { if enabled { query = $0 } },
      modifier: .empty.widthPercent(100),
      onSubmit: enabled ? onSubmit : nil
    )
  }
}
#endif

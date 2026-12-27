#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension ForEach: View {
  public var body: some View {
    SwiftArkUI.ArkUIGroup(
      data.map { item in
        KeyedArkUIElement(key: String(describing: item[keyPath: id]), content: content(item))
      }
    )
  }
}
#endif

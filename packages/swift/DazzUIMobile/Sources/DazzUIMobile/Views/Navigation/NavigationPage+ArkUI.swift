#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension NavigationPage: View {
  public var body: some View {
    SwiftArkUI.Navigation(
      title: title,
      titleMode: largeTitle ? .free : .mini,
      showBack: showBack,
      onBack: onBack,
      toastMessage: toastMessage,
      toastRevision: toastRevision
    ) {
      content
    }
  }
}
#endif

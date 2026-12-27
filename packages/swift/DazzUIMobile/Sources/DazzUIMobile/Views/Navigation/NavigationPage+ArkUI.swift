#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension NavigationPage: View {
  public var body: some View {
    let hasCustomToast = (toastMessage?.isEmpty == false)
      && (toastTone != .neutral || toastIcon != nil)
    SwiftArkUI.Navigation(
      title: title,
      titleMode: largeTitle ? .free : .mini,
      showBack: showBack,
      onBack: onBack,
      toastMessage: hasCustomToast ? nil : toastMessage,
      toastRevision: toastRevision,
      menus: {
        if let trailing {
          trailing
        } else {
          EmptyArkUIElement()
        }
      }
    ) {
      arkUINavigationContent(
        toastMessage: toastMessage,
        toastTone: toastTone,
        toastIcon: toastIcon
      ) {
        content
      }
    }
  }
}
#endif

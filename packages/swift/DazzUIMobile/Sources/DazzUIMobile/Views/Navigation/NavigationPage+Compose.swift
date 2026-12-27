#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension NavigationPage: View {
  public var body: some View {
    let hasCustomToast = (toastMessage?.isEmpty == false)
      && (toastTone != .neutral || toastIcon != nil)
    SwiftCompose.Scaffold(
      snackbarMessage: hasCustomToast ? nil : toastMessage,
      snackbarRevision: toastRevision,
      modifier: .empty.fillMaxSize(),
      topBar: {
        SwiftCompose.TopAppBar(
          style: largeTitle ? .large : .small,
          showBack: showBack,
          onBack: onBack,
          title: {
            SwiftCompose.Text(title)
          },
          actions: {
            if let trailing {
              trailing
            } else {
              EmptyComposeElement()
            }
          }
        )
      },
      content: {
        composeNavigationContent(
          toastMessage: toastMessage,
          toastTone: toastTone,
          toastIcon: toastIcon
        ) {
          content
        }
      }
    )
  }
}
#endif

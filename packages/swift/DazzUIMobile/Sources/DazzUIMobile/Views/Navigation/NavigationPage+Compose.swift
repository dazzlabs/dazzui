#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension NavigationPage: View {
  public var body: some View {
    SwiftCompose.Scaffold(
      snackbarMessage: toastMessage,
      snackbarRevision: toastRevision,
      modifier: .empty.fillMaxSize(),
      topBar: {
        SwiftCompose.TopAppBar(
          style: largeTitle ? .large : .small,
          showBack: showBack,
          onBack: onBack,
          title: {
            SwiftCompose.Text(title)
          }
        )
      },
      content: {
        content
      }
    )
  }
}
#endif

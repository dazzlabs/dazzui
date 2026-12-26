import DazzUIMobile
import SwiftUI

@main
struct ExampleApp: App {
  var body: some Scene {
    WindowGroup {
      UnifiedGalleryView()
    }
  }
}

private final class UnifiedGalleryStore: ObservableObject {
  let model = UnifiedGalleryModel()

  init() {
    model.onChange = { [weak self] in self?.objectWillChange.send() }
  }
}

struct UnifiedGalleryView: View {
  @StateObject private var store = UnifiedGalleryStore()

  var body: some View {
    let model = store.model
    DazzMobileSwiftUIView(node: buildUnifiedGallery(model))
      .task(id: model.toastRevision) {
        guard model.toastMessage != nil else { return }
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        guard !Task.isCancelled else { return }
        model.clearToast()
      }
  }
}

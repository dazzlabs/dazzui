#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension SearchableList: SwiftUI.View {
  public var body: some SwiftUI.View {
    SwiftUI.List(spacing: spacing, scrollKey: scrollKey) { content }
      .searchable(text: $query, prompt: placeholder)
  }
}

extension SearchField: SwiftUI.View {
  public var body: some SwiftUI.View {
    SearchFieldBody(query: $query, placeholder: placeholder, onSubmit: onSubmit)
  }
}

private struct SearchFieldBody: SwiftUI.View {
  @SwiftUI.Binding var query: String
  let placeholder: String
  let onSubmit: ((String) -> Void)?

  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.mobileIconPack) private var iconPack

  var body: some SwiftUI.View {
    SwiftUI.HStack {
      SwiftUI.TextField(
        placeholder,
        text: SwiftUI.Binding(get: { query }, set: { if isEnabled { query = $0 } })
      )
      .textFieldStyle(.roundedBorder)
      .submitLabel(.search)
      .onSubmit { if isEnabled { onSubmit?(query) } }
      if !query.isEmpty {
        SwiftUI.Button {
          if isEnabled { query = "" }
        } label: {
          MobileVectorIconView(name: .close, size: 18, pack: iconPack)
            .accessibilityLabel("Clear search")
        }
        .buttonStyle(.borderless)
      }
    }
  }
}
#endif

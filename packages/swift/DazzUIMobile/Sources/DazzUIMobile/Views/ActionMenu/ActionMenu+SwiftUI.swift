#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension ActionMenu: SwiftUI.View {
  public var body: some SwiftUI.View {
    ActionMenuBody(label: label, items: items, contextual: contextual, onSelect: onSelect)
  }
}

private struct ActionMenuBody: SwiftUI.View {
  let label: String
  let items: [String]
  let contextual: Bool
  let onSelect: (Int) -> Void
  @Environment(\.isEnabled) private var isEnabled

  var body: some SwiftUI.View {
    let active = isEnabled && !items.isEmpty
    let actions = SwiftUI.ForEach(items.indices, id: \.self) { index in
      SwiftUI.Button(items[index]) {
        if active && items.indices.contains(index) { onSelect(index) }
      }
    }
    let menu = SwiftUI.Menu {
      actions
    } label: {
      SwiftUI.Text(label)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
    .buttonStyle(.borderless)
    .disabled(!active)

    if contextual {
      menu.contextMenu { if active { actions } }
    } else {
      menu
    }
  }
}
#endif

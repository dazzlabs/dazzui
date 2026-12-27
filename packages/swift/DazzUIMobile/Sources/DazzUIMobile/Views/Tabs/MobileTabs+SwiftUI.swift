#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension MobileTabs: SwiftUI.View {
  public var body: some SwiftUI.View {
    MobileTabsBody(selection: $selection, tabs: tabs)
  }
}

private struct MobileDestinationKey: Hashable {
  let index: Int
  let id: String
}

private struct MobileTabBadgeModifier: ViewModifier {
  let badge: MobileTabBadge?

  func body(content: Content) -> some View {
    switch badge?.resolved {
    case .none:
      content
    case .dot:
      content.badge("•")
    case .count(let value):
      if value > 99 {
        content.badge("99+")
      } else {
        content.badge(value)
      }
    case .text(let value):
      content.badge(value)
    }
  }
}

private struct MobileTabsBody: SwiftUI.View {
  @SwiftUI.Binding var selection: Int
  let tabs: [MobileTab]

  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack
  @Environment(\.displayScale) private var displayScale

  var body: some SwiftUI.View {
    let choice = MobilePickerSelection(count: tabs.count, selected: selection) { selection = $0 }
    let binding = SwiftUI.Binding<Int>(
      get: { choice.index ?? 0 },
      set: choice.select
    )
    SwiftUI.TabView(selection: binding) {
      SwiftUI.ForEach(Array(tabs.enumerated()), id: \.element.id) { index, tab in
        tabStack(tab)
          #if os(iOS)
          .tint(palette.accent)
          #endif
          .tabItem {
            SwiftUI.Text(tab.title)
            tab.icon.tabImage(pack: iconPack, scale: displayScale)
          }
          .modifier(MobileTabBadgeModifier(badge: tab.badge))
          .tag(index)
      }
    }
    #if os(iOS)
    .tint(palette.accent)
    #endif
  }

  private func tabStack(_ tab: MobileTab) -> some SwiftUI.View {
    let pathKeys = tab.destinations.enumerated().map {
      MobileDestinationKey(index: $0.offset, id: $0.element.id)
    }
    let pathBinding = SwiftUI.Binding<[MobileDestinationKey]>(
      get: { pathKeys },
      set: { next in
        guard next.count < pathKeys.count else { return }
        let popCount = pathKeys.count - next.count
        for idx in stride(from: pathKeys.count - 1, through: pathKeys.count - popCount, by: -1) {
          tab.destinations[idx].onBack()
        }
      }
    )
    return NavigationStack(path: pathBinding) {
      MobilePageChrome(
        title: tab.title,
        showBack: false,
        nativeBack: false,
        onBack: nil,
        largeTitle: tab.largeTitle,
        toastMessage: tab.destinations.isEmpty ? tab.toastMessage : nil,
        toastRevision: tab.toastRevision,
        toastTone: tab.toastTone,
        toastIcon: tab.toastIcon,
        trailing: tab.trailing
      ) {
        tab.root
      }
      .navigationDestination(for: MobileDestinationKey.self) { key in
        if key.index < tab.destinations.count && tab.destinations[key.index].id == key.id {
          let detail = tab.destinations[key.index]
          let isTop = key.index == tab.destinations.count - 1
          let useDetailToast = detail.toastMessage != nil
          MobilePageChrome(
            title: detail.title,
            showBack: true,
            nativeBack: true,
            onBack: detail.onBack,
            largeTitle: detail.largeTitle,
            toastMessage: detail.toastMessage ?? (isTop ? tab.toastMessage : nil),
            toastRevision: detail.toastRevision != 0 ? detail.toastRevision : tab.toastRevision,
            toastTone: useDetailToast ? detail.toastTone : tab.toastTone,
            toastIcon: useDetailToast ? detail.toastIcon : tab.toastIcon,
            trailing: detail.trailing
          ) {
            detail.content
          }
        }
      }
    }
  }
}
#endif

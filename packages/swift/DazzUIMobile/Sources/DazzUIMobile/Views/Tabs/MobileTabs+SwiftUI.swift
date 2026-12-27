#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension MobileTabs: SwiftUI.View {
  public var body: some SwiftUI.View {
    MobileTabsBody(selection: $selection, tabs: tabs)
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
          .tag(index)
      }
    }
    #if os(iOS)
    .tint(palette.accent)
    #endif
  }

  private func tabStack(_ tab: MobileTab) -> some SwiftUI.View {
    let presented = SwiftUI.Binding<Bool>(
      get: { tab.destination != nil },
      set: { visible in
        if !visible { tab.destination?.onBack() }
      }
    )
    return NavigationStack {
      MobilePageChrome(
        title: tab.title,
        showBack: false,
        nativeBack: false,
        onBack: nil,
        largeTitle: tab.largeTitle,
        toastMessage: tab.destination == nil ? tab.toastMessage : nil,
        toastRevision: tab.toastRevision,
        toastTone: tab.toastTone,
        toastIcon: tab.toastIcon
      ) {
        tab.root
      }
      .navigationDestination(isPresented: presented) {
        if let detail = tab.destination {
          let useDetailToast = detail.toastMessage != nil
          MobilePageChrome(
            title: detail.title,
            showBack: true,
            nativeBack: true,
            onBack: detail.onBack,
            largeTitle: detail.largeTitle,
            toastMessage: detail.toastMessage ?? tab.toastMessage,
            toastRevision: detail.toastRevision != 0 ? detail.toastRevision : tab.toastRevision,
            toastTone: useDetailToast ? detail.toastTone : tab.toastTone,
            toastIcon: useDetailToast ? detail.toastIcon : tab.toastIcon
          ) {
            detail.content
          }
        }
      }
    }
  }
}
#endif

#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension MobileTabs: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let choice = MobilePickerSelection(count: tabs.count, selected: selection) { selection = $0 }
    let clampedIndex = choice.index ?? 0
    let activeTab = tabs.isEmpty ? nil : tabs[clampedIndex]
    let dest = activeTab?.destination
    let topTitle = dest?.title ?? activeTab?.title ?? ""
    let showBack = dest != nil
    let onBack = dest?.onBack
    let largeTitle = dest?.largeTitle ?? activeTab?.largeTitle ?? true
    let toastMessage = dest?.toastMessage ?? activeTab?.toastMessage
    let toastRevision = (dest?.toastRevision ?? 0) != 0
      ? (dest?.toastRevision ?? 0)
      : (activeTab?.toastRevision ?? 0)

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
            SwiftCompose.Text(topTitle)
          }
        )
      },
      bottomBar: {
        SwiftCompose.NavigationBar(
          containerColor: context.surfaces.navigationBar(dark: context.isDark)
        ) {
          SwiftCompose.ComposeGroup(
            tabs.enumerated().map { idx, tab in
              SwiftCompose.NavigationBarItem(
                selected: idx == clampedIndex,
                onClick: { choice.select(idx) },
                icon: {
                  composeVectorIcon(tab.icon, size: 24, tone: nil, description: nil, context: context)
                },
                label: {
                  SwiftCompose.Text(tab.title)
                }
              )
            }
          )
        }
      },
      content: {
        if let activeTab {
          if let dest {
            dest.content
          } else {
            activeTab.root
          }
        } else {
          EmptyComposeElement()
        }
      }
    )
  }
}
#endif

#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

extension MobileTabs: View {
  public var body: some View {
    let context = ComposeRenderContext.current
    let choice = MobilePickerSelection(count: tabs.count, selected: selection) { selection = $0 }
    let clampedIndex = choice.index ?? 0
    let activeTab = tabs.isEmpty ? nil : tabs[clampedIndex]
    let dest = activeTab?.destinations.last
    let topTitle = dest?.title ?? activeTab?.title ?? ""
    let showBack = dest != nil
    let onBack = dest?.onBack
    let largeTitle = dest?.largeTitle ?? activeTab?.largeTitle ?? true
    let topTrailing = dest != nil ? dest?.trailing : activeTab?.trailing
    let useDestToast = dest?.toastMessage != nil
    let toastMessage = dest?.toastMessage ?? activeTab?.toastMessage
    let toastRevision = (dest?.toastRevision ?? 0) != 0
      ? (dest?.toastRevision ?? 0)
      : (activeTab?.toastRevision ?? 0)
    let toastTone = useDestToast
      ? (dest?.toastTone ?? .neutral)
      : (activeTab?.toastTone ?? .neutral)
    let toastIcon = useDestToast ? dest?.toastIcon : activeTab?.toastIcon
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
            SwiftCompose.Text(topTitle)
          },
          actions: {
            if let topTrailing {
              topTrailing
            } else {
              EmptyComposeElement()
            }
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
                  if let resolvedBadge = tab.badge?.resolved {
                    SwiftCompose.Badge(
                      text: resolvedBadge.displayText,
                      containerColor: context.scheme.error,
                      contentColor: context.scheme.onError
                    ) {
                      composeVectorIcon(tab.icon, size: 24, tone: nil, description: nil, context: context)
                    }
                  } else {
                    composeVectorIcon(tab.icon, size: 24, tone: nil, description: nil, context: context)
                  }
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
        composeNavigationContent(
          toastMessage: toastMessage,
          toastTone: toastTone,
          toastIcon: toastIcon
        ) {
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
      }
    )
  }
}
#endif

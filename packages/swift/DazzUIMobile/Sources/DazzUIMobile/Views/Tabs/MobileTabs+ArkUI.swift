#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension MobileTabs: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let choice = MobilePickerSelection(count: tabs.count, selected: selection) { selection = $0 }
    SwiftArkUI.Tabs(index: choice.index ?? 0, barPosition: .end, onChange: choice.select) {
      SwiftArkUI.ArkUIGroup(
        tabs.enumerated().map { index, tab in
          let dest = tab.destination
          let activeTitle = dest?.title ?? tab.title
          let largeTitle = dest?.largeTitle ?? tab.largeTitle
          let toastMessage = dest?.toastMessage ?? tab.toastMessage
          let toastRevision = (dest?.toastRevision ?? 0) != 0 ? (dest?.toastRevision ?? 0) : tab.toastRevision
          return SwiftArkUI.TabContent(
            tabLabel: tab.title,
            tabIcon: {
              SwiftArkUI.Row(
                modifier: .empty.padding(horizontal: 10, vertical: 2)
                  .backgroundColor(choice.index == index ? context.scheme.compEmphasizeSecondary : 0)
                  .borderRadius(12)
              ) {
                arkUIVectorIcon(tab.icon, size: 22, tone: nil, description: tab.title, context: context)
              }
            },
            content: {
              SwiftArkUI.Navigation(
                title: activeTitle,
                titleMode: largeTitle ? .free : .mini,
                showBack: dest != nil,
                onBack: dest?.onBack,
                toastMessage: toastMessage,
                toastRevision: toastRevision
              ) {
                if let dest {
                  dest.content
                } else {
                  tab.root
                }
              }
            }
          )
        }
      )
    }
  }
}
#endif

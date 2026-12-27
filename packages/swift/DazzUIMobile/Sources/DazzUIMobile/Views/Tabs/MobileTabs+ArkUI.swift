#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

extension MobileTabs: View {
  public var body: some View {
    let context = ArkUIRenderContext.current
    let choice = MobilePickerSelection(count: tabs.count, selected: selection) { selection = $0 }
    SwiftArkUI.Tabs(index: choice.index ?? 0, barPosition: .end, onChange: choice.select) {
      SwiftArkUI.ArkUIGroup(
        tabs.enumerated().map { index, tab in
          let dest = tab.destinations.last
          let activeTitle = dest?.title ?? tab.title
          let largeTitle = dest?.largeTitle ?? tab.largeTitle
          let activeTrailing = dest != nil ? dest?.trailing : tab.trailing
          let useDestToast = dest?.toastMessage != nil
          let toastMessage = dest?.toastMessage ?? tab.toastMessage
          let toastRevision = (dest?.toastRevision ?? 0) != 0 ? (dest?.toastRevision ?? 0) : tab.toastRevision
          let toastTone = useDestToast ? (dest?.toastTone ?? .neutral) : tab.toastTone
          let toastIcon = useDestToast ? dest?.toastIcon : tab.toastIcon
          let hasCustomToast = (toastMessage?.isEmpty == false)
            && (toastTone != .neutral || toastIcon != nil)
          let iconPill = SwiftArkUI.Row(
            modifier: .empty.padding(horizontal: 10, vertical: 2)
              .backgroundColor(choice.index == index ? context.scheme.compEmphasizeSecondary : 0)
              .borderRadius(12)
          ) {
            arkUIVectorIcon(tab.icon, size: 22, tone: nil, description: tab.title, context: context)
          }
          return SwiftArkUI.TabContent(
            tabLabel: tab.title,
            tabIcon: {
              if let resolvedBadge = tab.badge?.resolved {
                switch resolvedBadge {
                case .dot:
                  SwiftArkUI.Badge(
                    value: "",
                    badgeColor: context.scheme.alert,
                    textColor: context.scheme.fontOnPrimary,
                    position: .rightTop
                  ) {
                    iconPill
                  }
                case .count(let count):
                  SwiftArkUI.Badge(
                    count: count,
                    maxCount: 99,
                    badgeColor: context.scheme.alert,
                    textColor: context.scheme.fontOnPrimary,
                    position: .rightTop
                  ) {
                    iconPill
                  }
                case .text(let value):
                  SwiftArkUI.Badge(
                    value: value,
                    badgeColor: context.scheme.alert,
                    textColor: context.scheme.fontOnPrimary,
                    position: .rightTop
                  ) {
                    iconPill
                  }
                }
              } else {
                iconPill
              }
            },
            content: {
              SwiftArkUI.Navigation(
                title: activeTitle,
                titleMode: largeTitle ? .free : .mini,
                showBack: dest != nil,
                onBack: dest?.onBack,
                toastMessage: hasCustomToast ? nil : toastMessage,
                toastRevision: toastRevision,
                menus: {
                  if let activeTrailing {
                    activeTrailing
                  } else {
                    EmptyArkUIElement()
                  }
                }
              ) {
                arkUINavigationContent(
                  toastMessage: toastMessage,
                  toastTone: toastTone,
                  toastIcon: toastIcon
                ) {
                  if let dest {
                    dest.content
                  } else {
                    tab.root
                  }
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

#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension NavigationPage: SwiftUI.View {
  public var body: some SwiftUI.View {
    NavigationStack {
      MobilePageChrome(
        title: title,
        showBack: showBack,
        nativeBack: false,
        onBack: onBack,
        largeTitle: largeTitle,
        toastMessage: toastMessage,
        toastRevision: toastRevision,
        toastTone: toastTone,
        toastIcon: toastIcon,
        trailing: trailing
      ) {
        content
      }
    }
  }
}

internal struct MobilePageChrome<Content: SwiftUI.View>: SwiftUI.View {
  let title: String
  let showBack: Bool
  let nativeBack: Bool
  let onBack: (() -> Void)?
  let largeTitle: Bool
  let toastMessage: String?
  let toastRevision: Int
  let toastTone: MobileTone
  let toastIcon: MobileIconName?
  var trailing: AnyView? = nil
  let content: () -> Content

  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileIconPack) private var iconPack
  @SwiftUI.State private var dismissedToastRevision: Int? = nil

  var body: some SwiftUI.View {
    let visibleToast: String? = (dismissedToastRevision == toastRevision) ? nil : toastMessage
    content()
      .navigationTitle(title)
      #if os(iOS)
      .background(palette.grouped.ignoresSafeArea())
      .navigationBarTitleDisplayMode(largeTitle ? .large : .inline)
      #endif
      .toolbar {
        if showBack && !nativeBack {
          ToolbarItem(placement: backToolbarPlacement) {
            SwiftUI.Button {
              onBack?()
            } label: {
              MobileVectorIconView(name: .chevronLeft, size: 18, pack: iconPack)
                .accessibilityLabel("Back")
            }
          }
        }
        if let trailing {
          ToolbarItem(placement: trailingToolbarPlacement) {
            trailing
          }
        }
      }
      .overlay(alignment: .bottom) {
        if let visibleToast, !visibleToast.isEmpty {
          Toast(visibleToast, tone: toastTone, icon: toastIcon)
            .padding()
            .allowsHitTesting(false)
            .id(toastRevision)
            .task(id: toastRevision) {
              try? await Task.sleep(nanoseconds: 2_000_000_000)
              guard !Task.isCancelled else { return }
              dismissedToastRevision = toastRevision
            }
        }
      }
  }

  private var backToolbarPlacement: ToolbarItemPlacement {
    #if os(iOS)
    return .topBarLeading
    #else
    return .navigation
    #endif
  }

  private var trailingToolbarPlacement: ToolbarItemPlacement {
    #if os(iOS)
    return .topBarTrailing
    #else
    return .primaryAction
    #endif
  }
}
#endif

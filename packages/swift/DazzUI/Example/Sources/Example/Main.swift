import DazzUI
import SwiftUI

@main
struct ExampleApp: App {
  private let location = readLocation()

  private var sizing: ThemeSizing {
    #if os(WASI)
      return .design
    #else
      return ProcessInfo.processInfo.arguments.contains("-design-sizing") ? .design : .system
    #endif
  }

  private var surfaceMaterial: SurfaceMaterial {
    #if os(macOS)
      return ProcessInfo.processInfo.arguments.contains("-glass") ? .glass : .standard
    #else
      return .standard
    #endif
  }

  private var windowSize: CGSize {
    switch location.page {
    case "glass-demo": return CGSize(width: 940, height: 640)
    case "settings-demo": return CGSize(width: 900, height: 650)
    default: return CGSize(width: 1360, height: 860)
    }
  }

  var body: some SwiftUI.Scene {
    WindowGroup("DazzUI — SwiftUI example") {
      #if os(macOS)
        if location.page == "glass-demo" {
          GlassDemo(dark: location.theme?.dark ?? false)
            .frame(minWidth: 880, minHeight: 590)
            .observeAccessibilityDisplayPreferences()
            .overlayHost()
        } else {
          gallery
        }
      #else
        gallery
      #endif
    }
    .defaultSize(width: windowSize.width, height: windowSize.height)
  }

  @ViewBuilder private var gallery: some View {
    if location.page == "settings-demo" {
      SettingsDemo()
        .frame(minWidth: 740, minHeight: 560)
        .surfaceMaterial(surfaceMaterial)
        .theme(location.theme?.name ?? .brightLight, sizing: sizing, scaling: 1)
        .overlayHost()
    } else {
      AppView(
        page: location.page,
        theme: location.theme,
        sizing: sizing,
        surfaceMaterial: surfaceMaterial
      )
      .frame(minWidth: 960, minHeight: 600)
    }
  }
}

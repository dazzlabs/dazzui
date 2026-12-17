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

  var body: some SwiftUI.Scene {
    WindowGroup("DazzUI — SwiftUI example") {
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
    .defaultSize(width: location.page == "settings-demo" ? 900 : 1360, height: location.page == "settings-demo" ? 650 : 860)
  }
}

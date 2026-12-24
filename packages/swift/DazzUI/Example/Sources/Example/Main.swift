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
      if ProcessInfo.processInfo.arguments.contains("-glass") {
        return SurfaceMaterial.glass.effective
      }
    #endif
    return location.material
  }

  var body: some SwiftUI.Scene {
    WindowGroup("DazzUI — SwiftUI example") {
      AppView(
        page: location.page,
        theme: location.theme,
        variant: location.variant,
        sizing: sizing,
        surfaceMaterial: surfaceMaterial,
        iconPack: location.iconPack
      )
      .frame(minWidth: 960, minHeight: 600)
    }
    .defaultSize(width: 1360, height: 860)
  }
}

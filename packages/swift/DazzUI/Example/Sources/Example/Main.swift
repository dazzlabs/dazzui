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
      AppView(
        page: location.page,
        theme: location.theme,
        variant: location.variant,
        sizing: sizing,
        surfaceMaterial: surfaceMaterial
      )
      .frame(minWidth: 960, minHeight: 600)
    }
    .defaultSize(width: 1360, height: 860)
  }
}

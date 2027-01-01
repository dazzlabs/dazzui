import NativeAPI
import SwiftUI

typealias DazzMoveDirection = DirectionalMoveCommand

extension SwiftUI.View {
  var dazzSupportsDropDestination: Bool {
    InteractionCapabilities.current.supportsDropDestination
  }

  func onDazzMove(perform: @escaping (DazzMoveDirection) -> Void) -> some SwiftUI.View {
    onDirectionalMoveCommand(perform: perform)
  }

  func onDazzEscape(perform: @escaping () -> Void) -> some SwiftUI.View {
    onEscapeCommand(perform: perform)
  }
}

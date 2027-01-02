import NativeAPI
import SwiftUI

// The native backend needs a host anchor to position and dismiss a popup.
internal var canPresentNativeMenus: Bool { NativeAPI.Menu.isBackendSupported(.native) }

/// Thin DazzUI adapter over `NativeAPI.NativeMenuTrackingSession` that handles
/// design-system menu entries, theme/icon rendering, and popover placement.
@MainActor
internal final class NativeMenuSession {
  private let session: NativeAPI.NativeMenuTrackingSession
  var menu: NativeAPI.Menu? { session.menu }
  static var isTracking: Bool { NativeAPI.NativeMenuTrackingSession.isTracking }
  var opened: Bool { session.opened }
  var cancelled: Bool { session.cancelled }
  var selected: Bool { session.selected }
  var tracking: Bool { session.tracking }
  var didClose: () -> Void {
    get { session.didClose }
    set { session.didClose = newValue }
  }
  var whileTracking: (() -> Void)? {
    get { session.whileTracking }
    set { session.whileTracking = newValue }
  }

  init(entries: [NativeMenuEntry], theme: Theme, iconSet: IconSet = .default, scale: CGFloat = 2) {
    session = NativeAPI.NativeMenuTrackingSession()
    guard let menu = session.menu else { return }
    NativeMenuBuilder.fill(menu, entries: entries) { item, choice in
      configure(item, choice: choice, theme: theme, iconSet: iconSet, scale: scale)
    }
  }

  private func configure(
    _ item: NativeAPI.MenuItem, choice: MenuItem, theme: Theme, iconSet: IconSet, scale: CGFloat
  ) {
    if NativeAPI.NativeMenuTrackingSession.supportsItemIcons, let icon = choice.icon {
      let bodySize = SystemTypography.shared.getBodyFont().size
      let size = bodySize > 0 ? bodySize : theme.vars.bodyMedium.size
      let image = NativeAPI.Image.fromSwiftUIView(
        size: NativeAPI.Size(width: size, height: size), scale: scale, colorScheme: theme.colorScheme
      ) {
        icon.environment(\.dazzIconSize, size)
          .foregroundStyle(theme.vars.colorContent)
          .environment(\.theme, theme)
          .environment(\.iconSet, iconSet)
          .fixedSize()
      }
      if let image {
        session.setIcon(image, on: item)
      }
    }
    guard choice.items == nil, !choice.disabled, let action = choice.onSelect else { return }
    session.addSelectionListener(to: item, action: action)
  }

  func present(strategy: NativeAPI.PositioningStrategy?, placement: NativeAPI.Placement) {
    session.present(strategy: strategy, placement: placement)
  }

  func cancel() {
    session.cancel()
  }

  static func placement(side: PopoverSide, align: MenuAlign) -> NativeAPI.Placement {
    switch (side, align) {
    case (.top, .start): return .topStart
    case (.top, .center): return .top
    case (.top, .end): return .topEnd
    case (.bottom, .start): return .bottomStart
    case (.bottom, .center): return .bottom
    case (.bottom, .end): return .bottomEnd
    case (.leading, .start): return .leftStart
    case (.leading, .center): return .left
    case (.leading, .end): return .leftEnd
    case (.trailing, .start): return .rightStart
    case (.trailing, .center): return .right
    case (.trailing, .end): return .rightEnd
    }
  }
}

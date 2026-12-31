import NativeAPI
import SwiftUI

/// Headings and choices retain their original order, including mixed Select groups.
internal enum NativeMenuEntry {
  case item(MenuItem)
  case heading(String)
}

extension SwiftUI.View {
  func nativeMenu(
    isPresented: Binding<Bool>,
    entries: [NativeMenuEntry],
    side: PopoverSide = .bottom,
    align: MenuAlign = .start, point: CGPoint? = nil,
    bar: NativeMenuBar? = nil, menuID: String? = nil,
    switchMenu: @escaping () -> Void = {}
  ) -> some SwiftUI.View {
    nativeMenu(
      isPresented: isPresented,
      hasEntries: !entries.isEmpty,
      entries: { entries },
      side: side,
      align: align, point: point, bar: bar, menuID: menuID, switchMenu: switchMenu)
  }

  func nativeMenu(
    isPresented: Binding<Bool>,
    hasEntries: Bool = true,
    explicit: Bool = false,
    entries: @escaping () -> [NativeMenuEntry],
    side: PopoverSide = .bottom,
    align: MenuAlign = .start, point: CGPoint? = nil,
    bar: NativeMenuBar? = nil, menuID: String? = nil,
    switchMenu: @escaping () -> Void = {}
  ) -> some SwiftUI.View {
    modifier(
      NativeMenuModifier(
        isPresented: isPresented, hasEntries: hasEntries, explicit: explicit, entries: entries,
        side: side, align: align, point: point, bar: bar, menuID: menuID, switchMenu: switchMenu))
  }
}

private struct NativeMenuModifier: ViewModifier {
  @Binding var isPresented: Bool
  let hasEntries: Bool
  let explicit: Bool
  let entries: () -> [NativeMenuEntry]
  let side: PopoverSide
  let align: MenuAlign
  let point: CGPoint?
  let bar: NativeMenuBar?
  let menuID: String?
  let switchMenu: () -> Void
  @Environment(\.menuPresentation) private var preference
  @Environment(\.theme) private var theme
  @Environment(\.iconSet) private var iconSet

  func body(content: Content) -> some SwiftUI.View {
    // Explicit platform menus are independent of the preference for ordinary controls.
    let presentation: MenuPresentation = explicit ? .native : preference
    content
      .background {
        if presentation.usesNativeMenus {
          NativeMenuAnchor(
            isPresented: $isPresented, presentation: presentation,
            hasEntries: hasEntries, entries: entries, theme: theme, iconSet: iconSet,
            side: side, align: align,
            point: point, bar: bar, menuID: menuID, switchMenu: switchMenu)
        }
      }
      .onChange(of: presentation) { _ in isPresented = false }
      .onDisappear { isPresented = false }
  }
}

/// A menubar uses the mounted triggers to switch while the OS owns menu tracking.
struct NativeMenuAnchors: PreferenceKey {
  static let defaultValue: [NativeMenuController] = []
  static func reduce(value: inout [NativeMenuController], nextValue: () -> [NativeMenuController]) {
    value.append(contentsOf: nextValue())
  }
}

@MainActor
final class NativeMenuBar: ObservableObject {
  private struct WeakAnchor { weak var value: NativeMenuController? }
  private var anchors: [WeakAnchor] = []

  func register(_ mounted: [NativeMenuController]) {
    anchors = mounted.map { WeakAnchor(value: $0) }
  }

  func switchAtPointer(from current: NativeMenuController, point: CGPoint? = nil) {
    guard let window = current.window else { return }
    let cursor = DisplayManager.shared.getCursorPosition()
    let location = point ?? CGPoint(x: cursor.x, y: cursor.y)
    guard let next = anchors.compactMap(\.value).first(where: {
      $0 !== current && $0.canSwitch && $0.window?.id == window.id && $0.screenFrame.contains(location)
    }) else { return }
    current.cancel()
    next.switchMenu()
  }
}

private struct MenuGeometry: Equatable {
  let frame: CGRect
  let shown: Bool
  let presentation: MenuPresentation
  let canSwitch: Bool
  let windowID: WindowId?
}

private struct NativeMenuAnchor: SwiftUI.View {
  @Binding var isPresented: Bool
  let presentation: MenuPresentation
  let hasEntries: Bool
  let entries: () -> [NativeMenuEntry]
  let theme: Theme
  let iconSet: IconSet
  let side: PopoverSide
  let align: MenuAlign
  let point: CGPoint?
  let bar: NativeMenuBar?
  let menuID: String?
  let switchMenu: () -> Void
  @Environment(\.dazzWindow) private var window
  @Environment(\.displayScale) private var scale
  @StateObject private var host = HostWindowAnchor()
  @State private var anchor = NativeMenuController()

  var body: some SwiftUI.View {
    // Register the binding read during evaluation, before the layout closure.
    let shown = isPresented
    return GeometryReader { geometry in
      let snapshot = MenuGeometry(
        frame: geometry.frame(in: .global), shown: shown, presentation: presentation,
        canSwitch: menuID != nil && hasEntries, windowID: (window ?? host.window)?.id)
      SwiftUI.Color.clear
        .preference(key: NativeMenuAnchors.self, value: [anchor])
        .nativeWindowAnchor(host)
        .onAppear { update(snapshot) }
        .onChange(of: snapshot) { update($0) }
        .onDisappear { anchor.detach() }
    }
  }

  private func update(_ geometry: MenuGeometry) {
    anchor.host = host
    anchor.scale = scale
    anchor.frame = geometry.frame
    anchor.switchMenu = switchMenu
    anchor.canSwitch = geometry.canSwitch
    let target = host.window ?? window ?? (geometry.shown ? WindowInput.focusedWindow : nil)
    if target == nil && anchor.window == nil && !geometry.shown { return }
    let binding = $isPresented
    anchor.update(
      window: target, shown: geometry.shown, presentation: presentation,
      entries: entries, theme: theme, iconSet: iconSet, side: side, align: align, point: point, bar: bar,
      dismiss: { binding.wrappedValue = false })
  }
}

@MainActor
final class NativeMenuController: Equatable {
  nonisolated static func == (lhs: NativeMenuController, rhs: NativeMenuController) -> Bool {
    lhs === rhs
  }

  weak var host: HostWindowAnchor?
  var scale: CGFloat = 2
  private var clientFrame: CGRect {
    guard let rect = host?.clientRect() else { return frame }
    return CGRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
  }

  var screenFrame: CGRect {
    guard let window else { return .zero }
    let frame = clientFrame
    let origin = window.clientToScreen(NativeAPI.Point(x: frame.minX, y: frame.minY))
    return CGRect(x: origin.x, y: origin.y, width: frame.width, height: frame.height)
  }

  var frame = CGRect.zero
  var canSwitch = false
  var switchMenu: () -> Void = {}
  private(set) var window: NativeAPI.Window?
  private(set) var session: NativeMenuSession?
  private var listener: NativeAPI.ListenerId?
  private var generation = 0
  private var presentation: MenuPresentation?

  func update(
    window: NativeAPI.Window?, shown: Bool, presentation: MenuPresentation,
    entries: [NativeMenuEntry], theme: Theme, iconSet: IconSet = .default,
    side: PopoverSide = .bottom, align: MenuAlign,
    point: CGPoint?, bar: NativeMenuBar?, dismiss: @escaping () -> Void
  ) {
    update(
      window: window, shown: shown, presentation: presentation,
      entries: { entries }, theme: theme, iconSet: iconSet, side: side, align: align, point: point, bar: bar,
      dismiss: dismiss)
  }

  func update(
    window: NativeAPI.Window?, shown: Bool, presentation: MenuPresentation,
    entries: () -> [NativeMenuEntry], theme: Theme, iconSet: IconSet = .default,
    side: PopoverSide = .bottom, align: MenuAlign,
    point: CGPoint?, bar: NativeMenuBar?, dismiss: @escaping () -> Void
  ) {
    let changed = self.presentation != nil && self.presentation != presentation
    self.presentation = presentation
    if self.window?.id != window?.id {
      detach()
      self.window = window
      listener = window?.addListener { [weak self] event in
        switch event {
        case .closed:
          guard self?.session != nil else { return }
          self?.cancel()
          dismiss()
        case .resized:
          // A host can finish its initial layout before the pending popup opens.
          guard self?.session?.opened == true else { return }
          self?.cancel()
          dismiss()
        default: break
        }
      }
    }
    guard shown, presentation.usesNativeMenus, !changed else {
      cancel()
      if changed && shown { dismiss() }
      return
    }
    guard session == nil else { return }
    guard let window else {
      dismiss()
      return
    }
    generation += 1
    let token = generation
    let session = NativeMenuSession(
      entries: entries(), theme: theme, iconSet: iconSet, scale: scale)
    self.session = session
    session.didClose = { [weak self] in
      guard let self, self.generation == token else { return }
      self.session = nil
      dismiss()
    }
    if let bar {
      session.whileTracking = { [weak self, weak bar] in
        if let self { bar?.switchAtPointer(from: self) }
      }
    }
    let position = menuPosition(
      in: window, side: side, align: align, gap: theme.vars.spacing1, point: point)
    session.present(strategy: position.strategy, placement: position.placement)
  }

  func menuPosition(
    in window: NativeAPI.Window, side: PopoverSide, align: MenuAlign, gap: CGFloat, point: CGPoint?
  ) -> (strategy: NativeAPI.PositioningStrategy?, placement: NativeAPI.Placement) {
    // GTK needs an owning window and client coordinates. Only menubar tracking uses screen coordinates.
    let frame = clientFrame
    let location: NativeAPI.Point
    let placement: NativeAPI.Placement
    if let point {
      location = .init(x: frame.minX + point.x, y: frame.minY + point.y)
      placement = .bottomStart
    } else {
      let x = align == .start ? frame.minX : align == .end ? frame.maxX : frame.midX
      let y = align == .start ? frame.minY : align == .end ? frame.maxY : frame.midY
      switch side {
      case .bottom: location = .init(x: x, y: frame.maxY)
      case .top: location = .init(x: x, y: frame.minY - gap)
      case .leading: location = .init(x: frame.minX - gap, y: y)
      case .trailing: location = .init(x: frame.maxX + gap, y: y)
      }
      placement = NativeMenuSession.placement(side: side, align: align)
    }
    return (.relativeWithWindowAndOffset(window, offset: location), placement)
  }

  func detach() {
    cancel()
    if let listener { _ = window?.removeListener(listener) }
    listener = nil
    window = nil
  }

  func cancel() {
    generation += 1
    session?.cancel()
    session = nil
  }

  deinit {
    if let listener { _ = window?.removeListener(listener) }
  }
}

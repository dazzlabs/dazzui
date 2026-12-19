import class NativeAPI.DisplayManager
import SwiftUI

#if os(macOS)
  import AppKit
#endif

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

  func body(content: Content) -> some SwiftUI.View {
    // Explicit platform menus are independent of the preference for ordinary controls.
    let presentation: MenuPresentation = explicit ? .native : preference
    content
      .background {
        if explicit || presentation.usesNativeMenus {
          #if os(macOS)
            NativeMenuAnchor(
              isPresented: $isPresented, presentation: presentation,
              hasEntries: hasEntries, entries: entries, theme: theme, side: side, align: align,
              point: point, bar: bar, menuID: menuID, switchMenu: switchMenu)
          #elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
            PortNativeMenuAnchor(
              isPresented: $isPresented, presentation: presentation,
              hasEntries: hasEntries, entries: entries, theme: theme, side: side, align: align,
              point: point, bar: bar, menuID: menuID, switchMenu: switchMenu)
          #endif
        }
      }
      .onChange(of: presentation) { _ in isPresented = false }
      .onDisappear { isPresented = false }
  }
}

/// One coordinator per in-window menubar, never the application's main menu.
internal final class NativeMenuBar: ObservableObject {
  #if os(macOS)
    private let anchors = NSHashTable<NativeMenuAnchorView>.weakObjects()
    func add(_ anchor: NativeMenuAnchorView) { anchors.add(anchor) }
    @MainActor func switchAtPointer(from current: NativeMenuAnchorView, point: NSPoint? = nil) {
      let location = point ?? current.session?.primaryHeight.map { height in
        let cursor = DisplayManager.shared.getCursorPosition()
        return .init(x: cursor.x, y: height - cursor.y)
      }
      guard let location,
        let next = anchors.allObjects.first(where: { anchor in
          guard anchor !== current, anchor.canSwitch, let window = anchor.window else {
            return false
          }
          return window.convertToScreen(anchor.convert(anchor.bounds, to: nil)).contains(location)
        })
      else { return }
      current.cancel()
      next.switchMenu()
    }
  #elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
    private struct WeakAnchor { weak var value: PortNativeMenuController? }
    private var anchors: [WeakAnchor] = []
    @MainActor func add(_ anchor: PortNativeMenuController) {
      anchors.removeAll { $0.value == nil }
      if !anchors.contains(where: { $0.value === anchor }) {
        anchors.append(WeakAnchor(value: anchor))
      }
    }
    @MainActor func switchAtPointer(from current: PortNativeMenuController) {
      guard let window = current.window else { return }
      let cursor = DisplayManager.shared.getCursorPosition()
      let bounds = window.contentBounds
      let point = CGPoint(x: cursor.x - bounds.x, y: cursor.y - bounds.y)
      guard let next = anchors.compactMap(\.value).first(where: {
        $0 !== current && $0.canSwitch && $0.window?.id == window.id && $0.frame.contains(point)
      }) else { return }
      current.cancel()
      next.switchMenu()
    }
  #endif
}

#if os(macOS)
  private struct NativeMenuAnchor: NSViewRepresentable {
    @Binding var isPresented: Bool
    let presentation: MenuPresentation
    let hasEntries: Bool
    let entries: () -> [NativeMenuEntry]
    let theme: Theme
    let side: PopoverSide
    let align: MenuAlign
    let point: CGPoint?
    let bar: NativeMenuBar?
    let menuID: String?
    let switchMenu: () -> Void

    func makeNSView(context: Context) -> NativeMenuAnchorView { NativeMenuAnchorView() }
    func updateNSView(_ view: NativeMenuAnchorView, context: Context) {
      view.canSwitch = hasEntries && menuID != nil
      view.switchMenu = switchMenu
      bar?.add(view)
      view.update(
        shown: isPresented, presentation: presentation, entries: entries,
        theme: theme, side: side, align: align, point: point, bar: bar,
        dismiss: { isPresented = false })
    }
    static func dismantleNSView(_ view: NativeMenuAnchorView, coordinator: ()) { view.cancel() }
  }

  @MainActor
  internal final class NativeMenuAnchorView: NSView {
    var canSwitch = false
    var switchMenu: () -> Void = {}
    private(set) var session: NativeMenuSession?
    private var generation = 0
    private var presentation: MenuPresentation?
    private var closeObserver: NSObjectProtocol?

    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      if window == nil { cancel() }
    }

    func update(
      shown: Bool, presentation: MenuPresentation, entries: [NativeMenuEntry],
      theme: Theme, side: PopoverSide = .bottom, align: MenuAlign, point: CGPoint?,
      bar: NativeMenuBar?, dismiss: @escaping () -> Void
    ) {
      update(
        shown: shown, presentation: presentation, entries: { entries },
        theme: theme, side: side, align: align, point: point, bar: bar, dismiss: dismiss)
    }

    func update(
      shown: Bool, presentation: MenuPresentation, entries: () -> [NativeMenuEntry],
      theme: Theme, side: PopoverSide = .bottom, align: MenuAlign, point: CGPoint?,
      bar: NativeMenuBar?, dismiss: @escaping () -> Void
    ) {
      let changed = self.presentation != nil && self.presentation != presentation
      self.presentation = presentation
      guard !changed, shown, presentation.usesNativeMenus else {
        cancel()
        if changed && shown { DispatchQueue.main.async { dismiss() } }
        return
      }
      guard session == nil else { return }
      generation += 1
      let token = generation
      let session = NativeMenuSession(
        entries: entries(), theme: theme, scale: window?.backingScaleFactor ?? 2)
      self.session = session
      session.didClose = { [weak self] in
        guard let self, self.generation == token else { return }
        self.cleanUp()
        dismiss()
      }
      session.whileTracking = { [weak self, weak bar] in
        guard let self else { return }
        bar?.switchAtPointer(from: self)
      }
      let gap = theme.vars.spacing1
      DispatchQueue.main.async { [weak self] in
        guard let self, self.generation == token else { return }
        guard let window = self.window else {
          self.cancel()
          dismiss()
          return
        }
        self.closeObserver = NotificationCenter.default.addObserver(
          forName: NSWindow.willCloseNotification, object: window, queue: .main
        ) { [weak self] _ in
          MainActor.assumeIsolated {
            self?.cancel()
            dismiss()
          }
        }
        var location = NSPoint(x: 0, y: 0)
        if let point {
          location = NSPoint(x: point.x, y: self.bounds.height - point.y)
        } else {
          switch side {
          case .bottom:
            location.y = 0
            switch align {
            case .start: location.x = 0
            case .center: location.x = self.bounds.midX
            case .end: location.x = self.bounds.width
            }
          case .top:
            location.y = self.bounds.height + gap
            switch align {
            case .start: location.x = 0
            case .center: location.x = self.bounds.midX
            case .end: location.x = self.bounds.width
            }
          case .leading:
            location.x = -gap
            switch align {
            case .start: location.y = self.bounds.height
            case .center: location.y = self.bounds.midY
            case .end: location.y = 0
            }
          case .trailing:
            location.x = self.bounds.width + gap
            switch align {
            case .start: location.y = self.bounds.height
            case .center: location.y = self.bounds.midY
            case .end: location.y = 0
            }
          }
        }
        session.present(
          at: location, in: self,
          side: point == nil ? side : .bottom,
          align: point == nil ? align : .start)
      }
    }

    private func cleanUp() {
      if let closeObserver { NotificationCenter.default.removeObserver(closeObserver) }
      closeObserver = nil
      session = nil
    }

    func cancel() {
      generation += 1
      session?.cancel()
      cleanUp()
    }

    deinit {
      if let closeObserver { NotificationCenter.default.removeObserver(closeObserver) }
    }
  }
#endif

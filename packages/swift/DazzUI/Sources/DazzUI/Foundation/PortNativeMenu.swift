#if os(Windows) || os(Linux)
  import NativeAPI
  import SwiftUI

  /// GeometryReader's global frame is relative to this backend's content area.
  private struct PortMenuGeometry: Equatable {
    let frame: CGRect
    let shown: Bool
    let presentation: MenuPresentation
    let canSwitch: Bool
    let windowID: WindowId?
  }

  internal struct PortNativeMenuAnchor: SwiftUI.View {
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
    @Environment(\.dazzWindow) private var window
    @State private var anchor = PortNativeMenuController()

    var body: some SwiftUI.View {
      // Register the binding read during evaluation, before the layout closure.
      let shown = isPresented
      return GeometryReader { geometry in
        let snapshot = PortMenuGeometry(
          frame: geometry.frame(in: .global), shown: shown, presentation: presentation,
          canSwitch: menuID != nil && hasEntries, windowID: window?.id)
        SwiftUI.Color.clear
          .onAppear { update(snapshot) }
          .onChange(of: snapshot) { update($0) }
          .onDisappear { anchor.detach() }
      }
    }

    private func update(_ geometry: PortMenuGeometry) {
      anchor.frame = geometry.frame
      anchor.switchMenu = switchMenu
      anchor.canSwitch = geometry.canSwitch
      bar?.add(anchor)
      let target = window ?? WindowManager.shared.getCurrent() ?? Application.shared.getPrimaryWindow()
      let binding = $isPresented
      anchor.update(
        window: target, shown: geometry.shown, presentation: presentation,
        entries: entries, theme: theme, side: side, align: align, point: point, bar: bar,
        dismiss: { binding.wrappedValue = false })
    }
  }

  @MainActor
  internal final class PortNativeMenuController {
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
      entries: [NativeMenuEntry], theme: Theme, side: PopoverSide = .bottom, align: MenuAlign,
      point: CGPoint?, bar: NativeMenuBar?, dismiss: @escaping () -> Void
    ) {
      update(
        window: window, shown: shown, presentation: presentation,
        entries: { entries }, theme: theme, side: side, align: align, point: point, bar: bar,
        dismiss: dismiss)
    }

    func update(
      window: NativeAPI.Window?, shown: Bool, presentation: MenuPresentation,
      entries: () -> [NativeMenuEntry], theme: Theme, side: PopoverSide = .bottom, align: MenuAlign,
      point: CGPoint?, bar: NativeMenuBar?, dismiss: @escaping () -> Void
    ) {
      let changed = self.presentation != nil && self.presentation != presentation
      self.presentation = presentation
      if self.window?.id != window?.id {
        detach()
        self.window = window
        listener = window?.addListener { [weak self] event in
          switch event {
          case .closed, .resized:
            guard self?.session != nil else { return }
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
      let session = NativeMenuSession(entries: entries(), theme: theme)
      self.session = session
      session.didClose = { [weak self] in
        guard let self, self.generation == token else { return }
        self.session = nil
        dismiss()
      }
      session.whileTracking = { [weak self, weak bar] in
        if let self { bar?.switchAtPointer(from: self) }
      }
      let gap = theme.vars.spacing1
      let x: CGFloat
      let y: CGFloat
      let placement: NativeAPI.Placement
      if let point {
        x = frame.minX + point.x
        y = frame.minY + point.y
        placement = .bottomStart
      } else {
        switch side {
        case .bottom:
          y = frame.maxY
          switch align {
          case .start: x = frame.minX
          case .center: x = frame.midX
          case .end: x = frame.maxX
          }
        case .top:
          y = frame.minY - gap
          switch align {
          case .start: x = frame.minX
          case .center: x = frame.midX
          case .end: x = frame.maxX
          }
        case .leading:
          x = frame.minX - gap
          switch align {
          case .start: y = frame.minY
          case .center: y = frame.midY
          case .end: y = frame.maxY
          }
        case .trailing:
          x = frame.maxX + gap
          switch align {
          case .start: y = frame.minY
          case .center: y = frame.midY
          case .end: y = frame.maxY
          }
        }
        placement = NativeMenuSession.placement(side: side, align: align)
      }
      session.present(
        strategy: .relativeWithWindowAndOffset(window, offset: NativeAPI.Point(x: x, y: y)),
        placement: placement)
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
#endif

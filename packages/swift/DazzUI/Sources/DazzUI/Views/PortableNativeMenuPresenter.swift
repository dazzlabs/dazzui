#if (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
  import Foundation
  import NativeAPI
  import SwiftUI

  /// The app's language menus include separators and nested language lists.
  /// Keep their existing triggers, but let Win32/GTK draw and track the popup.
  struct PortableNativeMenuPresenter: SwiftUI.View {
    @Binding var isPresented: Bool
    let entries: () -> [PlatformMenuEntry]
    @Environment(\.nativeWindow) private var window
    @StateObject private var session = PortableNativeMenuSession()

    private struct Anchor: Equatable {
      let frame: CGRect
      let isPresented: Bool
    }

    var body: some SwiftUI.View {
      let shown = isPresented
      GeometryReader { geometry in
        let anchor = Anchor(frame: geometry.frame(in: .global), isPresented: shown)
        Color.clear
          .onAppear { update(anchor) }
          .onChange(of: anchor) { update($0) }
          .onDisappear { session.cancel() }
      }
    }

    private func update(_ anchor: Anchor) {
      guard anchor.isPresented else {
        session.cancel()
        return
      }
      guard let window else {
        isPresented = false
        return
      }
      session.present(window: window, frame: anchor.frame, entries: entries()) {
        isPresented = false
      }
    }
  }

  @MainActor
  private final class PortableNativeMenuSession: ObservableObject {
    private var menu: NativeAPI.Menu?
    private var menuListener: ListenerId?
    private var itemListeners: [(NativeAPI.MenuItem, ListenerId)] = []
    private var pendingOpen: NativeAPI.RunLoopTimer?
    private var dismiss: (() -> Void)?
    private var generation = 0

    func present(
      window: NativeAPI.Window, frame: CGRect, entries: [PlatformMenuEntry],
      dismiss: @escaping () -> Void
    ) {
      guard menu == nil else { return }
      guard let menu = NativeAPI.Menu.create() else {
        dismiss()
        return
      }
      self.menu = menu
      self.dismiss = dismiss
      generation += 1
      let token = generation
      fill(menu, entries: entries)
      menuListener = menu.addListener { [weak self] event in
        guard case .closed = event else { return }
        // GTK can announce closure before delivering the selected item. Keep
        // its listeners alive until the current event has finished dispatching.
        DispatchQueue.main.async {
          guard let self, self.generation == token else { return }
          self.finish()
        }
      }
      // Win32 tracks menus synchronously; enter its loop after rendering ends.
      pendingOpen = NativeAPI.RunLoopTimer(milliseconds: 1) { [weak self] in
        guard let self, self.generation == token else { return }
        let timer = self.pendingOpen
        self.pendingOpen = nil
        timer?.invalidate()
        guard
          let position = PositioningStrategy.relativeWithWindowAndOffset(
            window, offset: NativeAPI.Point(x: frame.minX, y: frame.maxY + 4))
        else {
          self.finish()
          return
        }
        let opened = menu.open(position, placement: .bottomStart)
        #if os(Windows)
          _ = opened
          self.finish()
        #else
          if !opened { self.finish() }
        #endif
      }
    }

    private func fill(_ menu: NativeAPI.Menu, entries: [PlatformMenuEntry]) {
      for entry in entries {
        switch entry {
        case .separator:
          menu.addSeparator()
        case .submenu(let title, let children):
          guard let item = NativeAPI.MenuItem.createWithLabelAndType(title, type: .submenu),
            let submenu = NativeAPI.Menu.create()
          else { continue }
          fill(submenu, entries: children)
          item.setSubmenu(submenu)
          menu.addItem(item)
        case .item(let title, let checked, let enabled, let action):
          guard
            let item = NativeAPI.MenuItem.createWithLabelAndType(
              title, type: checked == nil ? .normal : .checkbox)
          else { continue }
          item.setEnabled(enabled)
          item.setState(checked == true ? .checked : .unchecked)
          let listener = item.addListener { event in
            guard enabled, case .itemClicked = event else { return }
            action()
          }
          itemListeners.append((item, listener))
          menu.addItem(item)
        }
      }
    }

    func cancel() {
      _ = menu?.close()
      finish()
    }

    private func finish() {
      generation += 1
      pendingOpen?.invalidate()
      pendingOpen = nil
      if let menuListener { _ = menu?.removeListener(menuListener) }
      menuListener = nil
      for (item, listener) in itemListeners { _ = item.removeListener(listener) }
      itemListeners.removeAll()
      menu = nil
      let dismiss = self.dismiss
      self.dismiss = nil
      dismiss?()
    }
  }
#endif

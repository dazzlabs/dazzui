import SwiftUI

#if os(macOS)
  import AppKit
#endif

/// One row of a native menu, including the rows `LanguageMenu` writes.
public enum PlatformMenuEntry {
  /// A row. `checked` left `nil` draws a plain row; a boolean gets AppKit's
  /// checkmark column, the way the language menus mark the current pick.
  case item(String, checked: Bool? = nil, enabled: Bool = true, action: () -> Void)
  case separator
  case submenu(String, [PlatformMenuEntry])
}

#if os(macOS)
  /// Builds an `NSMenu` from entries. `NSMenuItem.target` is weak, so each
  /// row's action lives in a target the item itself retains.
  public enum NativeMenuBuilder {
    public static func menu(_ entries: [PlatformMenuEntry]) -> NSMenu {
      let menu = NSMenu()
      menu.autoenablesItems = false
      for entry in entries {
        switch entry {
        case .item(let title, let checked, let enabled, let action):
          let item = NSMenuItem(
            title: title, action: #selector(NativeMenuTarget.fire(_:)), keyEquivalent: "")
          let target = NativeMenuTarget(action)
          item.target = target
          item.representedObject = target
          item.isEnabled = enabled
          if let checked {
            item.state = checked ? .on : .off
          }
          menu.addItem(item)
        case .separator:
          menu.addItem(.separator())
        case .submenu(let title, let children):
          let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
          item.submenu = Self.menu(children)
          menu.addItem(item)
        }
      }
      return menu
    }
  }

  private final class NativeMenuTarget: NSObject {
    let action: () -> Void

    init(_ action: @escaping () -> Void) {
      self.action = action
    }

    @objc func fire(_ sender: Any?) {
      action()
    }
  }

  extension View {
    /// Opens the platform's own menu under this view while `isPresented` is
    /// set: the menu's top edge 4pt under the trigger, centred on it, and `isPresented`
    /// goes back to false once the menu closes, so the trigger can draw its
    /// open state while the menu is up.
    ///
    /// An `NSMenu` rather than `SwiftUI.Menu`: that one flattens its label into
    /// a native pop-up button and opens as a pull-down over the label, where the
    /// deck's trigger keeps its own box and the list drops under it.
    public func nativeMenu(
      isPresented: Binding<Bool>,
      entries: @escaping () -> [PlatformMenuEntry]
    ) -> some View {
      background(NativeMenuPresenter(isPresented: isPresented, entries: entries))
    }
  }

  /// The invisible anchor under the trigger. It takes no clicks of its own —
  /// the trigger above it does — and only lends the menu its frame.
  private struct NativeMenuPresenter: NSViewRepresentable {
    @Binding var isPresented: Bool
    let entries: () -> [PlatformMenuEntry]

    /// How far under the trigger the menu starts — the `+ 4` in
    /// `openNativeMenuBelow`.
    private static let gap: CGFloat = 4

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> PlatformMenuAnchorView {
      PlatformMenuAnchorView()
    }

    func updateNSView(_ view: PlatformMenuAnchorView, context: Context) {
      guard isPresented, !context.coordinator.showing else { return }
      context.coordinator.showing = true
      let entries = entries
      let isPresented = $isPresented
      // After this update has rendered the trigger's open state: `popUp` runs
      // the menu's own event loop and only returns once it has closed.
      DispatchQueue.main.async {
        let menu = NativeMenuBuilder.menu(entries())
        let width = menu.size.width
        // The view is unflipped, so y runs up: the menu's top-left corner sits
        // the gap below the view's foot, centred on it.
        let point = NSPoint(x: view.bounds.midX - width / 2, y: -Self.gap)
        menu.popUp(positioning: nil, at: point, in: view)
        context.coordinator.showing = false
        isPresented.wrappedValue = false
      }
    }

    final class Coordinator {
      var showing = false
    }
  }

  private final class PlatformMenuAnchorView: NSView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
  }
#elseif (os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY
  extension View {
    public func nativeMenu(
      isPresented: Binding<Bool>, entries: @escaping () -> [PlatformMenuEntry]
    ) -> some View {
      background(PortableNativeMenuPresenter(isPresented: isPresented, entries: entries))
    }
  }
#else
  extension View {
    public func nativeMenu(
      isPresented: Binding<Bool>, entries: @escaping () -> [PlatformMenuEntry]
    ) -> some View {
      floatingPanel(isPresented: isPresented, gap: 4, modal: true) { _ in
        WorkbenchMenuItems(entries: entries()) { isPresented.wrappedValue = false }
      }
    }
  }

  private struct WorkbenchMenuItems: View {
    let entries: [PlatformMenuEntry]
    let dismiss: () -> Void
    @Environment(\.theme) private var theme
    @State private var submenu: [PlatformMenuEntry]?

    var body: some View {
      ScrollView {
        VStack(alignment: .leading, spacing: theme.vars.spacing1) {
          if submenu != nil {
            Button("Back", variant: .plain) { submenu = nil }
          }
          ForEach(Array((submenu ?? entries).enumerated()), id: \.offset) { item in
            switch item.element {
            case .separator:
              Divider()
            case .submenu(let title, let children):
              Button(title, variant: .plain, action: { submenu = children })
            case .item(let title, let checked, let enabled, let action):
              NavItem(title, active: checked == true, size: .small, enabled: enabled) {
                dismiss()
                action()
              }
            }
          }
        }
        .padding(6)
      }
      .frame(width: 250, height: 330)
      .background(theme.vars.colorSurface)
      .border(theme.vars.colorBorder)
    }
  }
#endif

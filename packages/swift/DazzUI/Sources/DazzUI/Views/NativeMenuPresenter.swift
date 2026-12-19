import NativeAPI
import SwiftUI

/// A selectable row, separator or nested group in a platform menu.
public enum PlatformMenuEntry {
  /// A nil check state draws a plain row.
  case item(String, checked: Bool? = nil, enabled: Bool = true, action: () -> Void)
  case separator
  case submenu(String, [PlatformMenuEntry])
}

extension SwiftUI.View {
  /// Opens a menu centred four points below its trigger. The presentation
  /// preference of the trigger and its descendants remains unchanged.
  @ViewBuilder
  public func nativeMenu(
    isPresented: Binding<Bool>, entries: @escaping () -> [PlatformMenuEntry]
  ) -> some SwiftUI.View {
    if canPresentNativeMenus {
      background {
        SwiftUI.Color.clear
          .nativeMenu(
            isPresented: isPresented, explicit: true,
            entries: { PlatformMenuEntry.menuItems(entries()).map(NativeMenuEntry.item) },
            align: .center)
          .offset(y: 4)
      }
    } else {
      floatingPanel(isPresented: isPresented, gap: 4, modal: true) { _ in
        MenuSheet {
          MenuRows(items: PlatformMenuEntry.menuItems(entries()), tint: .neutral) {
            isPresented.wrappedValue = false
          }
        }
      }
    }
  }
}

@MainActor
public enum NativeMenuBuilder {
  /// The returned menu owns its items and their actions. Keep it alive while open.
  public static func menu(_ entries: [PlatformMenuEntry]) -> NativeAPI.Menu? {
    guard canPresentNativeMenus, let menu = NativeAPI.Menu.create() else { return nil }
    fill(menu, entries: PlatformMenuEntry.menuItems(entries).map(NativeMenuEntry.item)) {
      item, choice in
      guard !choice.disabled, let action = choice.onSelect else { return }
      item.addListener { event in
        if case .itemClicked = event { action() }
      }
    }
    return menu
  }

  static func fill(
    _ menu: NativeAPI.Menu, entries: [NativeMenuEntry],
    configure: (NativeAPI.MenuItem, MenuItem) -> Void
  ) {
    for entry in entries {
      switch entry {
      case .heading(let title):
        guard let item = NativeAPI.MenuItem.createWithLabelAndType(title, type: .normal) else {
          continue
        }
        item.setEnabled(false)
        menu.addItem(item)
      case .item(let choice):
        if choice.isSeparator {
          menu.addSeparator()
          continue
        }
        let type: NativeAPI.MenuItemType =
          choice.items != nil ? .submenu : (choice.checked == nil ? .normal : .checkbox)
        // A hint is text only. It must never register an accelerator.
        let label = choice.nativeShortcut.map { choice.label + "\t" + $0 } ?? choice.label
        guard let item = NativeAPI.MenuItem.createWithLabelAndType(label, type: type) else {
          continue
        }
        item.setEnabled(!choice.disabled)
        if let checked = choice.checked {
          item.setState(checked ? .checked : .unchecked)
        }
        if let children = choice.items {
          guard let submenu = NativeAPI.Menu.create() else { continue }
          fill(submenu, entries: children.map(NativeMenuEntry.item), configure: configure)
          item.setSubmenu(submenu)
        }
        configure(item, choice)
        menu.addItem(item)
      }
    }
  }
}

private extension PlatformMenuEntry {
  static func menuItems(_ entries: [PlatformMenuEntry], prefix: String = "") -> [MenuItem] {
    entries.enumerated().map { index, entry in
      let id = "\(prefix)\(index)"
      switch entry {
      case .separator:
        return .separator(id: "sep-\(id)")
      case .submenu(let title, let children):
        return MenuItem(
          id: "sub-\(id)-\(title)",
          label: title,
          items: menuItems(children, prefix: "\(id)-")
        )
      case .item(let title, let checked, let enabled, let action):
        return MenuItem(
          id: "item-\(id)-\(title)",
          label: title,
          checked: checked,
          disabled: !enabled,
          onSelect: action
        )
      }
    }
  }
}

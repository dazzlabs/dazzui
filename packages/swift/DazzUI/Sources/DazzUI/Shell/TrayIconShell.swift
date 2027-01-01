import NativeAPI
import SwiftUI

/// The tray — menu bar on macOS, notification area on Windows and Linux —
/// shell every desktop app in the family draws the same way: the app's icon,
/// a tooltip naming the app, a left click that brings the main window back,
/// and a right-click menu with Show, Settings, Check for Updates and Quit.
///
/// DazzDesk, DazzCal, BeyondTranslate and DazzBuild each carried one of
/// these (two on `NSStatusItem`, two on NativeAPI). NativeAPI owns the
/// primitive — ``NativeAPI/TrayIcon``, ``NativeAPI/Menu`` — and this owns the
/// pattern: it builds the menu, keeps the icon's visibility in a
/// `NativeAPI.Preferences` key so a "Show tray icon" setting survives a
/// relaunch, and disposes everything it created on ``stop()``.
///
/// ```swift
/// @StateObject private var tray = TrayIconShell()
///
/// .onAppear {
///   tray.start(
///     configuration: .init(extraItems: [.init("Lock", id: "lock") { lock() }]),
///     actions: .init(openSettings: { settingsOpen = true })
///   )
/// }
/// .onDisappear { tray.stop() }
/// ```
@MainActor
public final class TrayIconShell: ObservableObject {
  /// The preferences key `isVisible` is stored under (after `keyPrefix`).
  public static let visibilityKey = "tray.isVisible"

  /// What the shell knows about the icon before it is shown.
  public struct Configuration {
    /// The tray icon's identifier. Defaults to `"<app identifier>.tray"`, or
    /// `"dazzui.tray"` when the app has no identifier.
    public var identifier: String?
    /// The tooltip. Defaults to the application's name.
    public var tooltip: String?
    /// The icon. Defaults to the application's icon as the system has it;
    /// pass `Image.fromFile(...)` for a bundled tray-specific image.
    public var icon: NativeAPI.Image?
    /// Entries the app adds to the menu, after the title block and before
    /// Settings. A disabled entry reads as a status line.
    public var extraItems: [TrayMenuItem]
    /// Whether the standard menu includes Check for Updates. It is only
    /// added when the action is supplied, so this only needs to be `false`
    /// to force it off.
    public var showsCheckForUpdates: Bool

    public init(
      identifier: String? = nil,
      tooltip: String? = nil,
      icon: NativeAPI.Image? = nil,
      extraItems: [TrayMenuItem] = [],
      showsCheckForUpdates: Bool = true
    ) {
      self.identifier = identifier
      self.tooltip = tooltip
      self.icon = icon
      self.extraItems = extraItems
      self.showsCheckForUpdates = showsCheckForUpdates
    }
  }

  /// One app-specific menu entry.
  public struct TrayMenuItem: Identifiable {
    public var id: String
    public var label: String
    public var isEnabled: Bool
    public var action: (() -> Void)?

    /// An action. `nil` makes the row a status line the user cannot press.
    public init(
      _ label: String,
      id: String,
      isEnabled: Bool = true,
      action: (() -> Void)? = nil
    ) {
      self.id = id
      self.label = label
      self.isEnabled = isEnabled
      self.action = action
    }
  }

  /// What the standard menu items do. Every one has a default; an app
  /// overrides the ones it owns — `openSettings` opens its settings window,
  /// `checkForUpdates` runs its updater.
  public struct Actions {
    /// Brings the main window back: shown, restored and focused.
    public var show: () -> Void
    public var openSettings: (() -> Void)?
    public var checkForUpdates: (() -> Void)?
    public var quit: () -> Void

    public init(
      show: @escaping () -> Void = { Self.showMainWindow() },
      openSettings: (() -> Void)? = nil,
      checkForUpdates: (() -> Void)? = nil,
      quit: @escaping () -> Void = { Application.shared.quit(0) }
    ) {
      self.show = show
      self.openSettings = openSettings
      self.checkForUpdates = checkForUpdates
      self.quit = quit
    }

    /// The default: the first window, or the app's activation if it has none.
    public static func showMainWindow() {
      _ = Application.shared.show()
      guard let window = Application.shared.getPrimaryWindow() else { return }
      window.restore()
      window.show()
      window.focus()
    }
  }

  /// The localized labels of the standard menu items.
  public struct Labels {
    public var show: String
    public var settings: String
    public var checkForUpdates: String
    public var quit: String

    public init(
      show: String = "Show",
      settings: String = "Settings…",
      checkForUpdates: String = "Check for Updates…",
      quit: String = "Quit"
    ) {
      self.show = show
      self.settings = settings
      self.checkForUpdates = checkForUpdates
      self.quit = quit
    }
  }

  /// Whether the icon is on screen — the stored preference while the shell
  /// is stopped, the icon's real state while it runs.
  @Published public private(set) var isVisible: Bool
  /// Whether ``start(configuration:actions:labels:)`` has run and ``stop()``
  /// has not.
  public private(set) var isRunning = false

  /// Where `isVisible` is kept between launches; `nil` when the platform has
  /// no preferences store or the caller passed none.
  public let preferences: NativeAPI.Preferences?
  /// The prefix `isVisible` is stored under.
  public let keyPrefix: String

  private var trayIcon: TrayIcon?
  private var trayListener: ListenerId?
  private var menu: NativeAPI.Menu?
  private var items: [NativeAPI.MenuItem] = []
  private var itemListeners: [(NativeAPI.MenuItem, ListenerId)] = []
  private var itemActions: [MenuItemId: () -> Void] = [:]

  /// - Parameters:
  ///   - preferences: the store `isVisible` is kept in; the application's own
  ///     by default. Pass `nil` to keep the flag in memory only.
  ///   - keyPrefix: the key becomes `"<prefix>.tray.isVisible"`.
  ///   - defaultVisible: the value before anything is stored.
  public init(
    preferences: NativeAPI.Preferences? = NativeAPI.Preferences.create(),
    keyPrefix: String = "dazzui",
    defaultVisible: Bool = true
  ) {
    self.preferences = NativeAPI.Preferences.isSupported() ? preferences : nil
    self.keyPrefix = keyPrefix
    let stored = self.preferences?.get(
      Self.visibilityKey(keyPrefix), defaultValue: defaultVisible ? "true" : "false")
    switch stored {
    case "false": isVisible = false
    case "true": isVisible = true
    default: isVisible = defaultVisible
    }  }

  /// Shows the icon and installs the menu. Does nothing twice, or where
  /// `TrayManager.isSupported()` is false.
  public func start(
    configuration: Configuration = Configuration(),
    actions: Actions = Actions(),
    labels: Labels = Labels()
  ) {
    guard !isRunning, TrayManager.shared.isSupported() else { return }
    let identifier = configuration.identifier
      ?? AppInfo.shared.getIdentifier().map { "\($0).tray" }
      ?? "dazzui.tray"
    guard let icon = TrayIcon.createWithIdentifier(identifier) else { return }

    trayIcon = icon
    isRunning = true
    icon.configurePlatformDefaults()

    if let image = configuration.icon
      ?? AppInfo.shared.getIdentifier().flatMap({ Application.shared.resolveAppMetadata($0).icon })
    {
      icon.setIcon(image)
    }
    icon.setTooltip(configuration.tooltip ?? AppInfo.shared.getName() ?? "")
    icon.setContextMenuTrigger(.rightClicked)

    trayListener = icon.addListener { [weak self] event in
      switch event {
      case .clicked, .doubleClicked:
        Task { @MainActor [weak self] in self?.runningActions.show() }
      case .rightClicked:
        break
      }
    }

    installMenu(configuration: configuration, actions: actions, labels: labels)
    _ = icon.setVisible(isVisible)
  }

  /// Removes the icon and disposes the menu and its items.
  public func stop() {
    guard isRunning || trayIcon != nil else { return }
    isRunning = false
    if let trayListener, let trayIcon { _ = trayIcon.removeListener(trayListener) }
    if let trayIcon {
      _ = trayIcon.setVisible(false)
      trayIcon.setContextMenu(nil)
      trayIcon.dispose()
    }
    trayListener = nil
    trayIcon = nil
    menu?.dispose()
    menu = nil
    for (item, listener) in itemListeners { _ = item.removeListener(listener) }
    itemListeners.removeAll()
    for item in items { item.dispose() }
    items.removeAll()
    itemActions.removeAll()
  }

  /// Shows or hides the icon and stores the choice, so the next launch
  /// starts the same way.
  public func setVisible(_ visible: Bool) {
    guard visible != isVisible else { return }
    isVisible = visible
    _ = trayIcon?.setVisible(visible)
    _ = preferences?.set(
      Self.visibilityKey(keyPrefix), value: visible ? "true" : "false")
  }

  /// Toggles ``isVisible``.
  public func toggleVisibility() { setVisible(!isVisible) }

  private var runningActions = Actions()

  private func installMenu(configuration: Configuration, actions: Actions, labels: Labels) {
    guard let icon = trayIcon, let menu = NativeAPI.Menu.create() else { return }
    runningActions = actions

    var newItems: [NativeAPI.MenuItem] = []
    var newListeners: [(NativeAPI.MenuItem, ListenerId)] = []
    var newActions: [MenuItemId: () -> Void] = [:]

    func append(_ label: String, id: String, enabled: Bool = true, action: (() -> Void)?) {
      guard let item = NativeAPI.MenuItem.createWithLabelAndType(label, type: .normal) else { return }
      item.setEnabled(enabled && action != nil)
      if let action {
        // Linux D-Bus menus deliver the click to the item, not the menu;
        // let native dispatch finish before Quit disposes the clicked item.
        let listener = item.addListener { event in
          guard case .itemClicked = event else { return }
          Task { @MainActor in action() }
        }
        newListeners.append((item, listener))
        newActions[item.id] = action
      }
      menu.addItem(item)
      newItems.append(item)
    }

    append(labels.show, id: A11yID.Tray.show, action: actions.show)

    if !configuration.extraItems.isEmpty {
      menu.addSeparator()
      for entry in configuration.extraItems {
        append(entry.label, id: entry.id, enabled: entry.isEnabled, action: entry.action)
      }
    }

    if actions.openSettings != nil {
      menu.addSeparator()
      append(labels.settings, id: A11yID.Tray.settings, action: actions.openSettings)
    }

    if configuration.showsCheckForUpdates, let check = actions.checkForUpdates {
      append(
        labels.checkForUpdates, id: A11yID.Tray.checkForUpdates,
        action: check)
    }

    menu.addSeparator()
    append(labels.quit, id: A11yID.Tray.quit, action: actions.quit)

    let previousMenu = self.menu
    let previousItems = items
    let previousListeners = itemListeners

    self.menu = menu
    items = newItems
    itemListeners = newListeners
    itemActions = newActions
    icon.setContextMenu(menu)

    previousMenu?.dispose()
    for (item, listener) in previousListeners { _ = item.removeListener(listener) }
    for item in previousItems { item.dispose() }
  }

  private static func visibilityKey(_ prefix: String) -> String {
    prefix.isEmpty ? visibilityKey : "\(prefix).\(visibilityKey)"
  }
}

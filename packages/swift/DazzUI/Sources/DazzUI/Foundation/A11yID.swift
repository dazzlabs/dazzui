import SwiftUI

/// Stable accessibility identifiers for verification and assistive technology.
///
/// DazzDesk and BeyondTranslate each kept an `A11yID` enum with the same
/// convention — a dotted path from the area of the window to the control,
/// `settings.appearance.themeMode` — and DazzDesk's said so: "aligned with
/// BeyondTranslate's A11yID convention". The convention lives here now, with
/// the identifiers for the shell pieces DazzUI draws (the tray menu, the
/// settings pages) and a way for an app to extend it to its own areas.
///
/// ```swift
/// struct IDs {
///   static let workbench = A11yID.area("workbench")
///   static let sidebarSettings = workbench.id("sidebar.settings")
/// }
/// ```
///
/// Attach one with ``SwiftUI/View/accessibilityIdentifier(_:)``; DazzUI's own
/// shell components already carry theirs.
public enum A11yID {
  /// The identifiers of the standard tray menu ``TrayIconShell`` builds.
  public enum Tray {
    public static let show = "tray.show"
    public static let settings = "tray.settings"
    public static let checkForUpdates = "tray.checkForUpdates"
    public static let quit = "tray.quit"
  }

  /// The identifiers of the settings window's navigation and pages.
  public enum Settings {
    public static let window = "settings.window"
    /// The rail entry for a tab identifier: `settings.rail.appearance`.
    public static func rail(_ tab: String) -> String { "settings.rail.\(tab)" }

    public enum Appearance {
      public static let language = "settings.appearance.language"
      public static let themeFamily = "settings.appearance.themeFamily"
      public static let appearanceMode = "settings.appearance.appearanceMode"
      public static let liquidGlass = "settings.appearance.liquidGlass"
    }

    public enum General {
      public static let showTrayIcon = "settings.general.showTrayIcon"
      public static let launchAtLogin = "settings.general.launchAtLogin"
    }

    public enum About {
      public static let version = "settings.about.version"
      public static let checkForUpdates = "settings.about.checkForUpdates"
    }
  }

  /// A registry for one area of an app: `area("workbench").id("sidebar")`
  /// is `workbench.sidebar`.
  public struct Area: Sendable, Hashable {
    public let path: String

    public init(_ path: String) {
      self.path = path
    }

    /// The identifier of `element` inside this area.
    public func id(_ element: String) -> String { "\(path).\(element)" }

    /// A nested area: `area("settings").area("appearance")`.
    public func area(_ nested: String) -> Area { Area("\(path).\(nested)") }
  }

  /// An app's own area, to keep its identifiers under one prefix.
  public static func area(_ path: String) -> Area { Area(path) }
}

public extension View {
  /// Sets the accessibility identifier of an element in an ``A11yID/Area``.
  func accessibilityID(_ area: A11yID.Area, _ element: String) -> some View {
    accessibilityIdentifier(area.id(element))
  }
}

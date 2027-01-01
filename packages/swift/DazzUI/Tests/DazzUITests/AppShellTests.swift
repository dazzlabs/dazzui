import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
final class AppShellTests: XCTestCase {
  // MARK: - AppearanceStore (D3)

  func testAppearanceStoreStartsAtDefaultsAndHoldsChangesInMemory() {
    let store = AppearanceStore(
      defaultFamily: .lime, defaultMode: .dark, preferences: nil, syncNativeAppearance: false)
    XCTAssertEqual(store.themeFamily, .lime)
    XCTAssertEqual(store.appearanceMode, .dark)
    XCTAssertEqual(store.surfaceMaterial, .standard)
    XCTAssertNil(store.preferences)

    store.themeFamily = .cobalt
    store.appearanceMode = .light
    store.surfaceMaterial = .glass
    XCTAssertEqual(store.themeFamily, .cobalt)
    XCTAssertEqual(store.appearanceMode, .light)
    XCTAssertEqual(store.surfaceMaterial, .glass)

    store.reset(defaultFamily: .lime, defaultMode: .system)
    XCTAssertEqual(store.themeFamily, .lime)
    XCTAssertEqual(store.appearanceMode, .system)
    XCTAssertEqual(store.surfaceMaterial, .standard)
  }

  func testAppearanceStoreResolvesThemeNameAgainstTheMode() {
    let store = AppearanceStore(
      defaultFamily: .lime, defaultMode: .dark, preferences: nil, syncNativeAppearance: false)
    XCTAssertEqual(store.effectiveColorScheme, .dark)
    XCTAssertEqual(store.themeName.colorScheme, .dark)
  }

  // MARK: - A11yID (D6)

  func testA11yIDRegistryBuildsDottedPaths() {
    XCTAssertEqual(A11yID.Tray.show, "tray.show")
    XCTAssertEqual(A11yID.Settings.rail("appearance"), "settings.rail.appearance")
    XCTAssertEqual(A11yID.area("workbench").id("sidebar.settings"), "workbench.sidebar.settings")
    XCTAssertEqual(
      A11yID.area("settings").area("appearance").id("themeMode"), "settings.appearance.themeMode")
  }

  func testSettingsTabsCarryStableIdentifiers() {
    let tabs = [SettingsTab.appearance(), .general(), .about()]
    XCTAssertEqual(tabs.map(\.id), ["appearance", "general", "about"])
    XCTAssertEqual(Set(tabs.map(\.id)).count, 3)
  }

  func testSettingsViewsConstructWithoutAmbiguity() {
    let store = AppearanceStore(
      defaultFamily: .lime, defaultMode: .light, preferences: nil, syncNativeAppearance: false)
    let toggle = SettingToggle("Show tray icon", subtitle: "Keep in menu bar", checked: true) { _ in
    }
    let dialog = SettingsDialog("Settings", onClose: {}) {
      toggle
    }
    let window = SettingsWindow(tabs: [.appearance(), .general(), .about()]) { tab in
      switch tab.id {
      case "appearance":
        AppearanceSettingsTab(
          store: store,
          languages: [.init(code: "en", label: "English")]
        )
      case "general":
        GeneralSettingsTab(tray: TrayIconShell(preferences: nil))
      default:
        AboutSettingsTab(onCheckForUpdates: {})
      }
    }
    XCTAssertEqual(dialog.title, "Settings")
    XCTAssertEqual(window.tabs.count, 3)
  }

  // MARK: - Shell chrome (D1)

  func testShellChromeClearanceOnlyWhenCollapsedAndNotFullScreen() {
    let platformClearance = WindowChromeMetrics.platformTrafficLightClearance
    #if os(macOS)
      XCTAssertEqual(platformClearance, WindowChromeMetrics.trafficLightClearance)
      XCTAssertEqual(platformClearance, 78)
    #else
      XCTAssertEqual(platformClearance, 0)
    #endif

    // Expanded sidebar never adds leading clearance.
    XCTAssertEqual(ShellChrome().leadingClearance(sidebarIconWidth: 0), 0)
    XCTAssertEqual(ShellChrome().leadingClearance(sidebarIconWidth: 40), 0)

    // Collapsed sidebar subtracts the icon width from platform clearance, clamped at 0.
    let collapsed = ShellChrome(isSidebarCollapsed: true)
    XCTAssertEqual(collapsed.leadingClearance(sidebarIconWidth: 0), platformClearance)
    XCTAssertEqual(collapsed.leadingClearance(sidebarIconWidth: 40), max(0, platformClearance - 40))
    XCTAssertEqual(
      collapsed.leadingClearance(sidebarIconWidth: WindowChromeMetrics.trafficLightClearance), 0)
    XCTAssertEqual(
      collapsed.leadingClearance(sidebarIconWidth: WindowChromeMetrics.trafficLightClearance + 20),
      0)

    // Full-screen windows have no traffic lights, so clearance is always 0.
    let collapsedFullScreen = ShellChrome(isSidebarCollapsed: true, isFullScreen: true)
    XCTAssertEqual(collapsedFullScreen.leadingClearance(sidebarIconWidth: 0), 0)
    XCTAssertEqual(collapsedFullScreen.leadingClearance(sidebarIconWidth: 40), 0)
  }

  func testTrafficLightColoursAreSharedChromeConstants() {
    func argb(_ color: Color) -> UInt32 {
      let c = color.srgbBytes(in: .light)
      return UInt32(c.a) << 24 | UInt32(c.r) << 16 | UInt32(c.g) << 8 | UInt32(c.b)
    }
    XCTAssertEqual(argb(WindowChromeMetrics.trafficLightClose), 0xFFFF5F57)
    XCTAssertEqual(argb(WindowChromeMetrics.trafficLightMinimize), 0xFFFEBC2E)
    XCTAssertEqual(argb(WindowChromeMetrics.trafficLightZoom), 0xFF28C840)
  }

  // MARK: - Tray shell (D2)

  func testTrayIconShellKeepsVisibilityInMemoryWithoutPreferences() {
    let tray = TrayIconShell(preferences: nil, defaultVisible: true)
    XCTAssertTrue(tray.isVisible)
    XCTAssertFalse(tray.isRunning)
    tray.setVisible(false)
    XCTAssertFalse(tray.isVisible)
    tray.toggleVisibility()
    XCTAssertTrue(tray.isVisible)
    // Nothing was started, so stopping is a no-op that leaves the flag alone.
    tray.stop()
    XCTAssertTrue(tray.isVisible)
  }

  // MARK: - Omarchy reader seam (D9)

  func testOmarchySourceReadsThroughAnInMemoryReader() {
    let reader = InMemoryOmarchyReader(
      files: [
        "/omarchy/current/theme/colors.toml": """
          background = "#1a1b26"
          foreground = "#c0caf5"
          accent = "#7aa2f7"
          """,
        "/omarchy/current/theme.name": "Tokyo Night\n",
        "/omarchy/current/theme/light.mode": "",
        "/omarchy/config/shell.toml": """
          [font]
          base-size = 14
          [spacing]
          scale = 1.25
          """,
      ],
      locations: OmarchySourceLocations(
        themeDirectories: ["/omarchy/current"], userConfigDirectory: "/omarchy/config"))
    let palette = readOmarchyPalette(reader: reader)
    XCTAssertEqual(palette?.name, "Tokyo Night")
    XCTAssertEqual(palette?.colorScheme, .light)
    XCTAssertEqual(palette?.shellStyle.fontBaseSize, 14)
    XCTAssertEqual(palette?.shellStyle.spacingScale, 1.25)
    XCTAssertEqual(OmarchySource(directory: nil, config: nil, reader: reader).watchPaths.count, 3)
  }

  func testOmarchySourceFallsBackToNoPaletteWhenFilesAreMissing() {
    let reader = InMemoryOmarchyReader(files: [:])
    XCTAssertNil(readOmarchyPalette(reader: reader))
  }

  func testOmarchyThemeForwardsCustomReader() {
    let reader = InMemoryOmarchyReader(files: [:])
    let view = OmarchyTheme(fallback: .default, reader: reader) { EmptyView() }
    XCTAssertTrue(view.reader as AnyObject === reader)
    _ = view.body
  }

  func testInMemoryOmarchyReaderUpdatesTextAndNotifiesWatchers() async {
    let reader = InMemoryOmarchyReader(files: ["/omarchy/current/theme.name": "Initial"])
    XCTAssertEqual(reader.text(at: "/omarchy/current/theme.name"), "Initial")

    let stream = reader.changes(to: ["/omarchy/current"])
    var iterator = stream.makeAsyncIterator()

    reader.set("Updated", at: "/omarchy/current/theme.name")
    XCTAssertEqual(reader.text(at: "/omarchy/current/theme.name"), "Updated")
    let notification: Void? = await iterator.next()
    XCTAssertNotNil(notification)

    reader.set(nil, at: "/omarchy/current/theme.name")
    XCTAssertNil(reader.text(at: "/omarchy/current/theme.name"))
  }

  // MARK: - NativeAPI platform detection

  func testWindowChromePlatformTrafficLightClearanceUsesPlatformDisplayName() {
    XCTAssertEqual(
      WindowChromeMetrics.platformTrafficLightClearance(for: "macOS"),
      WindowChromeMetrics.trafficLightClearance)
    XCTAssertEqual(WindowChromeMetrics.platformTrafficLightClearance(for: "Windows"), 0)
    XCTAssertEqual(WindowChromeMetrics.platformTrafficLightClearance(for: "Linux"), 0)
    XCTAssertEqual(WindowChromeMetrics.platformTrafficLightClearance(for: "Web"), 0)
  }

  func testTouchDeviceDetectionUsesDeviceInfoAndEnvironmentOverride() {
    let touchProcDevices = """
      I: Bus=0018 Vendor=04f3 Product=2a1c Version=0100
      N: Name="Touchscreen"
      B: PROP=2
      """
    let pointerProcDevices = """
      I: Bus=0011 Vendor=0002 Product=0007 Version=01b1
      N: Name="Trackpad"
      B: PROP=5
      """

    XCTAssertTrue(TouchDeviceDetection.hasLinuxDirectTouchDevice(in: touchProcDevices))
    XCTAssertFalse(TouchDeviceDetection.hasLinuxDirectTouchDevice(in: pointerProcDevices))

    XCTAssertEqual(
      TouchDeviceDetection.detectModality(
        environmentValue: " touch ",
        isTouchInputDetectionSupported: { false },
        hasTouchInput: { false }
      ),
      .touch)
    XCTAssertEqual(
      TouchDeviceDetection.detectModality(
        environmentValue: "0",
        isTouchInputDetectionSupported: { true },
        hasTouchInput: { true }
      ),
      .pointer)
    XCTAssertEqual(
      TouchDeviceDetection.detectModality(
        environmentValue: "invalid",
        isTouchInputDetectionSupported: { true },
        hasTouchInput: { true }
      ),
      .touch)
    XCTAssertEqual(
      TouchDeviceDetection.detectModality(
        environmentValue: nil,
        isTouchInputDetectionSupported: { true },
        hasTouchInput: { true }
      ),
      .touch)
    XCTAssertEqual(
      TouchDeviceDetection.detectModality(
        environmentValue: nil,
        isTouchInputDetectionSupported: { true },
        hasTouchInput: { false }
      ),
      .pointer)
    XCTAssertEqual(
      TouchDeviceDetection.detectModality(
        environmentValue: nil,
        isTouchInputDetectionSupported: { false },
        hasTouchInput: { true }
      ),
      .pointer)
  }

  func testLinuxDesktopStyleDetection() {
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["DAZZUI_LINUX_DESKTOP": " kde "]),
      .kde)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["OMARCHY_PATH": "/opt/omarchy"]),
      .omarchy)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "ubuntu:GNOME"]),
      .ubuntu)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "GNOME"]),
      .gnome)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(lookup: { _ in nil }, osName: "Ubuntu"),
      .ubuntu)
  }

  func testLinuxDesktopStyleDetectionOverridesAndXdgPreviews() {
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: [
        "DAZZUI_LINUX_DESKTOP": " UBUNTU ",
        "XDG_CURRENT_DESKTOP": "KDE",
      ]),
      .ubuntu)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: [
        "DAZZUI_LINUX_DESKTOP": "omarchy",
        "XDG_CURRENT_DESKTOP": "GNOME",
      ]),
      .omarchy)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "KDE"]),
      .kde)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "Hyprland"]),
      .omarchy)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "XFCE"]),
      .gnome)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["XDG_CURRENT_DESKTOP": "X-Cinnamon"]),
      .gnome)
  }

  func testLinuxDesktopStyleDetectionInvalidAndOmittedInputs() {
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: [
        "DAZZUI_LINUX_DESKTOP": "invalid",
        "XDG_CURRENT_DESKTOP": "KDE",
      ]),
      .kde)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: [
        "DAZZUI_LINUX_DESKTOP": "kde plasma",
        "XDG_CURRENT_DESKTOP": "ubuntu:GNOME",
      ]),
      .ubuntu)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["DAZZUI_LINUX_DESKTOP": "   "]),
      .gnome)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(environment: ["UNRELATED_VAR": "1"]),
      .gnome)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(lookup: { _ in nil }, osName: nil),
      .gnome)
    XCTAssertEqual(
      LinuxDesktopStyle.detect(lookup: { _ in nil }, osName: ""),
      .gnome)
  }
}

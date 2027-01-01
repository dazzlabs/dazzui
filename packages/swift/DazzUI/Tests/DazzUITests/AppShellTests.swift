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

  // MARK: - Shell chrome (D1)

  func testShellChromeClearanceOnlyWhenCollapsedAndNotFullScreen() {
    XCTAssertEqual(ShellChrome().leadingClearance(sidebarIconWidth: 40), 0)
    XCTAssertEqual(
      ShellChrome(isSidebarCollapsed: true).leadingClearance(sidebarIconWidth: 40),
      WindowChromeMetrics.platformTrafficLightClearance)
    XCTAssertEqual(
      ShellChrome(isSidebarCollapsed: true, isFullScreen: true).leadingClearance(
        sidebarIconWidth: 40),
      0)
    XCTAssertEqual(
      ShellChrome(isSidebarCollapsed: true).leadingClearance(
        sidebarIconWidth: WindowChromeMetrics.platformTrafficLightClearance),
      0)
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
          [colors]
          accent = "#7aa2f7"
          """,
        "/omarchy/current/theme.name": "Tokyo Night\n",
        "/omarchy/current/theme/light.mode": "",
        "/omarchy/config/shell.toml": "opacity = 0.9\n",
      ],
      locations: OmarchySourceLocations(
        themeDirectories: ["/omarchy/current"], userConfigDirectory: "/omarchy/config"))
    let palette = readOmarchyPalette(reader: reader)
    XCTAssertEqual(palette?.name, "Tokyo Night")
    XCTAssertEqual(palette?.colorScheme, .light)
    XCTAssertEqual(palette?.shellStyle.opacity, 0.9)
    XCTAssertEqual(OmarchySource(directory: nil, config: nil, reader: reader).watchPaths.count, 3)
  }

  func testOmarchySourceFallsBackToNoPaletteWhenFilesAreMissing() {
    let reader = InMemoryOmarchyReader(files: [:])
    XCTAssertNil(readOmarchyPalette(reader: reader))
  }
}

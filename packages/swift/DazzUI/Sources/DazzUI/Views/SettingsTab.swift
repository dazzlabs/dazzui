import class NativeAPI.AppInfo
import class NativeAPI.LaunchAtLogin
import SwiftUI

/// One page of the settings window: an identifier, a label and a glyph.
///
/// DazzUI names the three pages every app in the family has; an app adds its
/// own with `SettingsTab(id:label:icon:)`.
public struct SettingsTab: Identifiable, Hashable, Sendable {
  public let id: String
  public let label: String
  public let icon: SystemIcon

  public init(id: String, label: String, icon: SystemIcon) {
    self.id = id
    self.label = label
    self.icon = icon
  }

  /// The appearance page: theme, mode, language and Liquid Glass.
  public static func appearance(label: String = "Appearance") -> SettingsTab {
    SettingsTab(id: "appearance", label: label, icon: .panelLeft)
  }

  /// The general page: tray icon, launch at login.
  public static func general(label: String = "General") -> SettingsTab {
    SettingsTab(id: "general", label: label, icon: .moreHorizontal)
  }

  /// The about page: name, version, update check.
  public static func about(label: String = "About") -> SettingsTab {
    SettingsTab(id: "about", label: label, icon: .info)
  }
}

/// The settings window's layout: a rail of ``SettingsTab``s on the leading
/// edge and the selected page beside it.
///
/// ```swift
/// SettingsWindow(tabs: [.appearance(), .general(), .about()]) { tab in
///   switch tab.id {
///   case "appearance": AppearanceSettingsTab()
///   case "general": GeneralSettingsTab(tray: tray)
///   default: AboutSettingsTab()
///   }
/// }
/// ```
public struct SettingsWindow<Page: View>: View {
  public var tabs: [SettingsTab]
  @Binding public var selection: String
  @ViewBuilder public var page: (SettingsTab) -> Page

  @State private var ownSelection: String?
  private let ownsSelection: Bool
  @Environment(\.theme) private var theme

  public init(
    tabs: [SettingsTab],
    selection: Binding<String>? = nil,
    @ViewBuilder page: @escaping (SettingsTab) -> Page
  ) {
    self.tabs = tabs
    self._selection = selection ?? .constant("")
    self.ownsSelection = selection == nil
    self.page = page
    _ownSelection = State(initialValue: nil)
  }

  private var current: String {
    let chosen = ownsSelection ? (ownSelection ?? tabs.first?.id ?? "") : selection
    return tabs.contains(where: { $0.id == chosen }) ? chosen : (tabs.first?.id ?? "")
  }

  public var body: some View {
    let selected = current
    HStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 0) {
        SidebarMenu {
          ForEach(tabs) { tab in
            NavItem(active: tab.id == selected) {
              if ownsSelection {
                ownSelection = tab.id
              } else {
                selection = tab.id
              }
            } icon: {
              Icon(tab.icon)
            } label: {
              Text(tab.label)
            }
            .accessibilityIdentifier(A11yID.Settings.rail(tab.id))
          }
        }
        .padding(.vertical, theme.vars.spacing4)
        .padding(.horizontal, theme.vars.spacing2)
        Spacer(minLength: 0)
      }
      .frame(width: 200)
      .background(theme.vars.colorSurfaceColumn)
      .overlay(alignment: .trailing) {
        Rectangle().fill(theme.vars.colorBorder).frame(width: hairline)
      }

      SettingsPage {
        if let tab = tabs.first(where: { $0.id == selected }) {
          page(tab)
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(theme.vars.colorSurface)
    }
  }

  @Environment(\.hairline) private var hairline
}

/// The appearance page over an ``AppearanceStore`` from the environment
/// (``SwiftUI/View/appearanceStore(_:)``), or one passed directly.
///
/// Theme swatches, light/dark mode, an optional language picker and — where
/// the platform can — the Liquid Glass switch.
public struct AppearanceSettingsTab: View {
  /// A language the app can run in: `""` is "follow the system".
  public struct Language: Identifiable, Hashable {
    public let code: String
    public let label: String
    public var id: String { code }

    public init(code: String, label: String) {
      self.code = code
      self.label = label
    }
  }

  public struct Labels {
    public var interfaceSection: String
    public var language: String
    public var systemLanguage: String
    public var themeSection: String
    public var themeStyle: String
    public var themeMode: String
    public var modeLight: String
    public var modeDark: String
    public var modeSystem: String
    public var liquidGlass: String
    public var systemStyle: String

    public init(
      interfaceSection: String = "Interface",
      language: String = "Language",
      systemLanguage: String = "System",
      themeSection: String = "Theme",
      themeStyle: String = "Style",
      themeMode: String = "Mode",
      modeLight: String = "Light",
      modeDark: String = "Dark",
      modeSystem: String = "Auto",
      liquidGlass: String = "Liquid Glass",
      systemStyle: String = "System"
    ) {
      self.interfaceSection = interfaceSection
      self.language = language
      self.systemLanguage = systemLanguage
      self.themeSection = themeSection
      self.themeStyle = themeStyle
      self.themeMode = themeMode
      self.modeLight = modeLight
      self.modeDark = modeDark
      self.modeSystem = modeSystem
      self.liquidGlass = liquidGlass
      self.systemStyle = systemStyle
    }
  }

  @ObservedObject private var store: AppearanceStore
  /// The languages the app ships, with their code and display name. Empty
  /// hides the row.
  public var languages: [Language]
  /// The active language code, `nil` following the system.
  @Binding private var language: String?
  public var labels: Labels

  @Environment(\.theme) private var theme
  @ObservedObject private var omarchy = OmarchyPaletteObserver.shared
  @State private var languageQuery = ""

  /// - Parameters:
  ///   - store: the app's appearance; the one in the environment by default.
  ///   - languages: the app's languages, or `[]` to hide the row.
  ///   - language: the active language code.
  public init(
    store: AppearanceStore? = nil,
    languages: [Language] = [],
    language: Binding<String?> = .constant(nil),
    labels: Labels = Labels()
  ) {
    self._store = ObservedObject(wrappedValue: store ?? AppearanceStore(preferences: nil))
    self.languages = languages
    self._language = language
    self.labels = labels
  }

  public var body: some View {
    SettingsPage(alignment: .top) {
      if !languages.isEmpty {
        PreferenceSection(label: labels.interfaceSection) {
          PreferenceRow(title: labels.language, trailing: {
            Combobox(
              options: [ComboboxOption("", label: labels.systemLanguage)]
                + languages.map { ComboboxOption($0.code, label: $0.label) },
              value: $language,
              query: $languageQuery,
              placeholder: labels.language
            )
            .accessibilityIdentifier(A11yID.Settings.Appearance.language)
          })
        }
      }

      PreferenceSection(label: labels.themeSection) {
        PreferenceRow(title: labels.themeStyle, trailing: {
          PreferenceThemeSwatches(options: themeOptions, value: store.themeFamily) { next in
            store.themeFamily = next
          }
          .accessibilityIdentifier(A11yID.Settings.Appearance.themeFamily)
        })

        PreferenceRow(title: labels.themeMode, trailing: {
          SegmentedControl(
            items: [
              SegmentedItem(value: AppearanceMode.light, label: labels.modeLight),
              SegmentedItem(value: AppearanceMode.dark, label: labels.modeDark),
              SegmentedItem(value: AppearanceMode.system, label: labels.modeSystem),
            ],
            value: store.appearanceMode,
            onValueChange: { store.appearanceMode = $0 }
          )
          .fixedSize()
          .accessibilityIdentifier(A11yID.Settings.Appearance.appearanceMode)
        })

        if SurfaceMaterial.isGlassSupported {
          SettingToggle(labels.liquidGlass, checked: store.surfaceMaterial == .glass) { on in
            store.surfaceMaterial = on ? .glass : .standard
          }
          .accessibilityIdentifier(A11yID.Settings.Appearance.liquidGlass)
        }
      }
    }
  }

  private var themeOptions: [PreferenceThemeOption<ThemeFamily>] {
    ThemeFamily.allCases.map { family in
      PreferenceThemeOption(value: family, label: family.displayName, family: family)
    }
  }
}

/// The general page: whether the tray icon shows, and whether the app opens
/// at login. Each row appears only when the app wired the corresponding
/// piece in.
public struct GeneralSettingsTab: View {
  public struct Labels {
    public var section: String
    public var showTrayIcon: String
    public var showTrayIconSubtitle: String
    public var launchAtLogin: String
    public var launchAtLoginSubtitle: String

    public init(
      section: String = "General",
      showTrayIcon: String = "Show tray icon",
      showTrayIconSubtitle: String = "Keep the app in the menu bar when its window is closed",
      launchAtLogin: String = "Open at login",
      launchAtLoginSubtitle: String = ""
    ) {
      self.section = section
      self.showTrayIcon = showTrayIcon
      self.showTrayIconSubtitle = showTrayIconSubtitle
      self.launchAtLogin = launchAtLogin
      self.launchAtLoginSubtitle = launchAtLoginSubtitle
    }
  }

  public var labels: Labels
  /// The tray whose icon the first row shows or hides; `nil` hides the row.
  public var tray: TrayIconShell?
  /// The launch-at-login object the second row toggles; `nil` hides the row.
  public var launchAtLogin: LaunchAtLogin?

  public init(
    tray: TrayIconShell? = nil,
    launchAtLogin: LaunchAtLogin? = nil,
    labels: Labels = Labels()
  ) {
    self.tray = tray
    self.launchAtLogin = launchAtLogin
    self.labels = labels
  }

  public var body: some View {
    SettingsPage(alignment: .top) {
      PreferenceSection(label: labels.section) {
        if let tray {
          SettingToggle(
            labels.showTrayIcon,
            subtitle: labels.showTrayIconSubtitle.isEmpty ? nil : labels.showTrayIconSubtitle,
            checked: tray.isVisible
          ) { on in
            tray.setVisible(on)
          }
          .accessibilityIdentifier(A11yID.Settings.General.showTrayIcon)
        }

        if let launchAtLogin {
          SettingToggle(
            labels.launchAtLogin,
            subtitle: labels.launchAtLoginSubtitle.isEmpty ? nil : labels.launchAtLoginSubtitle,
            checked: launchAtLogin.isEnabled
          ) { on in
            if on { _ = launchAtLogin.enable() } else { _ = launchAtLogin.disable() }
          }
          .accessibilityIdentifier(A11yID.Settings.General.launchAtLogin)
        }
      }
    }
  }
}

/// The about page: the app's name, version and build, read from
/// `NativeAPI.AppInfo`, with an optional Check for Updates button.
public struct AboutSettingsTab: View {
  public struct Labels {
    public var version: String
    public var build: String
    public var checkForUpdates: String
    public var checking: String

    public init(
      version: String = "Version",
      build: String = "Build",
      checkForUpdates: String = "Check for Updates…",
      checking: String = "Checking…"
    ) {
      self.version = version
      self.build = build
      self.checkForUpdates = checkForUpdates
      self.checking = checking
    }
  }

  public var labels: Labels
  public var onCheckForUpdates: (() -> Void)?

  @State private var checking = false

  public init(labels: Labels = Labels(), onCheckForUpdates: (() -> Void)? = nil) {
    self.labels = labels
    self.onCheckForUpdates = onCheckForUpdates
  }

  public var body: some View {
    let info = AppInfo.shared
    SettingsPage(alignment: .top) {
      PreferenceSection {
        if let name = info.getName() {
          Text(name)
            .font(theme.vars.titleLarge.font)
            .accessibleHeading(.h1)
            .padding(.bottom, theme.vars.spacing4)
        }

        PreferenceRow(title: labels.version, trailing: {
          Text(info.getVersion() ?? "—").monospacedDigit()
        })
        .accessibilityIdentifier(A11yID.Settings.About.version)
        .accessibleLabeledContent(labels.version, value: info.getVersion() ?? "—")

        if let build = info.getBuildNumber(), !build.isEmpty {
          PreferenceRow(title: labels.build, trailing: {
            Text(build).monospacedDigit()
          })
          .accessibleLabeledContent(labels.build, value: build)
        }

        if let onCheckForUpdates {
          PreferenceRow(title: "", trailing: {
            Button(checking ? labels.checking : labels.checkForUpdates, enabled: !checking) {
              checking = true
              onCheckForUpdates()
              checking = false
            }
            .accessibilityIdentifier(A11yID.Settings.About.checkForUpdates)
          })
        }
      }
    }
  }

  @Environment(\.theme) private var theme
}

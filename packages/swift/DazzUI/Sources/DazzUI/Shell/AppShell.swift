import SwiftUI

// MARK: - Shell chrome state

/// The sidebar's collapse state and the window's fullscreen state, handed
/// from the shell to whichever page toolbar is showing.
///
/// The workbench toolbar needs both: a collapsed sidebar leaves the traffic
/// lights exposed on macOS, so the header starts further in; a fullscreen
/// window has no traffic lights, so it does not.
public struct ShellChrome: Sendable {
  public var isSidebarCollapsed: Bool
  public var isFullScreen: Bool
  /// Toggles the sidebar; `nil` when the sidebar cannot be toggled.
  public var toggleSidebar: (@Sendable @MainActor () -> Void)?

  public init(
    isSidebarCollapsed: Bool = false,
    isFullScreen: Bool = false,
    toggleSidebar: (@Sendable @MainActor () -> Void)? = nil
  ) {
    self.isSidebarCollapsed = isSidebarCollapsed
    self.isFullScreen = isFullScreen
    self.toggleSidebar = toggleSidebar
  }

  /// The width the header's leading edge is pushed in by so a collapsed
  /// sidebar's expand button does not sit under the traffic lights.
  public func leadingClearance(sidebarIconWidth: CGFloat) -> CGFloat {
    guard isSidebarCollapsed, !isFullScreen,
      WindowChromeMetrics.platformTrafficLightClearance > 0
    else { return 0 }
    return max(0, WindowChromeMetrics.platformTrafficLightClearance - sidebarIconWidth)
  }
}

private struct ShellChromeKey: EnvironmentKey {
  static let defaultValue = ShellChrome()
}

public extension EnvironmentValues {
  var shellChrome: ShellChrome {
    get { self[ShellChromeKey.self] }
    set { self[ShellChromeKey.self] = newValue }
  }
}

public extension View {
  /// Publishes the shell's chrome state to every page toolbar below.
  func shellChrome(_ chrome: ShellChrome) -> some View {
    environment(\.shellChrome, chrome)
  }
}

/// The one header height, shared by the sidebar's brand strip, the page
/// toolbar and the caption controls so the two columns meet in a line.
public let shellHeaderHeight: CGFloat = 42

// MARK: - Window chrome

/// A page's toolbar: ``WindowToolbar`` wired to the shell's sidebar state and
/// the platform's window caption controls.
///
/// On macOS the traffic lights are the window's and this toolbar leaves room
/// for them; on Windows and Linux ``PlatformWindowCaptionButtons`` draws the
/// caption buttons at the trailing edge and drives the window they belong to.
public struct AppWindowChrome<Content: View>: View {
  public var title: String?
  public var subtitle: String?
  public var expandSidebarLabel: String
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.shellChrome) private var chrome

  public init(
    title: String? = nil,
    subtitle: String? = nil,
    expandSidebarLabel: String = "Expand sidebar",
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.title = title
    self.subtitle = subtitle
    self.expandSidebarLabel = expandSidebarLabel
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    WindowToolbar(
      title: title,
      subtitle: subtitle,
      leadingClearance: chrome.leadingClearance(sidebarIconWidth: vars.frameSidebarIconWidth),
      height: shellHeaderHeight,
      leading: {
        if let toggle = chrome.toggleSidebar, chrome.isSidebarCollapsed {
          IconButton(label: expandSidebarLabel, size: .small, variant: .plain, action: toggle) {
            Icon(.panelLeft)
          }
          .accessibilityIdentifier(A11yID.area("shell").id("sidebar.expand"))
        }
      },
      content: { content() },
      trailing: {
        if DesktopWindowChrome.supportsCustomCaptionButtons {
          PlatformWindowCaptionButtons(height: shellHeaderHeight)
        }
      }
    )
  }
}

// MARK: - Nav columns

/// The two- or three-column app layout: a navigation column on the leading
/// edge with a brand strip of `headerHeight`, the page beside it, and an
/// optional detail column.
///
/// ```swift
/// NavColumns(sidebar: { NavSidebar(...) }, detail: { Inspector() }) {
///   AppWindowChrome("Inbox") { page }
/// }
/// ```
public struct NavColumns<Sidebar: View, Content: View, Detail: View>: View {
  public var headerHeight: CGFloat
  @ViewBuilder public var sidebar: () -> Sidebar
  @ViewBuilder public var content: () -> Content
  @ViewBuilder public var detail: () -> Detail

  @Environment(\.theme) private var theme
  @Environment(\.hairline) private var hairline

  public init(
    headerHeight: CGFloat = shellHeaderHeight,
    @ViewBuilder sidebar: @escaping () -> Sidebar,
    @ViewBuilder content: @escaping () -> Content,
    @ViewBuilder detail: @escaping () -> Detail
  ) {
    self.headerHeight = headerHeight
    self.sidebar = sidebar
    self.content = content
    self.detail = detail
  }

  public init(
    headerHeight: CGFloat = shellHeaderHeight,
    @ViewBuilder sidebar: @escaping () -> Sidebar,
    @ViewBuilder content: @escaping () -> Content
  ) where Detail == EmptyView {
    self.init(headerHeight: headerHeight, sidebar: sidebar, content: content) { EmptyView() }
  }

  public var body: some View {
    let vars = theme.vars
    HStack(spacing: 0) {
      sidebar()
        .overlay(alignment: .trailing) {
          Rectangle().fill(vars.colorBorder).frame(width: hairline)
        }

      content()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(vars.colorSurface)

      if Detail.self != EmptyView.self {
        detail()
          .overlay(alignment: .leading) {
            Rectangle().fill(vars.colorBorder).frame(width: hairline)
          }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(vars.colorSurfaceColumn)
  }
}

/// The brand strip above a navigation column: the app's mark, a drag region,
/// and a hairline under it, at the shared `headerHeight`. On macOS a
/// collapsed sidebar leaves the traffic lights uninterrupted.
public struct ShellSidebarHeader<Content: View>: View {
  public var isCollapsed: Bool
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.hairline) private var hairline

  public init(isCollapsed: Bool = false, @ViewBuilder content: @escaping () -> Content) {
    self.isCollapsed = isCollapsed
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    let inset = isCollapsed
      ? max(0, (vars.frameSidebarIconWidth - hairline - vars.spacing5) / 2)
      : vars.spacing4
    content()
      .padding(.horizontal, isCollapsed ? inset : vars.spacing4)
      .frame(maxWidth: .infinity, alignment: isCollapsed ? .center : .leading)
      .frame(height: shellHeaderHeight)
      .windowDragRegion()
      .background(vars.colorSurfaceColumn)
      .overlay(alignment: .bottom) {
        Rectangle().fill(vars.colorBorder).frame(height: hairline)
      }
  }
}

// MARK: - Mini window

/// The menu-bar popover shell: a padded tray whose content sits on an inner
/// card, so the tray colour reads as a frame around the result.
public struct MiniWindow<Content: View>: View {
  public var width: CGFloat?
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(width: CGFloat? = nil, @ViewBuilder content: @escaping () -> Content) {
    self.width = width
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    content()
      .padding(vars.spacing2)
      .frame(width: width, alignment: .leading)
      .background(vars.colorSurfaceChrome)
      .clipShape(RoundedRectangle(cornerRadius: vars.framePopoverRadius, style: .circular))
      .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: vars.framePopoverRadius)
      .tokenShadow(vars.shadowLg)
  }
}

/// The inner card of a ``MiniWindow`` — the surface the result itself is
/// drawn on, one step above the tray.
public struct MiniPanel<Content: View>: View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some View {
    let vars = theme.vars
    content()
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(vars.colorSurfaceOverlay)
      .clipShape(RoundedRectangle(cornerRadius: vars.radiusMedium, style: .circular))
      .border(vars.colorBorder, width: vars.strokeHairline, cornerRadius: vars.radiusMedium)
      .clipped()
  }
}

// MARK: - Browser frame

/// A mock browser window — toolbar with traffic lights and an address chip
/// over a content area — for showing something acting on a web page: an
/// extension, a translation, a capture. A presentation prop, not a system part.
public struct BrowserFrame<Content: View, Status: View>: View {
  public var url: String
  public var width: CGFloat?
  @ViewBuilder public var status: () -> Status
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(
    url: String,
    width: CGFloat? = 700,
    @ViewBuilder status: @escaping () -> Status,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.url = url
    self.width = width
    self.status = status
    self.content = content
  }

  public init(
    url: String,
    width: CGFloat? = 700,
    @ViewBuilder content: @escaping () -> Content
  ) where Status == EmptyView {
    self.init(url: url, width: width, status: { EmptyView() }, content: content)
  }

  public var body: some View {
    let vars = theme.vars
    VStack(spacing: 0) {
      HStack(spacing: vars.spacing3) {
        TrafficLights()
        Text(url)
          .font(vars.bodySmall.font)
          .foregroundStyle(vars.colorContentMuted)
          .monospaced()
          .lineLimit(1)
          .truncationMode(.tail)
          .padding(.horizontal, vars.spacing3)
          .padding(.vertical, vars.spacing1)
          .background(vars.colorSurface, in: RoundedRectangle(cornerRadius: vars.radiusFull, style: .circular))
          .overlay(
            RoundedRectangle(cornerRadius: vars.radiusFull, style: .circular)
              .strokeBorder(vars.colorBorderStrong, lineWidth: vars.strokeHairline)
          )
        status()
      }
      .padding(.horizontal, vars.spacing3 + vars.spacing1)
      .padding(.vertical, vars.spacing2)
      .background(vars.colorSurfaceInset)
      .overlay(alignment: .bottom) {
        Rectangle().fill(vars.colorBorder).frame(height: hairline)
      }

      content()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(vars.colorSurface)
    }
    .frame(width: width)
    .clipShape(RoundedRectangle(cornerRadius: 14, style: .circular))
    .border(vars.colorBorderStrong, width: vars.strokeHairline, cornerRadius: 14)
    .tokenShadow(vars.shadowLg)
    .clipped()
  }

  @Environment(\.hairline) private var hairline
}

/// The three window-control dots of a mock window, at a small size.
public struct TrafficLights: View {
  public var size: CGFloat

  @Environment(\.theme) private var theme

  public init(size: CGFloat = 12) {
    self.size = size
  }

  public var body: some View {
    let vars = theme.vars
    HStack(spacing: vars.spacing2) {
      Circle().fill(WindowChromeMetrics.trafficLightClose)
      Circle().fill(WindowChromeMetrics.trafficLightMinimize)
      Circle().fill(WindowChromeMetrics.trafficLightZoom)
    }
    .frame(width: size, height: size)
    .accessibleDecorative()
  }
}

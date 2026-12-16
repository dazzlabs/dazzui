import SwiftUI

/// One compact line of window status. Supply up to one section per alignment.
public struct StatusBar<Content: View>: View, WindowFooterStrip {
  private let interactive: Bool
  private let content: Content
  @Environment(\.theme) private var theme

  public init(interactive: Bool = false, @ViewBuilder content: () -> Content) {
    self.interactive = interactive
    self.content = content()
  }

  public var body: some View {
    let vars = theme.vars
    let height = interactive ? vars.controlLargeSize : vars.controlSmallSize
    Group {
      #if canImport(Darwin) && !canImport(CrossSwiftUIRuntime)
      StatusLayout(height: height) { content }
      #else
      // CrossSwift has no LayoutValueKey. The sections align their own contents.
      HStack(spacing: 0) { content }.frame(height: height)
      #endif
    }
    .font(.system(size: vars.captionSmall.size))
    .foregroundStyle(vars.colorContentMuted)
    .lineLimit(1)
    .padding(.horizontal, vars.spacing1)
    .background(vars.colorSurfaceChrome)
    .rule(vars.colorBorder, edge: .top, width: vars.strokeHairline)
    .accessibilityElement(children: .contain)
  }
}

#if canImport(Darwin) && !canImport(CrossSwiftUIRuntime)
private struct StatusAlignment: LayoutValueKey {
  static let defaultValue = HorizontalAlignment.leading
}

private struct StatusLayout: Layout {
  let height: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let widest = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
    return CGSize(width: proposal.width ?? widest * (subviews.count == 1 ? 1 : 3), height: height)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let width = subviews.count == 1 ? bounds.width : bounds.width / 3
    for view in subviews {
      let align = view[StatusAlignment.self]
      let x = align == .leading ? bounds.minX : align == .trailing ? bounds.maxX - width : bounds.midX - width / 2
      view.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: width, height: height))
    }
  }
}

#endif

public struct StatusBarSection<Content: View>: View {
  private let alignment: HorizontalAlignment
  private let content: Content

  public init(_ alignment: HorizontalAlignment = .leading, @ViewBuilder content: () -> Content) {
    self.alignment = alignment
    self.content = content()
  }

  public var body: some View {
    HStack(spacing: 0) { content }
      .frame(maxWidth: .infinity, maxHeight: .infinity,
             alignment: Alignment(horizontal: alignment, vertical: .center))
      .clipped()
      #if canImport(Darwin) && !canImport(CrossSwiftUIRuntime)
      .layoutValue(key: StatusAlignment.self, value: alignment)
      #endif
  }
}

public struct StatusBarItem: View {
  private let label: String
  private let dot: Tint?
  private let progress: Double?
  private let help: String?
  private let action: (() -> Void)?
  @Environment(\.theme) private var theme

  public init(_ label: String, dot: Tint? = nil, progress: Double? = nil,
              help: String? = nil, action: (() -> Void)? = nil) {
    self.label = label
    self.dot = dot
    self.progress = progress
    self.help = help
    self.action = action
  }

  public var body: some View {
    if let action {
      Pressable(action: action, help: help) { state in
        contents
          .background(state.hovered || state.pressed ? theme.vars.colorSurfaceMuted : .clear)
          .foregroundStyle(state.hovered ? theme.vars.colorContent : theme.vars.colorContentMuted)
      }
    } else if let help {
      contents.help(help)
    } else {
      contents
    }
  }

  private var contents: some View {
    let vars = theme.vars
    return HStack(spacing: vars.spacing1) {
      if let dot {
        Circle().fill(vars.ramp(dot)[600])
          .frame(width: vars.spacing15, height: vars.spacing15)
          .accessibilityHidden(true)
      }
      Text(label).lineLimit(1).truncationMode(.tail)
      if let progress {
        Progress(value: progress, size: .small).frame(width: vars.spacing16)
      }
    }
    .padding(.horizontal, vars.spacing2)
    .frame(maxHeight: .infinity)
    .contentShape(Rectangle())
  }
}

public struct StatusBarSeparator: View {
  @Environment(\.theme) private var theme
  public init() {}
  public var body: some View {
    Rectangle().fill(theme.vars.colorBorder)
      .frame(width: theme.vars.strokeHairline, height: theme.vars.iconSmall)
      .accessibilityHidden(true)
  }
}

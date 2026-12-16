import SwiftUI

/// A bounded native scroll view. The content keeps the platform's wheel,
/// momentum and accessibility behaviour, including when the tracks fade.
public struct ScrollArea<Content: View>: View {
  public var axes: Axis.Set
  public var alwaysShow: Bool
  public var fadeEdges: Bool
  private let content: Content

  public init(
    _ axes: Axis.Set = .vertical,
    alwaysShow: Bool = false,
    fadeEdges: Bool = false,
    @ViewBuilder content: () -> Content
  ) {
    self.axes = axes
    self.alwaysShow = alwaysShow
    self.fadeEdges = fadeEdges
    self.content = content()
  }

  #if os(macOS)
  @Environment(\.theme) private var theme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Namespace private var space
  @State private var frame = CGRect.zero
  @State private var proxy = ScrollProxy()
  @State private var hovering = false
  @State private var scrolling = false
  @FocusState private var focused: Bool

  public var body: some View {
    let vars = theme.vars
    GeometryReader { box in
      let size = box.size
      let horizontal = axes.contains(.horizontal) && frame.width > size.width
      let vertical = axes.contains(.vertical) && frame.height > size.height
      let thickness = vars.spacing15 + 2 * vars.spacing05
      ScrollView(axes, showsIndicators: false) {
        content
          .background(ScrollProbe(proxy: proxy))
          .onGeometryChange(for: CGRect.self) { geometry in
            geometry.frame(in: .named(space))
          } action: { frame = $0 }
      }
      .coordinateSpace(name: space)
      .task(id: frame.origin) {
        guard frame.origin != .zero || scrolling else { return }
        scrolling = true
        // Same idle interval as Base UI's scroll event window.
        do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
        scrolling = false
      }
      .mask {
        if fadeEdges {
          fade(.vertical, size.height, -frame.minY, frame.maxY - size.height)
            .mask(fade(.horizontal, size.width, -frame.minX, frame.maxX - size.width))
        } else {
          Rectangle()
        }
      }
      .overlay(alignment: .bottomTrailing) {
        ZStack(alignment: .bottomTrailing) {
          if vertical {
            track(.vertical, size.height, frame.height, -frame.minY, horizontal ? thickness : 0)
              .padding(.bottom, horizontal ? thickness : 0)
          }
          if horizontal {
            track(.horizontal, size.width, frame.width, -frame.minX, vertical ? thickness : 0)
              .padding(.trailing, vertical ? thickness : 0)
          }
        }
        .opacity(alwaysShow || hovering || scrolling ? 1 : 0)
        .animation(reduceMotion ? nil : vars.motion, value: alwaysShow || hovering || scrolling)
        .accessibilityHidden(true)
      }
      .onHover { hovering = $0 }
      .focusable(horizontal || vertical)
      .focused($focused)
      .onMoveCommand { direction in
        switch direction {
        case .up where vertical: proxy.move(.vertical, to: -frame.minY - vars.spacing10)
        case .down where vertical: proxy.move(.vertical, to: -frame.minY + vars.spacing10)
        case .left where horizontal: proxy.move(.horizontal, to: -frame.minX - vars.spacing10)
        case .right where horizontal: proxy.move(.horizontal, to: -frame.minX + vars.spacing10)
        default: break
        }
      }
      .focusRing(visible: focused, color: vars.focusRing, width: vars.focusWidth)
    }
  }

  private func fade(_ axis: Axis, _ length: CGFloat, _ start: CGFloat, _ end: CGFloat) -> some View {
    let depth = min(theme.vars.spacing4, length / 2)
    return LinearGradient(stops: [
      .init(color: .clear, location: 0),
      .init(color: .black, location: min(depth, max(0, start)) / max(length, 1)),
      .init(color: .black, location: 1 - min(depth, max(0, end)) / max(length, 1)),
      .init(color: .clear, location: 1),
    ], startPoint: axis == .vertical ? .top : .leading, endPoint: axis == .vertical ? .bottom : .trailing)
  }

  private func track(
    _ axis: Axis, _ visible: CGFloat, _ length: CGFloat, _ offset: CGFloat, _ corner: CGFloat
  ) -> some View {
    ScrollTrack(axis: axis, visible: visible, length: length, offset: offset, corner: corner) {
      proxy.move(axis, to: $0)
    }
  }
  #else
  public var body: some View {
    ScrollView(axes, showsIndicators: true) { content }
  }
  #endif
}

#if os(macOS)
// Only a drag or arrow command writes the clip origin. ScrollView remains
// in charge of the content and its lifetime, even for nested scroll areas.
private final class ScrollProxy {
  weak var probe: NSView?

  @MainActor func move(_ axis: Axis, to offset: CGFloat) {
    guard let scroll = probe?.enclosingScrollView else { return }
    let clip = scroll.contentView
    var bounds = clip.bounds
    if axis == .vertical { bounds.origin.y = offset } else { bounds.origin.x = offset }
    clip.scroll(to: clip.constrainBoundsRect(bounds).origin)
    scroll.reflectScrolledClipView(clip)
  }
}

private struct ScrollProbe: NSViewRepresentable {
  let proxy: ScrollProxy
  func makeNSView(context: Context) -> NSView {
    let view = NSView()
    proxy.probe = view
    return view
  }
  func updateNSView(_ view: NSView, context: Context) {}
}

private struct ScrollTrack: View {
  let axis: Axis
  let visible: CGFloat
  let length: CGFloat
  let offset: CGFloat
  let corner: CGFloat
  let move: (CGFloat) -> Void
  @Environment(\.theme) private var theme
  @State private var hovered = false
  @GestureState private var grip: CGFloat?

  var body: some View {
    let vars = theme.vars
    let vertical = axis == .vertical
    let inset = vars.spacing05
    let run = max(0, visible - corner - 2 * inset)
    let thumb = min(run, max(vars.spacing4, run * visible / length))
    let travel = run - thumb
    let limit = length - visible
    let position = min(1, max(0, offset / limit)) * travel
    Capsule()
      .fill(grip != nil ? vars.colorContentSecondary : hovered ? vars.colorContentMuted : vars.colorContentFaint)
      .frame(width: vertical ? vars.spacing15 : thumb, height: vertical ? thumb : vars.spacing15)
      .offset(x: vertical ? 0 : position, y: vertical ? position : 0)
      .frame(width: vertical ? nil : run, height: vertical ? run : nil, alignment: .topLeading)
      .padding(inset)
      .background(hovered ? vars.colorSurfaceMuted : .clear, in: Capsule())
      .contentShape(Rectangle())
      .onHover { hovered = $0 }
      .gesture(DragGesture(minimumDistance: 0).updating($grip) { event, grip, _ in
        guard travel > 0 else { return }
        let start = (vertical ? event.startLocation.y : event.startLocation.x) - inset
        let point = (vertical ? event.location.y : event.location.x) - inset
        let delta = start - position
        let anchor = grip ?? ((0...thumb).contains(delta) ? delta : thumb / 2)
        grip = anchor
        move(min(1, max(0, (point - anchor) / travel)) * limit)
      })
  }
}
#endif

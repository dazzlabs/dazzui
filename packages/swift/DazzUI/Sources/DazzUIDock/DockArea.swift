import DazzUI
import SwiftUI

public struct DockPanel {
  public var title: String
  public var content: AnyView
  public init<Content: View>(_ title: String, @ViewBuilder content: () -> Content) {
    self.title = title
    self.content = AnyView(content())
  }
}

public struct DockArea: View {
  @Environment(\.theme) private var theme
  @Binding private var layout: DockLayout
  @State private var instance = UUID().uuidString
  private let panels: [String: DockPanel]
  private let bottom: DockPanel?
  public init(layout: Binding<DockLayout>, panels: [String: DockPanel], bottom: DockPanel? = nil) {
    self._layout = layout
    self.panels = panels
    self.bottom = bottom
  }
  public var body: some View {
    let v = theme.vars
    return VStack(spacing: 0) {
      if let bottom, layout.bottomOpen {
        Splitter(
          orientation: .vertical,
          panels: [
            SplitterPanel(defaultSize: 100 - layout.bottomPercent, minSize: 15) { workspace },
            SplitterPanel(defaultSize: layout.bottomPercent, minSize: 15) { pane(bottom) },
          ], onSizesChange: { layout.bottomPercent = $0[1] })
      } else {
        workspace
      }
      if let bottom {
        SwiftUI.Button {
          layout.bottomOpen.toggle()
        } label: {
          HStack {
            Image(systemName: layout.bottomOpen ? "chevron.down" : "chevron.up")
            Text(bottom.title)
            Spacer()
          }
          .padding(.horizontal, v.spacing2).frame(height: v.controlMediumSize).background(
            v.colorSurfaceMuted)
        }.buttonStyle(.plain).foregroundStyle(v.colorContentSubtle)
      }
    }.font(v.labelMedium.font).foregroundStyle(v.colorContent).background(v.colorSurface)
      .overlay(Rectangle().strokeBorder(v.colorBorder, lineWidth: v.strokeHairline))
  }
  private var workspace: AnyView { render(layout.root) { layout.root = $0 } }
  private func pane(_ panel: DockPanel?) -> some View {
    panel?.content.padding(theme.vars.spacing3).frame(
      maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading
    ).clipped()
  }
  private func render(_ node: DockNode, update: @escaping (DockNode) -> Void) -> AnyView {
    switch node {
    case .split(let axis, let p, let a, let b):
      return AnyView(
        Splitter(
          orientation: axis == .horizontal ? .horizontal : .vertical,
          panels: [
            SplitterPanel(defaultSize: p, minSize: 15) {
              render(a) { update(.split(axis, p, $0, b)) }
            },
            SplitterPanel(defaultSize: 100 - p, minSize: 15) {
              render(b) { update(.split(axis, p, a, $0)) }
            },
          ], onSizesChange: { update(.split(axis, $0[0], a, b)) }))
    case .tabs(let tabs, let active):
      let v = theme.vars
      let items = tabs.map { TabItem(value: $0, label: panels[$0]?.title ?? $0) }
      return AnyView(
        GeometryReader { proxy in
          VStack(spacing: 0) {
            HStack(spacing: 0) {
              Tabs(items: items, value: active, onValueChange: { update(.tabs(tabs, active: $0)) })
                .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                .draggable(instance + active)
              moveMenu(active)
            }.frame(height: v.controlMediumSize).background(v.colorSurfaceMuted)
            pane(panels[active])
          }.contentShape(Rectangle()).dropDestination(for: String.self) { strings, point in
            guard let value = strings.first, value.hasPrefix(instance) else { return false }
            let id = String(value.dropFirst(instance.count))
            guard let target = tabs.first(where: { $0 != id }) else { return false }
            let x = point.x / max(1, proxy.size.width)
            let y = point.y / max(1, proxy.size.height)
            let nearest = min(x, 1 - x, y, 1 - y)
            let edge: DockEdge =
              nearest >= 0.25
              ? .center
              : nearest == x ? .left : nearest == 1 - x ? .right : nearest == y ? .top : .bottom
            layout.root = layout.root.moving(id, to: target, edge: edge)
            return true
          }
        })
    }
  }
  private func moveMenu(_ active: String) -> some View {
    let targets = layout.root.groups.compactMap { $0.first(where: { $0 != active }) }
    return SwiftUI.Menu {
      ForEach(targets, id: \.self) { id in
        SwiftUI.Menu(panels[id]?.title ?? id) {
          ForEach(DockEdge.allCases, id: \.rawValue) { edge in
            SwiftUI.Button(edge == .center ? "Merge" : edge.rawValue.capitalized) {
              layout.root = layout.root.moving(active, to: id, edge: edge)
            }
          }
        }
      }
    } label: {
      Image(systemName: "rectangle.split.2x1")
    }.fixedSize().accessibilityLabel("Move panel").disabled(targets.isEmpty)
  }
}

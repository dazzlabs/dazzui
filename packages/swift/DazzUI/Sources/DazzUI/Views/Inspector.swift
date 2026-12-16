import SwiftUI

/// An independent trailing sidebar for properties of the current selection.
public struct Inspector<Content: View>: View {
  @Environment(\.theme) private var theme
  @Binding private var open: Bool
  private let width: Binding<CGFloat>?
  private let resizable: Bool
  private let content: () -> Content

  public init(
    open: Binding<Bool>, width: Binding<CGFloat>? = nil,
    resizable: Bool = true, @ViewBuilder content: @escaping () -> Content
  ) {
    _open = open
    self.width = width
    self.resizable = resizable
    self.content = content
  }

  public var body: some View {
    Sidebar(
      side: .right, collapsed: !open, resizable: resizable, width: width,
      minWidth: 200, maxWidth: 400, onCollapse: { open = false },
      resizeLabel: "Resize inspector"
    ) {
      ScrollView {
        VStack(alignment: .leading, spacing: 0, content: content)
      }
    }
    .disabled(!open)
    .animation(theme.vars.motion, value: open)
  }
}

public struct InspectorHeader<Content: View>: View {
  @Environment(\.theme) private var theme
  private let content: () -> Content
  public init(@ViewBuilder content: @escaping () -> Content) { self.content = content }

  public var body: some View {
    let v = theme.vars
    HStack(spacing: v.spacing2, content: content)
      .font(v.labelMedium.font)
      .padding(v.spacing3)
      .frame(maxWidth: .infinity, alignment: .leading)
      .rule(v.colorBorder, edge: .bottom, width: v.strokeHairline)
  }
}

public struct InspectorSection<Content: View>: View {
  @Environment(\.theme) private var theme
  private let title: String
  private let open: Binding<Bool>?
  private let initiallyOpen: Bool
  private let content: () -> Content

  public init(
    _ title: String, open: Binding<Bool>? = nil, initiallyOpen: Bool = true,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.title = title
    self.open = open
    self.initiallyOpen = initiallyOpen
    self.content = content
  }

  public var body: some View {
    let v = theme.vars
    Collapsible(
      title: title, open: open?.wrappedValue, initiallyOpen: initiallyOpen,
      onOpenChange: { open?.wrappedValue = $0 }
    ) {
      VStack(spacing: v.spacing1, content: content)
    }
    .padding(.horizontal, v.spacing1)
    .rule(v.colorBorder, edge: .bottom, width: v.strokeHairline)
  }
}

public struct InspectorRow<Content: View>: View {
  @Environment(\.theme) private var theme
  private let label: String
  private let mixed: Bool
  private let content: () -> Content

  public init(_ label: String, mixed: Bool = false, @ViewBuilder content: @escaping () -> Content) {
    self.label = label
    self.mixed = mixed
    self.content = content
  }

  public var body: some View {
    let v = theme.vars
    HStack(spacing: v.spacing2) {
      Text(label).frame(width: v.spacing4 * 4, alignment: .leading)
      if mixed {
        Text("Mixed").italic().foregroundStyle(v.colorContentMuted)
      } else {
        content()
      }
    }
    .frame(maxWidth: .infinity, minHeight: v.spacing3 * 2, alignment: .leading)
    .accessibilityElement(children: .contain)
    .accessibilityLabel(label)
  }
}

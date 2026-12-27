#if DAZZ_PROBE_COMPOSE || DAZZ_PROBE_ARKUI || !canImport(SwiftUI)
/// Scrollable list container with optional stable `scrollKey` for scroll restoration.
public struct List<Content: View> {
  let spacing: Double
  let scrollKey: String?
  let content: Content

  public init(
    spacing: Double = 12,
    scrollKey: String? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.spacing = spacing
    self.scrollKey = scrollKey
    self.content = content()
  }
}
#else
import SwiftUI
public typealias List<SelectionValue: Hashable, Content: SwiftUI.View> = SwiftUI.List<SelectionValue, Content>

#if os(iOS)
public extension SwiftUI.List where SelectionValue == Never {
  init<Rows: SwiftUI.View>(
    spacing: Double,
    scrollKey: String? = nil,
    @SwiftUI.ViewBuilder content: () -> Rows
  ) where Content == MobileListRows<Rows> {
    self.init { MobileListRows(rows: content()) }
  }

  init<Rows: SwiftUI.View>(
    scrollKey: String?,
    @SwiftUI.ViewBuilder content: () -> Rows
  ) where Content == MobileListRows<Rows> {
    self.init(spacing: 12, scrollKey: scrollKey, content: content)
  }
}

/// Keeps each native list row independently selectable, with one outline per group.
public struct MobileListRows<Rows: SwiftUI.View>: SwiftUI.View {
  let rows: Rows
  @Environment(\.mobilePalette) private var palette
  @Environment(\.mobileInsideList) private var grouped

  public var body: some SwiftUI.View {
    if !grouped {
      rows
    } else if #available(iOS 18, *) {
      SwiftUI.ForEach(sections: rows) { section in
        SwiftUI.Section {
          SwiftUI.ForEach(section.content) { row in
            row
              .listRowBackground(
                groupSurface(
                  first: row.id == section.content.first?.id,
                  last: row.id == section.content.last?.id
                )
              )
              .listRowSeparatorTint(palette.separator)
          }
        } header: {
          section.header
        } footer: {
          section.footer
        }
      }
    } else {
      rows
        .listRowBackground(palette.cell)
        .listRowSeparatorTint(palette.separator)
    }
  }

  private func groupSurface(first: Bool, last: Bool) -> some SwiftUI.View {
    // Extend interior edges beyond the row so only the group's outer corners
    // are rounded. SwiftUI still owns the inset separators and swipe actions.
    let radius: CGFloat = 24
    let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
    return shape.fill(palette.cell)
      .overlay(shape.strokeBorder(palette.separator, lineWidth: 1))
      .padding(.top, first ? 0 : -radius)
      .padding(.bottom, last ? 0 : -radius)
      .clipped()
  }
}
#else
public extension SwiftUI.List where SelectionValue == Never {
  init(
    spacing: Double,
    scrollKey: String? = nil,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(content: content)
  }

  init(
    scrollKey: String?,
    @SwiftUI.ViewBuilder content: () -> Content
  ) {
    self.init(content: content)
  }
}
#endif
#endif

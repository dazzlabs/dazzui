import SwiftUI

/// Stacked focus-card deck for triaging one high-priority item at a time.
/// Displays a subtle depth card behind the active card when `items.count > 1`
/// and provides compact previous/next stepping controls in its header.
public struct MobileDecisionDeck<Item: Identifiable, CardContent: View>: View {
  @Environment(\.mobilePalette) private var palette

  public let title: String
  public let items: [Item]
  @Binding public var currentIndex: Int
  public let nextLabel: String
  public let cardTone: (Item) -> MobileTone
  @ViewBuilder public let content: (Item) -> CardContent

  public init(
    title: String,
    items: [Item],
    currentIndex: Binding<Int>,
    nextLabel: String = "Next",
    cardTone: @escaping (Item) -> MobileTone = { _ in .warning },
    @ViewBuilder content: @escaping (Item) -> CardContent
  ) {
    self.title = title
    self.items = items
    self._currentIndex = currentIndex
    self.nextLabel = nextLabel
    self.cardTone = cardTone
    self.content = content
  }

  private var safeIndex: Int {
    guard !items.isEmpty else { return 0 }
    return min(max(currentIndex, 0), items.count - 1)
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      MobileSectionHeader(title) {
        if items.count > 1 {
          HStack(spacing: 6) {
            Text("\(safeIndex + 1) / \(items.count)")
              .font(.caption2.weight(.bold).monospaced())
              .foregroundStyle(palette.warnText)

            Button {
              withAnimation(.easeInOut(duration: 0.2)) {
                currentIndex = (safeIndex + 1) % items.count
              }
            } label: {
              HStack(spacing: 2) {
                Text(nextLabel)
                Image(systemName: "chevron.right")
              }
              .font(.caption2.weight(.semibold))
              .foregroundStyle(palette.colorContent)
              .padding(.horizontal, 8)
              .padding(.vertical, 3.5)
              .background(palette.colorSurfaceMuted, in: Capsule())
              .overlay(Capsule().strokeBorder(palette.separator, lineWidth: 1))
            }
            .buttonStyle(.plain)
          }
        } else if items.count == 1 {
          MobileBadge("1", tone: .warning, monospaced: true)
        }
      }

      if let activeItem = items.indices.contains(safeIndex) ? items[safeIndex] : nil {
        ZStack(alignment: .bottom) {
          if items.count > 1 {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
              .fill(palette.colorSurfaceMuted.opacity(0.72))
              .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                  .strokeBorder(palette.separator, lineWidth: 1)
              )
              .frame(height: 22)
              .padding(.horizontal, 12)
              .offset(y: 7)
          }

          MobileCard(
            variant: .outlined(cardTone(activeItem), lineWidth: 1.5),
            padding: 15,
            cornerRadius: 20
          ) {
            content(activeItem)
          }
        }
        .padding(.bottom, items.count > 1 ? 6 : 0)
      }
    }
  }
}

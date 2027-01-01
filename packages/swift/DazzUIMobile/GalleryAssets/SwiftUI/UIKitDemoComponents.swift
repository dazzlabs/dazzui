import SwiftUI
import UIKit

struct GalleryTabPillButton: View {
  let title: LocalizedStringKey
  let systemImage: String
  let isSelected: Bool
  let selectedTint: Color
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      HStack(spacing: 6) {
        Image(systemName: systemImage)
        Text(title)
          .font(Font(UIFont.systemFont(ofSize: 13, weight: .semibold)))
      }
      .padding(.horizontal, 12)
      .padding(.vertical, 7)
      .background(isSelected ? selectedTint : Color(uiColor: .tertiarySystemFill))
      .foregroundStyle(isSelected ? Color.white : Color(uiColor: .label))
      .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    .buttonStyle(.plain)
  }
}

struct SectionCard<Content: View>: View {
  let title: String
  let subtitle: String
  @ViewBuilder let content: () -> Content

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      VStack(alignment: .leading, spacing: 3) {
        Text(title)
          .font(Font(UIFont.systemFont(ofSize: 15, weight: .semibold)))
          .foregroundStyle(Color(uiColor: .label))
        Text(subtitle)
          .font(Font(UIFont.systemFont(ofSize: 12)))
          .foregroundStyle(Color(uiColor: .secondaryLabel))
      }
      content()
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Color(uiColor: .secondarySystemGroupedBackground))
    .clipShape(RoundedRectangle(cornerRadius: 12))
  }
}

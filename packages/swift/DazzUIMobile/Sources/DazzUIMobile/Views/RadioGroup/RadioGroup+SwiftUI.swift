#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension RadioGroup: SwiftUI.View {
  public var body: some SwiftUI.View {
    if items.contains(where: { $0.subtitle != nil || $0.isDisabled }) {
      RadioGroupRichBody(
        label: label,
        items: items,
        disabledIndices: disabledIndices,
        selection: $selection
      )
    } else {
      let choice = MobilePickerSelection(count: items.count, selected: selection) { selection = $0 }
      Picker(label ?? "", selection: choice.binding) {
        SwiftUI.ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
          SwiftUI.Text(item.title).tag(Optional(idx))
        }
      }
      #if os(macOS)
      .pickerStyle(.radioGroup)
      #else
      .pickerStyle(.inline)
      #endif
      .disabled(choice.index == nil)
    }
  }
}

private struct RadioGroupRichBody: SwiftUI.View {
  let label: String?
  let items: [RadioOption]
  let disabledIndices: Set<Int>
  @SwiftUI.Binding var selection: Int

  @Environment(\.mobilePalette) private var palette
  @Environment(\.isEnabled) private var isEnabled

  var body: some SwiftUI.View {
    let choice = MobilePickerSelection(
      count: items.count,
      selected: selection,
      enabled: isEnabled,
      disabledIndices: disabledIndices
    ) { selection = $0 }

    SwiftUI.VStack(alignment: .leading, spacing: 0) {
      if let label, !label.isEmpty {
        SwiftUI.Text(label)
          .font(.subheadline.weight(.medium))
          .foregroundStyle(palette.colorContentSecondary)
          .padding(.bottom, 6)
      }
      SwiftUI.ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
        let isSelected = idx == choice.index
        let itemEnabled = isEnabled && !item.isDisabled
        SwiftUI.Button {
          choice.select(idx)
        } label: {
          SwiftUI.HStack(alignment: .center, spacing: 12) {
            ZStack {
              Circle()
                .strokeBorder(
                  isSelected ? palette.accent : palette.colorBorderStrong,
                  lineWidth: isSelected ? 2 : 1.5
                )
                .frame(width: 20, height: 20)
              if isSelected {
                Circle()
                  .fill(palette.accent)
                  .frame(width: 10, height: 10)
              }
            }
            SwiftUI.VStack(alignment: .leading, spacing: 2) {
              SwiftUI.Text(item.title)
                .foregroundStyle(palette.colorContent)
              if let subtitle = item.subtitle, !subtitle.isEmpty {
                SwiftUI.Text(subtitle)
                  .font(.subheadline)
                  .foregroundStyle(palette.colorContentSecondary)
              }
            }
            SwiftUI.Spacer(minLength: 0)
          }
          .padding(.vertical, 10)
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!itemEnabled)
        .opacity(item.isDisabled && isEnabled ? 0.45 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        if idx < items.count - 1 {
          SwiftUI.Divider()
            .overlay(palette.separator)
        }
      }
    }
    .accessibilityElement(children: .contain)
  }
}
#endif

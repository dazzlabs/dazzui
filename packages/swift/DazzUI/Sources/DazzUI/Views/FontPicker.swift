#if os(macOS)
  import SwiftUI

  public struct FontChoice: Equatable {
    public var family: String
    public var size: CGFloat
    public var weight: Weight
    public enum Weight: String, CaseIterable {
      case regular = "Regular"
      case bold = "Bold"
    }
    public init(family: String, size: CGFloat, weight: Weight = .regular) {
      self.family = family
      self.size = size
      self.weight = weight
    }
  }

  public struct FontPicker: View {
    @Binding private var selection: FontChoice
    public var families: [String]
    public var sizes: [CGFloat]
    @Environment(\.theme) private var theme
    public init(
      selection: Binding<FontChoice>, families: [String],
      sizes: [CGFloat] = [12, 14, 16, 18, 20, 24]
    ) {
      _selection = selection
      self.families = families
      self.sizes = sizes
    }
    private var sample: some View {
      Text("Aa").font(
        .custom(selection.family, fixedSize: max(1, selection.size)).weight(
          selection.weight == .bold ? .bold : .regular))
    }
    private var familyChoices: some View {
      ForEach(families, id: \.self) { family in
        Button(
          size: .small, variant: selection.family == family ? .tinted : .plain,
          tint: selection.family == family ? .primary : .neutral,
          action: { selection.family = family }
        ) {
          Text(family).font(.custom(family, fixedSize: theme.vars.bodyMedium.size))
        }
      }
    }

    public var body: some View {
      let v = theme.vars
      Popover(align: .start) { state in
        Button(variant: .outlined, tint: .neutral, enabled: !families.isEmpty, action: state.toggle)
        {
          HStack(spacing: v.spacing2) {
            sample.frame(width: v.spacing8, height: v.spacing5).minimumScaleFactor(0.3)
            Text(selection.family)
            Text(selection.weight.rawValue)
            Text(selection.size.formatted() + " pt")
          }
        }
      } content: {
        VStack(alignment: .leading, spacing: v.spacing2) {
          if families.count > 7 {
            ScrollView {
              LazyVStack(alignment: .leading, spacing: v.spacing2) { familyChoices }
            }
            .frame(height: (v.metrics(.small).size + v.spacing2) * 7)
          } else {
            familyChoices
          }
          HStack(spacing: v.spacing1) {
            ForEach(FontChoice.Weight.allCases, id: \.self) { weight in
              Button(
                size: .small, variant: selection.weight == weight ? .tinted : .plain,
                tint: selection.weight == weight ? .primary : .neutral,
                action: { selection.weight = weight }
              ) { Text(weight.rawValue) }
            }
            Menu(
              items: sizes.filter { $0 > 0 }.map { size in
                MenuItem(
                  size.formatted(), checked: selection.size == size,
                  onSelect: { selection.size = size })
              }
            ) { state in
              Button(size: .small, enabled: sizes.contains(where: { $0 > 0 }), action: state.toggle)
              { Text(selection.size.formatted() + " pt") }
            }
          }
        }
      }
    }
  }
#endif

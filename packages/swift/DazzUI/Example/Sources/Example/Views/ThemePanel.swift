import DazzUI
import SwiftUI

/// Appearance, UI scale, platform options and theme families for this window.
struct ThemePanel: View, Equatable {
  @Binding var theme: ThemeChoice
  @Binding var variant: ThemeVariant
  @Binding var sizing: ThemeSizing
  @Binding var scaling: CGFloat
  @Binding var menuPresentation: MenuPresentation
  @Binding var surfaceMaterial: SurfaceMaterial
  @Binding var iconPack: IconPack
  var omarchy: OmarchyPalette?
  var followingOmarchy = false
  var onFollowOmarchy: ((Bool) -> Void)?

  private let themeValue: ThemeChoice
  private let variantValue: ThemeVariant
  private let sizingValue: ThemeSizing
  private let scalingValue: CGFloat
  private let menuPresentationValue: MenuPresentation
  private let surfaceMaterialValue: SurfaceMaterial
  private let iconPackValue: IconPack

  @Environment(\.theme) private var current
  @Environment(\.isGlassActive) private var glass

  init(
    theme: Binding<ThemeChoice>,
    variant: Binding<ThemeVariant> = .constant(.tinted),
    sizing: Binding<ThemeSizing>,
    scaling: Binding<CGFloat>,
    menuPresentation: Binding<MenuPresentation>,
    surfaceMaterial: Binding<SurfaceMaterial> = .constant(.standard),
    iconPack: Binding<IconPack> = .constant(.lucide),
    omarchy: OmarchyPalette? = nil,
    followingOmarchy: Bool = false,
    onFollowOmarchy: ((Bool) -> Void)? = nil
  ) {
    self._theme = theme
    self._variant = variant
    self._sizing = sizing
    self._scaling = scaling
    self._menuPresentation = menuPresentation
    self._surfaceMaterial = surfaceMaterial
    self._iconPack = iconPack
    self.omarchy = omarchy
    self.followingOmarchy = followingOmarchy
    self.onFollowOmarchy = onFollowOmarchy
    self.themeValue = theme.wrappedValue
    self.variantValue = variant.wrappedValue
    self.sizingValue = sizing.wrappedValue
    self.scalingValue = scaling.wrappedValue
    self.menuPresentationValue = menuPresentation.wrappedValue
    self.surfaceMaterialValue = surfaceMaterial.wrappedValue
    self.iconPackValue = iconPack.wrappedValue
  }

  static func == (lhs: ThemePanel, rhs: ThemePanel) -> Bool {
    lhs.themeValue == rhs.themeValue
      && lhs.variantValue == rhs.variantValue
      && lhs.sizingValue == rhs.sizingValue
      && lhs.scalingValue == rhs.scalingValue
      && lhs.menuPresentationValue == rhs.menuPresentationValue
      && lhs.surfaceMaterialValue == rhs.surfaceMaterialValue
      && lhs.iconPackValue == rhs.iconPackValue
      && lhs.omarchy == rhs.omarchy
      && lhs.followingOmarchy == rhs.followingOmarchy
      && (lhs.onFollowOmarchy == nil) == (rhs.onFollowOmarchy == nil)
  }

  var body: some View {
    let vars = current.vars
    VStack(spacing: 0) {
      HStack {
        Text("Theme").fontWeight(.bold)
        Spacer()
        Tooltip {
          Text(theme.dark ? "Switch to light" : "Switch to dark")
        } content: {
          DazzUI.Toggle(
            pressed: theme.dark,
            glyphOnly: true,
            accessibilityName: theme.dark ? "Switch to light" : "Switch to dark",
            action: { theme.dark.toggle() }
          ) {
            Icon(theme.dark ? ExampleIcon.weatherMoon.glyph : ExampleIcon.weatherSunny.glyph)
          }
        }
      }
      .padding(.horizontal, vars.spacing4)
      .frame(height: vars.frameTitlebarSize)
      .overlay(alignment: .bottom) {
        Rectangle().fill(vars.colorBorder).frame(height: vars.strokeHairline)
      }
      ScrollView {
        let columns = Array(
          repeating: GridItem(.flexible(), spacing: vars.spacing2),
          count: 3
        )
        LazyVStack(alignment: .leading, spacing: 0) {
          VStack(alignment: .leading, spacing: vars.spacing2) {
            SectionLabel { Text("Variant") }
              .font(vars.labelTiny.font)
            SegmentedControl(
              items: [
                SegmentedItem(value: ThemeVariant.tinted, label: "Tinted"),
                SegmentedItem(value: ThemeVariant.minimal, label: "Minimal"),
              ],
              value: variant, onValueChange: { variant = $0 },
              stretch: true
            )
            SectionLabel { Text("Icons") }
              .font(vars.labelTiny.font)
            SegmentedControl(
              items: IconPack.allCases.map { pack in
                SegmentedItem(value: pack, label: pack.title)
              },
              value: iconPack, onValueChange: { iconPack = $0 },
              stretch: true
            )
            if SurfaceMaterial.isGlassSupported {
              SectionLabel { Text("Material") }
                .font(vars.labelTiny.font)
              SegmentedControl(
                items: SurfaceMaterial.availableCases.map { item in
                  SegmentedItem(value: item, label: item.rawValue.capitalized)
                },
                value: surfaceMaterial.effective,
                onValueChange: { surfaceMaterial = $0 },
                stretch: true
              )
              if surfaceMaterial == .glass && !glass {
                Text("Reduce Transparency is on. Controls use solid colors.")
                  .font(vars.bodySmall.font)
                  .foregroundStyle(vars.colorContentSecondary)
              }
            }
            SectionLabel { Text("Scaling") }
              .font(vars.labelTiny.font)
            SegmentedControl(
              items: [
                SegmentedItem(value: 0.85, label: "85%"),
                SegmentedItem(value: 1, label: "100%"),
                SegmentedItem(value: 1.10, label: "110%"),
                SegmentedItem(value: 1.15, label: "115%"),
              ],
              value: scaling, onValueChange: { scaling = $0 },
              stretch: true
            )
          }
          .padding(.horizontal, vars.spacing4)
          .padding(.bottom, vars.spacing3)
          #if os(macOS) || os(Windows) || os(Linux)
            DazzUI.Toggle(
              pressed: sizing == .system, size: .small,
              accessibilityName: "Follow system sizing",
              action: {
                sizing = sizing == .system ? .design : .system
              }
            ) { Text("Follow system sizing") }
            .padding(.horizontal, vars.spacing4)
            .padding(.bottom, vars.spacing2)
          #endif
          #if os(macOS) || ((os(Windows) || os(Linux)) && !CROSS_SWIFTUI_HARMONY)
            DazzUI.Toggle(
              pressed: menuPresentation == .native, size: .small,
              accessibilityName: "Use native menus",
              action: {
                menuPresentation = menuPresentation == .native ? .custom : .native
              }
            ) { Text("Use native menus") }
            .padding(.horizontal, vars.spacing4)
            .padding(.bottom, vars.spacing2)
          #endif
          if let omarchy {
            VStack(alignment: .leading, spacing: vars.spacing2) {
              SectionLabel { Text("This machine") }
                .font(vars.labelTiny.font)
                .frame(height: vars.spacing5)
              LazyVGrid(columns: columns, spacing: vars.spacing2) {
                let omarchyHalf = half(omarchy, dark: theme.dark)
                tile(
                  palette: ThemePreviewPalette(
                    vars: omarchyHalf.themeVariables.withVariant(
                      variant, colorScheme: omarchyHalf.colorScheme)),
                  title: omarchy.title ?? "Omarchy",
                  selected: followingOmarchy,
                  action: { onFollowOmarchy?(true) }
                )
              }
            }
            .padding(.vertical, vars.spacing2)
            .padding(.horizontal, vars.spacing4)
          }
          ForEach(themeFamilyGroups, id: \.title) { group in
            VStack(alignment: .leading, spacing: vars.spacing2) {
              SectionLabel { Text(group.title) }
                .font(vars.labelTiny.font)
                .frame(height: vars.spacing5)
              LazyVGrid(columns: columns, spacing: vars.spacing2) {
                ForEach(group.families, id: \.self) { family in
                  familyTile(family)
                }
              }
            }
            .padding(.vertical, vars.spacing2)
            .padding(.horizontal, vars.spacing4)
          }
        }
        .padding(.vertical, vars.spacing2)
      }
    }
    .frame(maxHeight: .infinity)
  }

  /// The Omarchy theme in the half asked for: as it ships, or its opposite.
  private func half(_ palette: OmarchyPalette, dark: Bool) -> OmarchyPalette {
    (palette.colorScheme == .dark) == dark ? palette : palette.opposite
  }

  private func familyTile(_ family: ThemeFamily) -> some View {
    var choice = theme
    choice.family = family.value
    return tile(
      palette: ThemePreviewPalette.forTheme(choice.name, variant: variant),
      title: family.title,
      selected: !followingOmarchy && family.value == theme.family,
      action: {
        onFollowOmarchy?(false)
        theme.family = family.value
      }
    )
  }

  private func tile(
    palette: ThemePreviewPalette,
    title: String,
    selected: Bool,
    action: @escaping () -> Void
  ) -> some View {
    let vars = current.vars
    return OptionCard(
      selected: selected,
      padding: EdgeInsets(),
      action: action,
      title: {
        VStack(spacing: 0) {
          ThemePreview(palette: palette, height: vars.spacing10, framed: false)
          Text(title)
            .font(vars.labelTiny.font)
            .lineLimit(1)
            .truncationMode(.tail)
            .padding(.horizontal, vars.spacing15)
            .frame(maxWidth: .infinity)
            .frame(height: vars.spacing6)
        }
      },
      description: { EmptyView() }
    )
    .accessibilityLabel(title)
  }
}

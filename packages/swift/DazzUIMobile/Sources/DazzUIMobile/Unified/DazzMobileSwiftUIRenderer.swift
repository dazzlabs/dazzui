#if canImport(SwiftUI)
import SwiftUI

private struct DazzMobileIconPackKey: EnvironmentKey {
  static let defaultValue: DazzMobileIconPack = .phosphor
}

private struct DazzMobileInsideListKey: EnvironmentKey {
  static let defaultValue: Bool = false
}

private extension EnvironmentValues {
  var dazzMobileIconPack: DazzMobileIconPack {
    get { self[DazzMobileIconPackKey.self] }
    set { self[DazzMobileIconPackKey.self] = newValue }
  }

  var dazzMobileInsideList: Bool {
    get { self[DazzMobileInsideListKey.self] }
    set { self[DazzMobileInsideListKey.self] = newValue }
  }
}

public extension DazzMobileVectorGlyph {
  /// Convert a `DazzUIMobile` `VectorCommand` array into a cross-platform `DazzMobileVectorGlyph`.
  static func fromVectorCommands(
    _ commands: [VectorCommand],
    viewBox: CGFloat = 256,
    isStroked: Bool = false,
    strokeWidth: CGFloat = 0
  ) -> DazzMobileVectorGlyph {
    let mapped: [DazzMobilePathCommand] = commands.map { cmd in
      switch cmd {
      case .move(let x, let y): return .move(Double(x), Double(y))
      case .line(let x, let y): return .line(Double(x), Double(y))
      case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
        return .curve(Double(c1x), Double(c1y), Double(c2x), Double(c2y), Double(x), Double(y))
      case .close: return .close
      }
    }
    return fromPathCommands(
      mapped,
      viewBox: Double(viewBox),
      isStroked: isStroked,
      strokeWidth: Double(strokeWidth)
    )
  }
}

/// SwiftUI may reset a dialog binding on either side of its button action.
/// Let the explicit choice win over a passive dismissal in the same turn.
@MainActor
final class MobileDialogResponse {
  private var resolved = false

  func choose(_ action: () -> Void) {
    guard !resolved else { return }
    resolved = true
    action()
  }

  func binding(isPresented: Bool, onDismiss: @escaping () -> Void) -> Binding<Bool> {
    Binding(get: { isPresented }, set: { next in
      guard isPresented, !next, !self.resolved else { return }
      Task { @MainActor in self.choose(onDismiss) }
    })
  }
}

extension MobilePickerSelection {
  var binding: Binding<Int?> {
    Binding(get: { index }, set: { next in
      if let next { select(next) }
    })
  }
}

/// Renders a cross-platform ``DazzMobileNode`` tree using stock Apple SwiftUI
/// views themed by `DazzUIMobile`'s `Palette` and `.mobileTheme` (zero UIKit,
/// zero SF Symbols).
public func renderDazzMobileToSwiftUI(_ node: DazzMobileNode) -> some View {
  DazzMobileSwiftUIView(node: node)
}

/// Pure-SwiftUI renderer view for any ``DazzMobileNode`` tree.
public struct DazzMobileSwiftUIView: View {
  public let node: DazzMobileNode

  @Environment(\.mobilePalette) private var palette
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.mobileThemeVariant) private var variant
  @Environment(\.dazzMobileIconPack) private var iconPack
  @Environment(\.displayScale) private var displayScale
  @Environment(\.dazzMobileInsideList) private var insideList

  public init(node: DazzMobileNode) {
    self.node = node
  }

  public var body: some View {
    renderNode(node)
  }

  @ViewBuilder
  private func renderNode(_ node: DazzMobileNode) -> some View {
    switch node {
    case .themeScope(let family, let dark, let variant, let pack, let children):
      DazzMobileSwiftUIView(node: .group(children))
        .mobileTheme(family, colorScheme: dark ? .dark : .light, variant: variant)
        .environment(\.dazzMobileIconPack, pack)
        .environment(\.colorScheme, dark ? .dark : .light)

    case .tabs(let selectedIndex, let onSelect, let tabs):
      let choice = MobilePickerSelection(
        count: tabs.count, selected: selectedIndex, onSelect: onSelect)
      let selection = Binding<Int>(
        get: { choice.index ?? 0 },
        set: choice.select
      )
      TabView(selection: selection) {
        ForEach(Array(tabs.enumerated()), id: \.element.id) { index, tab in
          renderTab(tab)
            .tabItem {
              Text(tab.title)
              tab.icon.tabImage(pack: iconPack, scale: displayScale)
            }
            .tag(index)
        }
      }

    case .screen:
      NavigationStack { page(node, nativeBack: false) }

    case .list(_, _, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      let listView = List {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          DazzMobileSwiftUIView(node: child)
        }
      }
      #if os(iOS)
      .mobileGroupedList()
      .scrollDismissesKeyboard(.interactively)
      #endif
      .environment(\.dazzMobileInsideList, true)
      attachModals(modalNodes, to: listView)

    case .section(let header, let footer, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      attachModals(modalNodes, to: Section {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      } header: {
        if let header {
          Text(header)
        }
      } footer: {
        if let footer {
          Text(footer)
        }
      })

    case .listItem(let title, let subtitle, let leadingIcon, let trailingText, let trailingBadge, let onTap):
      let rowContent = HStack {
        if let leadingIcon {
          DazzMobileVectorIconView(name: leadingIcon, size: 20, pack: iconPack)
            .foregroundStyle(.tint)
        }
        VStack(alignment: .leading) {
          Text(title)
            .foregroundStyle(.primary)
          if let subtitle, !subtitle.isEmpty {
            Text(subtitle)
              .font(.subheadline)
              .foregroundStyle(.secondary)
          }
        }
        Spacer()
        if let trailingText, !trailingText.isEmpty {
          Text(trailingText).foregroundStyle(.secondary)
        } else if onTap != nil && trailingBadge == nil {
          DazzMobileVectorIconView(name: .chevronRight, size: 15, pack: iconPack)
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
        }
      }
      .badge(trailingBadge.map { Text($0) })

      if let onTap {
        Button(action: onTap) { rowContent.contentShape(Rectangle()) }
          .buttonStyle(.plain)
      } else {
        rowContent
      }

    case .column(let spacing, let alignment, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      attachModals(modalNodes, to: VStack(alignment: mapAlignment(alignment), spacing: spacing) {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      })

    case .row(let spacing, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      attachModals(modalNodes, to: HStack(alignment: .center, spacing: spacing) {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      })

    case .flow(let horizontal, let vertical, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      attachModals(modalNodes, to: MobileFlowLayout(horizontal: horizontal, vertical: vertical) {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      })

    case .spacer(let width, let height):
      if width != nil || height != nil {
        Color.clear
          .frame(
            width: width.map { CGFloat($0) },
            height: height.map { CGFloat($0) }
          )
      } else {
        Spacer()
      }

    case .text(let text, let role, let tone, let maxLines):
      Text(text)
        .font(mapFont(role))
        .foregroundStyle(tone.map { colorForTone($0) } ?? defaultTextColor(role))
        .lineLimit(maxLines)

    case .card(_, let selected, let accent, let onTap, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      let contents = VStack(alignment: .leading) {
        if accent != nil || selected {
          HStack {
            if let accent {
              Circle().fill(cardAccent(accent)).frame(width: 10, height: 10)
            }
            Spacer()
            if selected {
              DazzMobileVectorIconView(name: .check, size: 16, pack: iconPack)
                .accessibilityLabel("Selected")
                .foregroundStyle(.tint)
            }
          }
          .frame(height: 16)
        }
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      attachModals(modalNodes, to: nativeCard(contents, onTap: onTap))

    case .divider:
      Divider()

    case .button(let label, let role, let enabled, let onTap):
      renderButton(label: label, role: role, enabled: enabled, onTap: onTap)

    case .actionMenu(let label, let items, let contextual, let enabled, let onSelect):
      let actions = ForEach(items.indices, id: \.self) { index in
        Button(items[index]) { onSelect(index) }
      }
      let menu = Menu {
        actions
      } label: {
        Text(label)
          .frame(maxWidth: .infinity, alignment: .leading)
          .contentShape(Rectangle())
      }
      .buttonStyle(.borderless)
      .disabled(!enabled)
      if contextual {
        menu.contextMenu { if enabled { actions } }
      } else {
        menu
      }

    case .infoPopover(let label, let message, let enabled):
      MobileInfoPopover(label: label, message: message).disabled(!enabled)

    case .webLink(let label, let url, let share, let enabled):
      if let link = URL(string: url), link.scheme == "https", let host = link.host, !host.isEmpty {
        if share {
          ShareLink(label, item: link).disabled(!enabled)
        } else {
          Link(label, destination: link).disabled(!enabled)
        }
      } else {
        Text(label).foregroundStyle(.secondary)
      }

    case .stepper(let label, let value, let range, let enabled, let onChange):
      Stepper("\(label): \(value)", value: Binding(get: { value }, set: onChange), in: range)
        .disabled(!enabled)

    case .colorPicker(let label, let color, let enabled, let onChange):
      ColorPicker(label, selection: Binding(get: { mobileCGColor(color) }, set: { next in
        if let rgb = mobileSRGB(next) { onChange(rgb) }
      }), supportsOpacity: false)
      .disabled(!enabled)

    case .disclosure(let label, let expanded, let enabled, let onChange, let children):
      DisclosureGroup(label, isExpanded: Binding(get: { expanded }, set: onChange)) {
        renderStack(children)
      }
      .disabled(!enabled)

    case .toggleSwitch(let label, let isOn, let enabled, let onChange):
      Toggle(
        label,
        isOn: Binding(get: { isOn }, set: { onChange($0) })
      )
      .disabled(!enabled)

    case .checkbox(let label, let isChecked, let enabled, let onChange):
      Toggle(label, isOn: Binding(get: { isChecked }, set: onChange))
        #if os(macOS)
        .toggleStyle(.checkbox)
        #endif
        .disabled(!enabled)

    case .slider(let label, let value, let minVal, let maxVal, let steps, let enabled, let onChange):
      let scale = MobileSliderScale(value: value, min: minVal, max: maxVal, steps: steps,
        enabled: enabled, onChange: onChange)
      VStack(alignment: .leading, spacing: 6) {
        if let label {
          Text(label)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(palette.colorContent)
        }
        let binding = Binding(get: { scale.value }, set: scale.change)
        if scale.intervals > 0 {
          Slider(value: binding, in: scale.lower...scale.upper, step: scale.step)
            .disabled(!scale.enabled)
        } else {
          Slider(value: binding, in: scale.lower...scale.upper)
            .disabled(!scale.enabled)
        }
      }

    case .textEditor(let label, let value, let enabled, let focus, let onChange):
      MobileTextEditor(
        label: label, text: Binding(get: { value }, set: { if enabled { onChange($0) } }),
        onFocusChange: focus
      )
      .disabled(!enabled)

    case .textField(
      let label,
      let value,
      let placeholder,
      let isSecure,
      let errorText,
      let supportingText,
      let enabled,
      let submitAction,
      let onChange,
      let onSubmit
    ):
      VStack(alignment: .leading, spacing: 4) {
        if let label {
          Text(label)
            .font(.caption.weight(.medium))
            .foregroundStyle(palette.colorContentSecondary)
        }
        let binding = Binding(get: { value }, set: { if enabled { onChange($0) } })
        if isSecure {
          SecureField(placeholder, text: binding)
            .textFieldStyle(.roundedBorder)
            .submitLabel(mapSubmitLabel(submitAction))
            .onSubmit { if enabled { onSubmit?() } }
            .disabled(!enabled)
        } else {
          TextField(placeholder, text: binding)
            .textFieldStyle(.roundedBorder)
            .submitLabel(mapSubmitLabel(submitAction))
            .onSubmit { if enabled { onSubmit?() } }
            .disabled(!enabled)
        }
        if let errorText, !errorText.isEmpty {
          Text(errorText)
            .font(.caption)
            .foregroundStyle(palette.dangerText)
        } else if let supportingText, !supportingText.isEmpty {
          Text(supportingText)
            .font(.caption)
            .foregroundStyle(palette.colorContentSecondary)
        }
      }

    case .searchField(let query, let placeholder, let enabled, let onQueryChange, let onSubmit):
      HStack {
        TextField(placeholder, text: Binding(get: { query }, set: { if enabled { onQueryChange($0) } }))
          .textFieldStyle(.roundedBorder)
          .submitLabel(.search)
          .onSubmit { if enabled { onSubmit?(query) } }
        if !query.isEmpty {
          Button { onQueryChange("") } label: {
            DazzMobileVectorIconView(name: .close, size: 18, pack: iconPack).accessibilityLabel("Clear search")
          }
          .buttonStyle(.borderless)
        }
      }
      .disabled(!enabled)

    case .segmented(let options, let selectedIndex, let onSelect):
      let selection = MobilePickerSelection(count: options.count, selected: selectedIndex, onSelect: onSelect)
      Picker("", selection: selection.binding) {
        ForEach(Array(options.enumerated()), id: \.offset) { idx, option in
          Text(option).tag(Optional(idx))
        }
      }
      .pickerStyle(.segmented)
      .disabled(selection.index == nil)
      .labelsHidden()

    case .chip(let label, let selected, let enabled, let icon, let onTap):
      Toggle(isOn: Binding(get: { selected }, set: { if $0 != selected { onTap() } })) {
        HStack(spacing: 5) {
          if let icon {
            DazzMobileVectorIconView(name: icon, size: 14, pack: iconPack)
              .frame(width: 14, height: 14)
              .accessibilityHidden(true)
          }
          Text(label)
        }
      }
      .toggleStyle(.button)
      .fixedSize(horizontal: false, vertical: true)
      .disabled(!enabled)

    case .badge(let text, let tone, let containerColor, let contentColor):
      let bg = containerColor.map(argbToSwiftUIColor) ?? palette.fill(for: mapTone(tone))
      let fg = contentColor.map(argbToSwiftUIColor) ?? palette.onFill(for: mapTone(tone))
      Text(text)
        .font(.caption.weight(.semibold))
        .foregroundStyle(fg)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(bg, in: Capsule())

    case .progress(let value, let total, let label, let style, let tone):
      let progressTint = palette.fill(for: mapTone(tone))
      if let value {
        VStack(alignment: .leading, spacing: 6) {
          if let label, !label.isEmpty {
            Text(label)
              .font(.subheadline)
              .foregroundStyle(palette.colorContentSecondary)
          }
          if style == .circular {
            let fraction = total > 0 ? min(max(value / total, 0), 1) : 0
            Gauge(value: fraction) {
              Text(label ?? "Progress")
            } currentValueLabel: {
              Text(fraction, format: .percent.precision(.fractionLength(0)))
            }
            .gaugeStyle(.accessoryCircular)
            .tint(progressTint)
          } else {
            ProgressView(value: min(max(value, 0), total), total: max(total, 0.001))
              .progressViewStyle(.linear)
              .tint(progressTint)
          }
        }
      } else {
        HStack(spacing: 10) {
          ProgressView()
            .tint(progressTint)
          if let label, !label.isEmpty {
            Text(label)
              .font(.subheadline)
              .foregroundStyle(palette.colorContentSecondary)
          }
        }
      }

    case .radioGroup(let label, let options, let selectedIndex, let enabled, let onSelect):
      let choice = MobilePickerSelection(
        count: options.count, selected: selectedIndex, enabled: enabled, onSelect: onSelect)
      Picker(label ?? "", selection: choice.binding) {
        ForEach(Array(options.enumerated()), id: \.offset) { idx, option in
          Text(option).tag(Optional(idx))
        }
      }
      #if os(macOS)
      .pickerStyle(.radioGroup)
      #else
      .pickerStyle(.inline)
      #endif
      .disabled(!enabled || choice.index == nil)

    case .select(let label, let options, let selectedIndex, let enabled, _, _, let onSelect):
      let selection = MobilePickerSelection(count: options.count, selected: selectedIndex, enabled: enabled, onSelect: onSelect)
      Picker(label, selection: selection.binding) {
        ForEach(Array(options.enumerated()), id: \.offset) { idx, option in
          Text(option).tag(Optional(idx))
        }
      }
      .pickerStyle(.menu)
      .disabled(!enabled || selection.index == nil)

    case .datePicker(let label, let isoDate, let compact, let enabled, let onChange):
      let binding = Binding<Date>(
        get: { isoDateToLocalDate(isoDate) },
        set: { date in
          let next = localDateToISODate(date)
          if enabled && next != isoDate { onChange(next) }
        }
      )
      let picker = DatePicker(label, selection: binding, displayedComponents: [.date])
        .disabled(!enabled)
      if compact {
        picker.datePickerStyle(.compact)
      } else {
        picker
      }

    case .pullToRefresh(_, let onRefresh, let children):
      renderStack(children)
        .refreshable {
          onRefresh()
        }

    case .swipeRow(let startLabel, let endLabel, let onStart, let onEnd, let children):
      renderStack(children)
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
          if startLabel != nil || onStart != nil {
            Button(startLabel ?? "Action") {
              onStart?()
            }
            .tint(palette.accent)
          }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
          if endLabel != nil || onEnd != nil {
            Button(endLabel ?? "Delete", role: .destructive) {
              onEnd?()
            }
            .tint(palette.danger)
          }
        }

    case .grid(let columns, let spacing, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      let gridColumns = Array(
        repeating: GridItem(.flexible(), spacing: CGFloat(spacing)),
        count: max(1, columns)
      )
      attachModals(modalNodes, to: LazyVGrid(columns: gridColumns, spacing: CGFloat(spacing)) {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      })

    case .adaptiveGrid(let minColumnWidth, let spacing, let children):
      let (contentNodes, modalNodes) = splitModals(children)
      let gridColumns = [
        GridItem(.adaptive(minimum: CGFloat(max(44, minColumnWidth))), spacing: CGFloat(spacing)),
      ]
      let gridView = LazyVGrid(columns: gridColumns, spacing: CGFloat(spacing)) {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      }
      if insideList {
        attachModals(modalNodes, to: gridView)
      } else {
        attachModals(modalNodes, to: ScrollView {
          gridView
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        })
      }

    case .sheet, .alert, .actionSheet:
      attachModals([node], to: EmptyView())

    case .icon(let name, let size, let tone, let description):
      DazzMobileVectorIconView(name: name, size: CGFloat(size), pack: iconPack)
        .foregroundStyle(tone.map { colorForTone($0) } ?? palette.colorContent)
        .accessibilityLabel(description ?? name.rawValue)

    case .group(let children):
      renderStack(children)
    }
  }

  private func cardAccent(_ accent: DazzMobileCardAccent) -> Color {
    switch accent {
    case .family(let family): return family.palette(for: colorScheme, variant: variant).accent
    case .tone(let tone): return colorForTone(tone)
    }
  }

  @ViewBuilder
  private func renderTab(_ tab: DazzMobileTab) -> some View {
    if tab.root.count == 1, let root = tab.root.first, case .screen = root {
      let presented = Binding(
        get: { tab.destination != nil },
        set: { visible in
          if !visible, case .screen(_, _, let back, _, _, _, _) = tab.destination { back?() }
        }
      )
      NavigationStack {
        page(root, nativeBack: false)
          .navigationDestination(isPresented: presented) {
            if let detail = tab.destination {
              page(detail, nativeBack: true)
            }
          }
      }
    } else {
      renderStack(tab.content)
    }
  }

  @ViewBuilder
  private func page(_ screen: DazzMobileNode, nativeBack: Bool) -> some View {
    if case .screen(let title, let showBack, let onBack, let largeTitle, let message, let revision, let children) = screen {
      DazzMobileSwiftUIView(node: .group(children))
        .navigationTitle(title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(largeTitle ? .large : .inline)
        #endif
        .toolbar {
          if showBack && !nativeBack {
            ToolbarItem(placement: backToolbarPlacement) {
              Button {
                onBack?()
              } label: {
                DazzMobileVectorIconView(name: .chevronLeft, size: 18, pack: iconPack)
                  .accessibilityLabel("Back")
              }
            }
          }
        }
        .overlay(alignment: .bottom) {
          if let message, !message.isEmpty {
            Text(message)
              .font(.callout)
              .padding()
              .background(.regularMaterial, in: Capsule())
              .padding()
              .allowsHitTesting(false)
              .id(revision)
          }
        }
    } else {
      DazzMobileSwiftUIView(node: screen)
    }
  }

  @ViewBuilder
  private func nativeCard<Content: View>(_ content: Content, onTap: (() -> Void)?) -> some View {
    if let onTap {
      Button(action: onTap) {
        if insideList { content } else { GroupBox { content } }
      }
      .buttonStyle(.plain)
    } else if insideList {
      content
    } else {
      GroupBox { content }
    }
  }

  @ViewBuilder
  private func renderStack(_ children: [DazzMobileNode]) -> some View {
    let (contentNodes, modalNodes) = splitModals(children)
    if contentNodes.count == 1, let only = contentNodes.first {
      attachModals(modalNodes, to: renderNode(only))
    } else {
      attachModals(modalNodes, to: VStack(alignment: .leading, spacing: 12) {
        ForEach(Array(contentNodes.enumerated()), id: \.offset) { _, child in
          renderNode(child)
        }
      })
    }
  }

  @ViewBuilder
  private func renderButton(
    label: String,
    role: DazzMobileButtonRole,
    enabled: Bool,
    onTap: @escaping () -> Void
  ) -> some View {
    switch role {
    case .filled:
      Button(label, action: onTap)
        .buttonStyle(.borderedProminent)
        .disabled(!enabled)
    case .tonal:
      Button(label, action: onTap)
        .buttonStyle(.bordered)
        .disabled(!enabled)
    case .outlined:
      Button(label, action: onTap)
        .buttonStyle(.bordered)
        .disabled(!enabled)
    case .plain:
      Button(label, action: onTap)
        .buttonStyle(.borderless)
        .disabled(!enabled)
    case .destructive:
      Button(label, role: .destructive, action: onTap)
        .buttonStyle(.bordered)
        .disabled(!enabled)
    }
  }

  private func splitModals(_ nodes: [DazzMobileNode]) -> (content: [DazzMobileNode], modals: [DazzMobileNode]) {
    var content: [DazzMobileNode] = []
    var modals: [DazzMobileNode] = []
    for node in nodes {
      if node.isModalPresentation {
        modals.append(node)
      } else {
        content.append(node)
      }
    }
    return (content, modals)
  }

  @ViewBuilder
  private func sheetContent(_ children: [DazzMobileNode]) -> some View {
    // Give native scroll containers a bounded viewport inside each detent.
    let ownsViewport = children.contains { child in
      switch child {
      case .list, .grid, .screen, .tabs: return true
      default: return false
      }
    }
    if ownsViewport {
      renderStack(children)
    } else {
      ScrollView {
        renderStack(children)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(16)
      }
    }
  }

  private func attachModals<V: View>(_ modals: [DazzMobileNode], to base: V) -> AnyView {
    var current = AnyView(base)
    for modal in modals {
      switch modal {
      case .sheet(let isPresented, _, let title, let detent, let onDismiss, let children):
        let binding = MobileDialogResponse().binding(isPresented: isPresented, onDismiss: onDismiss)
        current = AnyView(
          current.sheet(isPresented: binding) {
            NavigationStack {
              sheetContent(children)
              .environment(\.dazzMobileInsideList, false)
              .scrollDismissesKeyboard(.interactively)
              .navigationTitle(title ?? "")
              #if os(iOS)
              .navigationBarTitleDisplayMode(.inline)
              #endif
                }
            .presentationDetents([detent == .large ? .large : .medium])
          }
        )

      case .alert(
        let isPresented,
        _,
        let title,
        let message,
        let confirmLabel,
        let dismissLabel,
        let isDestructive,
        let onConfirm,
        let onDismiss
      ):
        let response = MobileDialogResponse()
        let binding = response.binding(isPresented: isPresented, onDismiss: onDismiss)
        current = AnyView(
          current.alert(title, isPresented: binding) {
            if let dismissLabel {
              Button(dismissLabel, role: .cancel) { response.choose(onDismiss) }
            }
            Button(confirmLabel, role: isDestructive ? .destructive : nil) { response.choose(onConfirm) }
          } message: {
            Text(message)
          }
        )

      case .actionSheet(
        let isPresented,
        _,
        let title,
        let message,
        let items,
        let destructiveIndex,
        let cancelLabel,
        let onSelect,
        let onDismiss
      ):
        let response = MobileDialogResponse()
        let binding = response.binding(isPresented: isPresented, onDismiss: onDismiss)
        current = AnyView(
          current.confirmationDialog(
            title ?? "",
            isPresented: binding,
            titleVisibility: (title?.isEmpty == false) ? .visible : .hidden
          ) {
            ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
              Button(
                item,
                role: idx == destructiveIndex ? .destructive : nil
              ) {
                response.choose { onSelect(idx) }
              }
            }
            Button(cancelLabel, role: .cancel) { response.choose(onDismiss) }
          } message: {
            if !message.isEmpty {
              Text(message)
            }
          }
        )

      default:
        break
      }
    }
    return current
  }

  private var backToolbarPlacement: ToolbarItemPlacement {
    #if os(iOS)
    return .navigationBarLeading
    #else
    return .navigation
    #endif
  }

  private func mapSubmitLabel(_ action: DazzMobileSubmitAction) -> SubmitLabel {
    switch action {
    case .done: return .done
    case .next: return .next
    case .search: return .search
    case .send: return .send
    }
  }

  private func mapAlignment(_ alignment: DazzMobileAlignment) -> HorizontalAlignment {
    switch alignment {
    case .leading: return .leading
    case .center: return .center
    case .trailing: return .trailing
    }
  }

  private func mapFont(_ role: DazzMobileTextRole) -> Font {
    switch role {
    case .title: return .title2.weight(.semibold)
    case .headline: return .headline
    case .body: return .body
    case .subheadline: return .subheadline
    case .caption: return .caption
    }
  }

  private func defaultTextColor(_ role: DazzMobileTextRole) -> Color {
    switch role {
    case .title, .headline, .body:
      return palette.colorContent
    case .subheadline, .caption:
      return palette.colorContentSecondary
    }
  }

  private func mapTone(_ tone: DazzMobileTone) -> MobileTone {
    switch tone {
    case .neutral: return .neutral
    case .accent: return .accent
    case .info: return .info
    case .success: return .success
    case .warning: return .warning
    case .danger: return .danger
    }
  }

  private func colorForTone(_ tone: DazzMobileTone) -> Color {
    palette.ink(for: mapTone(tone))
  }
}

private func isoDateToLocalDate(_ isoDate: String) -> Date {
  let parts = isoDate.split(separator: "-")
  guard parts.count == 3,
    let year = Int(parts[0]),
    let month = Int(parts[1]),
    let day = Int(parts[2])
  else {
    return Date(timeIntervalSince1970: DazzMobileDateCodec.defaultEpochSeconds)
  }
  var comps = DateComponents()
  comps.year = year
  comps.month = month
  comps.day = day
  comps.hour = 12
  return Calendar(identifier: .gregorian).date(from: comps)
    ?? Date(timeIntervalSince1970: DazzMobileDateCodec.epochSeconds(fromISODate: isoDate))
}

private func localDateToISODate(_ date: Date) -> String {
  let comps = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
  let year = comps.year ?? 2026
  let month = comps.month ?? 6
  let day = comps.day ?? 15
  let y = year < 1000 ? String(format: "%04d", max(0, year)) : "\(year)"
  let m = month < 10 ? "0\(month)" : "\(month)"
  let d = day < 10 ? "0\(day)" : "\(day)"
  return "\(y)-\(m)-\(d)"
}

private struct MobileInfoPopover: View {
  let label: String
  let message: String
  @State private var presented = false

  var body: some View {
    Button(label) { presented.toggle() }
      .popover(isPresented: $presented) {
        let content = Text(message).padding().frame(maxWidth: 300)
        #if os(iOS)
        if #available(iOS 16.4, *) {
          content.presentationCompactAdaptation(.popover)
        } else {
          content.presentationDetents([.medium])
        }
        #else
        content
        #endif
      }
  }
}

private func mobileSRGB(_ source: CGColor) -> UInt32? {
  guard let space = CGColorSpace(name: CGColorSpace.sRGB),
        let values = source.converted(to: space, intent: .defaultIntent, options: nil)?.components,
        values.count >= 3 else { return nil }
  return values.prefix(3).reduce(UInt32(0xFF)) { rgb, channel in
    (rgb << 8) | UInt32(UInt8(clamping: Int((channel * 255).rounded())))
  }
}

private func argbToSwiftUIColor(_ argb: UInt32) -> Color {
  Color(cgColor: mobileCGColor(argb))
}

private func mobileCGColor(_ argb: UInt32) -> CGColor {
  CGColor(srgbRed: CGFloat((argb >> 16) & 255) / 255,
    green: CGFloat((argb >> 8) & 255) / 255, blue: CGFloat(argb & 255) / 255,
    alpha: CGFloat(argb >> 24) / 255)
}

/// Pure-SwiftUI vector shape rendering ``DazzMobileVectorGlyph`` (zero SF Symbols).
internal struct DazzMobileVectorShape: Shape {
  let glyph: DazzMobileVectorGlyph

  func path(in rect: CGRect) -> Path {
    var path = Path()
    let viewBox = CGFloat(glyph.viewBox)
    guard viewBox > 0, rect.width > 0, rect.height > 0 else { return path }
    let scale = min(rect.width, rect.height) / viewBox
    let ox = rect.minX + (rect.width - viewBox * scale) / 2
    let oy = rect.minY + (rect.height - viewBox * scale) / 2
    @inline(__always) func point(_ x: Double, _ y: Double) -> CGPoint {
      CGPoint(x: ox + CGFloat(x) * scale, y: oy + CGFloat(y) * scale)
    }
    for command in glyph.parsePathCommands() {
      switch command {
      case .move(let x, let y):
        path.move(to: point(x, y))
      case .line(let x, let y):
        path.addLine(to: point(x, y))
      case .curve(let c1x, let c1y, let c2x, let c2y, let x, let y):
        path.addCurve(
          to: point(x, y),
          control1: point(c1x, c1y),
          control2: point(c2x, c2y)
        )
      case .close:
        path.closeSubpath()
      }
    }
    return path
  }
}

public extension DazzMobileIconName {
  /// Native tab bars require an Image. Resolve the selected vector pack at
  /// display scale, then leave selection colors and placement to SwiftUI.
  @MainActor
  func tabImage(pack: DazzMobileIconPack, scale: CGFloat) -> Image? {
    let renderer = ImageRenderer(content:
      DazzMobileVectorIconView(name: self, size: 24, pack: pack).foregroundStyle(.black))
    renderer.scale = scale
    return renderer.cgImage.map {
      Image(decorative: $0, scale: scale).renderingMode(.template)
    }
  }
}

private struct MobileTextEditor: View {
  let label: String
  @Binding var text: String
  let onFocusChange: ((Bool) -> Void)?
  @FocusState private var focused: Bool
  @State private var reportedFocus = false
  @ScaledMetric private var editorHeight = 120.0

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(label).font(.caption).foregroundStyle(.secondary)
      TextEditor(text: $text)
        .frame(height: editorHeight)
        .accessibilityLabel(label)
        .focused($focused)
        .task(id: focused) { reportFocus(focused) }
        .onDisappear { reportFocus(false) }
    }
  }

  private func reportFocus(_ value: Bool) {
    guard value != reportedFocus else { return }
    reportedFocus = value
    onFocusChange?(value)
  }
}

struct MobileFlowLayout: Layout {
  let horizontal: CGFloat
  let vertical: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    arrange(width: proposal.width, subviews: subviews)
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    _ = arrange(width: bounds.width, subviews: subviews) { view, point, size in
      view.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y),
                 anchor: .topLeading, proposal: ProposedViewSize(size))
    }
  }

  private func arrange(
    width: CGFloat?, subviews: Subviews,
    place: ((LayoutSubview, CGPoint, CGSize) -> Void)? = nil
  ) -> CGSize {
    let limit = width ?? .infinity
    var x: CGFloat = 0
    var y: CGFloat = 0
    var lineHeight: CGFloat = 0
    var usedWidth: CGFloat = 0
    for view in subviews {
      var size = view.sizeThatFits(.unspecified)
      if size.width > limit {
        size = view.sizeThatFits(ProposedViewSize(width: limit, height: nil))
      }
      if x > 0 && x + size.width > limit {
        x = 0
        y += lineHeight + vertical
        lineHeight = 0
      }
      place?(view, CGPoint(x: x, y: y), size)
      usedWidth = max(usedWidth, x + size.width)
      x += size.width + horizontal
      lineHeight = max(lineHeight, size.height)
    }
    return CGSize(width: usedWidth, height: y + lineHeight)
  }
}

private struct DazzMobileVectorIconView: View {
  let name: DazzMobileIconName
  let size: CGFloat
  let pack: DazzMobileIconPack

  var body: some View {
    let glyph = DazzMobileVectorGlyph.resolve(name, pack: pack)
    if glyph.isStroked {
      let scaledStroke = glyph.viewBox > 0
        ? CGFloat(glyph.strokeWidth) * (size / CGFloat(glyph.viewBox))
        : CGFloat(glyph.strokeWidth)
      DazzMobileVectorShape(glyph: glyph)
        .stroke(style: StrokeStyle(lineWidth: scaledStroke, lineCap: .round, lineJoin: .round))
        .frame(width: size, height: size)
    } else {
      DazzMobileVectorShape(glyph: glyph)
        .frame(width: size, height: size)
    }
  }
}
#endif

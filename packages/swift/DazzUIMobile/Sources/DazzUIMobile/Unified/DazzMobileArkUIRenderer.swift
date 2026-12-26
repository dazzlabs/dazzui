#if canImport(SwiftArkUI)
import SwiftArkUI

private struct ArkUIRenderContext {
  let dark: Bool
  let variant: ThemeVariant
  let iconPack: DazzMobileIconPack
  let scheme: MobileArkUIColorScheme
  let surfaces: ArkUISurfaces
  var insideList = false
  var insideColumn = false

  init(family: ThemeFamily, dark: Bool, variant: ThemeVariant, iconPack: DazzMobileIconPack) {
    self.dark = dark
    self.variant = variant
    self.iconPack = iconPack
    scheme = family.arkUIColorScheme(isDark: dark, variant: variant)
    surfaces = ArkUISurfaces(scheme: scheme, dark: dark, variant: variant)
  }

  static var `default`: ArkUIRenderContext {
    ArkUIRenderContext(family: .lime, dark: false, variant: .tinted, iconPack: .phosphor)
  }

  func withInsideList(_ inside: Bool) -> ArkUIRenderContext {
    var copy = self
    copy.insideList = inside
    return copy
  }

  func withInsideColumn(_ inside: Bool) -> ArkUIRenderContext {
    var copy = self
    copy.insideColumn = inside
    return copy
  }

  func cardAccent(_ accent: DazzMobileCardAccent) -> UInt32 {
    switch accent {
    case .family(let family): return family.arkUIColorScheme(isDark: dark, variant: variant).brand
    case .tone(let tone): return toneColor(tone)
    }
  }

  func toneColor(_ tone: DazzMobileTone) -> UInt32 {
    switch tone {
    case .neutral: return scheme.fontSecondary
    case .accent: return scheme.brand
    case .info: return scheme.fontEmphasize
    case .success: return scheme.confirm
    case .warning: return scheme.warning
    case .danger: return scheme.alert
    }
  }

  func badgeColors(for tone: DazzMobileTone) -> (container: UInt32, content: UInt32) {
    switch tone {
    case .neutral: return (surfaces.componentSecondary, scheme.fontPrimary)
    case .accent: return (scheme.brand, scheme.fontOnPrimary)
    case .info: return (scheme.brand, scheme.fontOnPrimary)
    case .success: return (scheme.confirm, scheme.fontOnPrimary)
    case .warning: return (scheme.warning, scheme.fontOnPrimary)
    case .danger: return (scheme.alert, scheme.fontOnPrimary)
    }
  }
}

/// Renders a cross-platform ``DazzMobileNode`` tree directly into `SwiftArkUI`
/// native HarmonyOS ArkUI elements fed by `ds`-generated `MobileArkUIColorScheme`
/// `WithTheme` roles with separate page and grouped surfaces.
public func renderDazzMobileToArkUI(_ node: DazzMobileNode) -> any ArkUIElement {
  renderArkUINode(node, context: .default)
}

private func renderArkUINode(
  _ node: DazzMobileNode,
  context: ArkUIRenderContext
) -> any ArkUIElement {
  switch node {
  case .themeScope(let family, let dark, let variant, let iconPack, let children):
    let nextContext = ArkUIRenderContext(
      family: family, dark: dark, variant: variant, iconPack: iconPack)
    let scheme = nextContext.scheme
    let surfaces = nextContext.surfaces
    return Theme(
      darkMode: dark,
      brand: scheme.brand,
      warning: scheme.warning,
      alert: scheme.alert,
      confirm: scheme.confirm,
      fontPrimary: scheme.fontPrimary,
      fontSecondary: scheme.fontSecondary,
      fontTertiary: scheme.fontTertiary,
      fontEmphasize: scheme.fontEmphasize,
      fontOnPrimary: scheme.fontOnPrimary,
      iconPrimary: scheme.iconPrimary,
      iconSecondary: scheme.iconSecondary,
      iconEmphasize: scheme.iconEmphasize,
      iconOnPrimary: scheme.iconOnPrimary,
      backgroundPrimary: surfaces.page,
      backgroundSecondary: surfaces.secondary,
      backgroundTertiary: surfaces.tertiary,
      compBackgroundPrimary: surfaces.card,
      compBackgroundSecondary: surfaces.componentSecondary,
      compBackgroundTertiary: surfaces.componentTertiary,
      compDivider: surfaces.divider
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: nextContext) })
    }

  case .tabs(let selectedIndex, let onSelect, let tabs):
    let choice = MobilePickerSelection(
      count: tabs.count, selected: selectedIndex, onSelect: onSelect)
    return Tabs(index: choice.index ?? 0, barPosition: .end, onChange: choice.select) {
      ArkUIGroup(
        tabs.map { tab in
          TabContent(
            tabLabel: tab.title,
            tabIcon: {
              renderArkUIIcon(tab.icon, size: 22, tone: nil, description: tab.title, context: context)
            },
            content: {
              ArkUIGroup(tab.content.map { renderArkUINode($0, context: context) })
            }
          )
        }
      )
    }

  case .screen(let title, let showBack, let onBack, let largeTitle, let toastMessage, let toastRevision, let children):
    return Navigation(
      title: title,
      titleMode: largeTitle ? .free : .mini,
      showBack: showBack,
      onBack: onBack,
      toastMessage: toastMessage,
      toastRevision: toastRevision
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .list(let spacing, let scrollKey, let children):
    let (contentNodes, modalNodes) = splitArkUIModals(children)
    let listContext = context.withInsideList(true)
    let listElement = List(
      scrollKey: scrollKey,
      space: spacing,
      modifier: .empty.padding(horizontal: 16, vertical: 12)
    ) {
      ArkUIGroup(contentNodes.map { renderArkUIListChild($0, context: listContext) })
    }
    return wrapArkUIModals(modalNodes, around: listElement, context: context)

  case .section(let header, let footer, let children):
    let (contentNodes, modalNodes) = splitArkUIModals(children)
    if context.insideList {
      var groupChildren = contentNodes.map { renderArkUIListChildItem($0, context: context) }
      if let footer, !footer.isEmpty {
        groupChildren.append(
          ListItem {
            Text(
              footer,
              fontSize: 12,
              fontColor: context.scheme.fontSecondary,
              modifier: .empty.padding(horizontal: 4, vertical: 2)
            )
          }
        )
      }
      let grouped = contentNodes.needsSectionSurface
      let rows = grouped && contentNodes.onlyListRows
      var modifier = ArkUIModifier.empty
      if grouped {
        modifier = modifier.backgroundColor(context.surfaces.card).borderRadius(16)
        if !rows { modifier = modifier.padding(16) }
      }
      return ListItemGroup(header: header, space: rows ? 0 : 8, modifier: modifier) {
        ArkUIGroup(groupChildren)
      }
    }
    let body = Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let header, !header.isEmpty {
        Text(header, fontSize: 14, fontWeight: .medium, fontColor: context.scheme.fontEmphasize)
      }
      ArkUIGroup(contentNodes.map { renderArkUINode($0, context: context) })
      if let footer, !footer.isEmpty {
        Text(footer, fontSize: 12, fontColor: context.scheme.fontSecondary)
      }
    }
    return wrapArkUIModals(modalNodes, around: body, context: context)

  case .listItem(let title, let subtitle, let leadingIcon, let trailingText, let trailingBadge, let onTap):
    var mod = ArkUIModifier.empty
    if let onTap {
      mod = mod.onClick(onTap)
    }
    return ListItem(
      title: title,
      subtitle: subtitle,
      modifier: mod,
      leading: {
        if let leadingIcon {
          renderArkUIIcon(leadingIcon, size: 22, tone: .accent, description: nil, context: context)
        } else {
          EmptyArkUIElement()
        }
      },
      trailing: {
        if let trailingBadge, !trailingBadge.isEmpty {
          Text(trailingBadge, fontColor: context.scheme.fontEmphasize)
        } else if let trailingText, !trailingText.isEmpty {
          Text(trailingText, fontColor: context.scheme.fontSecondary)
        } else if onTap != nil {
          renderArkUIIcon(.chevronRight, size: 18, tone: .neutral, description: nil, context: context)
        } else {
          EmptyArkUIElement()
        }
      }
    )

  case .column(let spacing, let alignment, let children):
    let colContext = context.withInsideColumn(true)
    return Column(
      space: spacing,
      alignItems: mapArkUIAlignment(alignment),
      modifier: .empty.widthPercent(100)
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: colContext) })
    }

  case .row(let spacing, let children):
    return Row(
      space: spacing,
      alignItems: .center,
      modifier: .empty.widthPercent(100)
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .flow(let horizontal, let vertical, let children):
    return Flex(
      wrap: true, mainSpace: horizontal, crossSpace: vertical, modifier: .empty.widthPercent(100)
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .spacer(let width, let height):
    if let height {
      return Blank(min: height, modifier: .empty.height(height))
    }
    if let width {
      return Blank(min: width)
    }
    return Blank()

  case .text(let text, let role, let tone, let maxLines):
    let (fontSize, weight, defaultColor) = mapArkUITextRole(role, scheme: context.scheme)
    return Text(
      text,
      fontSize: fontSize,
      fontWeight: weight,
      fontColor: tone.map { context.toneColor($0) } ?? defaultColor,
      maxLines: maxLines
    )

  case .card(let variant, let selected, let accent, let onTap, let children):
    let cardVariant: CardVariant
    switch variant {
    case .elevated: cardVariant = .elevated
    case .filled: cardVariant = .filled
    case .outlined: cardVariant = .outlined
    }
    return Card(
      variant: cardVariant,
      onClick: onTap,
      modifier: .empty.widthPercent(100).padding(16)
    ) {
      Column(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
        if let accent {
          Row(space: 6, alignItems: .center, modifier: .empty.widthPercent(100).height(18)) {
            Divider(color: context.cardAccent(accent), modifier: .empty.weight(1))
            if selected {
              renderArkUIIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
            }
          }
        } else if selected {
          renderArkUIIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
        }
        ArkUIGroup(children.map { renderArkUINode($0, context: context) })
      }
    }

  case .divider:
    return Divider()

  case .actionMenu(let label, let items, let contextual, let enabled, let onSelect):
    return ActionMenu(label: label, items: items, contextual: contextual, enabled: enabled, onSelect: onSelect)

  case .infoPopover(let label, let message, let enabled):
    return InfoPopover(label: label, message: message, enabled: enabled)

  case .webLink(let label, let url, let share, let enabled):
    return WebLink(label: label, url: url, share: share, enabled: enabled)

  case .stepper(let label, let value, let range, let enabled, let onChange):
    return renderArkUINode(mobileStepperLayout(label, value: value, range: range,
      enabled: enabled, onChange: onChange), context: context)

  case .colorPicker(let label, let color, let enabled, let onChange):
    return renderArkUINode(mobileColorLayout(label, color: color,
      enabled: enabled, onChange: onChange), context: context)

  case .disclosure(let label, let expanded, let enabled, let onChange, let children):
    return renderArkUINode(mobileDisclosureLayout(label, expanded: expanded,
      enabled: enabled, onChange: onChange, children: children), context: context)

  case .button(let label, let role, let enabled, let onTap):
    switch role {
    case .filled:
      return Button(label, buttonStyle: .emphasized, enabled: enabled, onClick: onTap)
    case .tonal:
      return Button(label, buttonStyle: .normal, enabled: enabled, onClick: onTap)
    case .outlined:
      return Button(label, buttonStyle: .normal, enabled: enabled, onClick: onTap)
    case .plain:
      return Button(label, buttonStyle: .textual, enabled: enabled, onClick: onTap)
    case .destructive:
      return Button(
        label,
        buttonStyle: .emphasized,
        enabled: enabled,
        modifier: .empty.backgroundColor(context.scheme.alert),
        onClick: onTap
      )
    }

  case .toggleSwitch(let label, let isOn, let enabled, let onChange):
    return Row(
      space: 12,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(vertical: 4)
    ) {
      Text(label, modifier: .empty.weight(1))
      Toggle(isOn: isOn, type: .switch, enabled: enabled, onChange: onChange)
    }

  case .checkbox(let label, let isChecked, let enabled, let onChange):
    return Row(
      space: 10,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(vertical: 4)
    ) {
      Checkbox(selected: isChecked, enabled: enabled, onChange: onChange)
      Text(label, modifier: .empty.weight(1))
    }

  case .slider(let label, let value, let minVal, let maxVal, let steps, let enabled, let onChange):
    let scale = MobileSliderScale(value: value, min: minVal, max: maxVal, steps: steps,
      enabled: enabled, onChange: onChange)
    return Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let label {
        Text(label)
      }
      Slider(
        value: scale.value,
        min: scale.lower,
        max: scale.upper,
        step: scale.step,
        enabled: scale.enabled,
        modifier: .empty.widthPercent(100),
        onChange: scale.change
      )
    }

  case .textEditor(let label, let value, let enabled, let focus, let onChange):
    return Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      Text(label)
      TextArea(
        text: value, enabled: enabled, maxLines: 6, onFocusChange: focus,
        modifier: .empty.widthPercent(100).height(120),
        onChange: { if enabled { onChange($0) } }
      )
    }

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
    return Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let label {
        Text(label, fontSize: 13, fontWeight: .medium, fontColor: context.scheme.fontSecondary)
      }
      TextInput(
        text: value,
        placeholder: placeholder.isEmpty ? nil : placeholder,
        errorText: errorText,
        supportingText: supportingText,
        isSecure: isSecure,
        enabled: enabled,
        enterKeyType: mapArkUIEnterKeyType(submitAction),
        onChange: { if enabled { onChange($0) } },
        modifier: .empty.widthPercent(100),
        onSubmit: enabled ? onSubmit.map { handler in { _ in handler() } } : nil
      )
    }

  case .searchField(let query, let placeholder, let enabled, let onQueryChange, let onSubmit):
    return Search(
      value: query,
      placeholder: placeholder,
      enabled: enabled,
      onChange: { if enabled { onQueryChange($0) } },
      modifier: .empty.widthPercent(100),
      onSubmit: enabled ? onSubmit : nil
    )

  case .segmented(let options, let selectedIndex, let onSelect):
    let choice = MobilePickerSelection(
      count: options.count, selected: selectedIndex, onSelect: onSelect)
    return SegmentButton(
      options: options,
      selectedIndex: choice.index ?? 0,
      modifier: .empty.widthPercent(100),
      onSelect: choice.select
    )

  case .chip(let label, let selected, let enabled, _, let onTap):
    return Chip(label: label, activated: selected, enabled: enabled, onClick: onTap)

  case .badge(let text, let tone, let containerColor, let contentColor):
    let defaults = context.badgeColors(for: tone)
    return Text(
      text,
      fontSize: 12,
      fontWeight: .medium,
      fontColor: contentColor ?? defaults.content,
      modifier: .empty
        .backgroundColor(containerColor ?? defaults.container)
        .borderRadius(999)
        .padding(horizontal: 10, vertical: 4)
    )

  case .progress(let value, let total, let label, let style, let tone):
    let tint = context.toneColor(tone)
    let indicator: any ArkUIElement
    if let value {
      indicator = Progress(
        value: value,
        total: total > 0 ? total : 100.0,
        type: style == .circular ? .ring : .linear,
        color: tint,
        modifier: style == .linear ? .empty.widthPercent(100) : .empty.height(36)
      )
    } else {
      indicator = LoadingProgress(
        color: tint,
        enableLoading: true,
        modifier: .empty.height(36)
      )
    }
    guard let label, !label.isEmpty else {
      return indicator
    }
    if value == nil || style == .circular {
      return Row(space: 10, alignItems: .center, modifier: .empty.widthPercent(100)) {
        indicator
        Text(label, fontSize: 14, fontColor: context.scheme.fontSecondary)
      }
    }
    return Column(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
      Text(label, fontSize: 14, fontColor: context.scheme.fontSecondary)
      indicator
    }

  case .radioGroup(let label, let options, let selectedIndex, let enabled, let onSelect):
    let choice = MobilePickerSelection(
      count: options.count, selected: selectedIndex, enabled: enabled, onSelect: onSelect)
    let groupName = label ?? options.joined(separator: "_")
    var rows: [any ArkUIElement] = []
    if let label, !label.isEmpty {
      rows.append(
        Text(label, fontSize: 13, fontWeight: .medium, fontColor: context.scheme.fontSecondary)
      )
    }
    for (idx, option) in options.enumerated() {
      rows.append(
        Row(
          space: 10,
          alignItems: .center,
          modifier: .empty.widthPercent(100).padding(vertical: 4)
        ) {
          Radio(
            checked: idx == choice.index,
            value: option,
            group: groupName,
            enabled: enabled,
            onChange: { isChecked in
              if isChecked {
                choice.select(idx)
              }
            }
          )
          Text(option, modifier: .empty.weight(1))
        }
      )
    }
    return Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      ArkUIGroup(rows)
    }

  case .select(let label, let options, let selectedIndex, let enabled, _, _, let onSelect):
    let choice = MobilePickerSelection(
      count: options.count, selected: selectedIndex, enabled: enabled, onSelect: onSelect)
    let safeIndex = choice.index ?? 0
    return Column(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if !label.isEmpty {
        Text(label, fontSize: 13, fontWeight: .medium, fontColor: context.scheme.fontSecondary)
      }
      Select(
        options: options,
        selectedIndex: safeIndex,
        placeholder: label.isEmpty ? nil : label,
        enabled: enabled && !options.isEmpty,
        modifier: .empty.widthPercent(100),
        onSelect: choice.select
      )
    }

  case .datePicker(let label, let isoDate, let compact, let enabled, let onChange):
    let summary = label.isEmpty ? isoDate : "\(label): \(isoDate)"
    return Column(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if !compact && !label.isEmpty {
        Text(
          summary,
          fontSize: 14,
          fontWeight: .medium,
          fontColor: context.scheme.fontSecondary
        )
      }
      DatePicker(
        dialogLabel: compact ? summary : nil,
        epochSeconds: DazzMobileDateCodec.epochSeconds(fromISODate: isoDate),
        enabled: enabled,
        modifier: .empty.widthPercent(100),
        onDateSelected: { epochSeconds in
          let next = DazzMobileDateCodec.isoDate(fromEpochSeconds: epochSeconds)
          if enabled && next != isoDate { onChange(next) }
        }
      )
    }

  case .pullToRefresh(let isRefreshing, let onRefresh, let children):
    return Refresh(isRefreshing: isRefreshing, onRefresh: onRefresh) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .swipeRow(let startLabel, let endLabel, let onStart, let onEnd, let children):
    return SwipeRow(
      startLabel: startLabel,
      endLabel: endLabel,
      startColor: context.scheme.brand,
      endColor: context.scheme.alert,
      onStartAction: onStart,
      onEndAction: onEnd
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .grid(let columns, let spacing, let children):
    let cols = max(1, columns)
    if !context.insideList {
      return Grid(
        columns: cols,
        columnsGap: spacing,
        rowsGap: spacing,
        modifier: context.insideColumn ? .empty.widthPercent(100).weight(1) : .empty.widthPercent(100)
      ) {
        ArkUIGroup(
          children.map { child in
            renderArkUINode(child, context: context.withInsideColumn(false))
          }
        )
      }
    }
    return renderNonLazyArkUIGrid(columns: cols, spacing: spacing, children: children, context: context)

  case .adaptiveGrid(let minColumnWidth, let spacing, let children):
    let minWidth = max(44.0, minColumnWidth)
    let fallbackCols = max(1, Int(360.0 / minWidth))
    if !context.insideList {
      let mod = (context.insideColumn ? ArkUIModifier.empty.widthPercent(100).weight(1) : ArkUIModifier.empty.widthPercent(100))
        .padding(horizontal: 16, vertical: 8)
      return Grid(
        columns: fallbackCols,
        columnsGap: spacing,
        rowsGap: spacing,
        minColumnWidth: minWidth,
        modifier: mod
      ) {
        ArkUIGroup(
          children.map { child in
            renderArkUINode(child, context: context.withInsideColumn(false))
          }
        )
      }
    }
    return renderNonLazyArkUIGrid(columns: fallbackCols, spacing: spacing, children: children, context: context)

  case .sheet(let isPresented, let presentationToken, let title, let detent, let onDismiss, let children):
    return Sheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      detent: detent == .large ? .large : .medium,
      title: title,
      onDismiss: onDismiss,
      sheetContent: {
        Column(space: 12, alignItems: .start, modifier: .empty.widthPercent(100)) {
          ArkUIGroup(children.map { renderArkUINode($0, context: context.withInsideList(false)) })
        }
      }
    )

  case .alert(
    let isPresented,
    let presentationToken,
    let title,
    let message,
    let confirmLabel,
    let dismissLabel,
    let isDestructive,
    let onConfirm,
    let onDismiss
  ):
    return AlertDialog(
      isPresented: isPresented,
      presentationToken: presentationToken,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      dismissLabel: dismissLabel,
      isDestructive: isDestructive,
      onConfirm: onConfirm,
      onDismiss: onDismiss
    )

  case .actionSheet(
    let isPresented,
    let presentationToken,
    let title,
    let message,
    let items,
    _,
    let cancelLabel,
    let onSelect,
    let onDismiss
  ):
    return ActionSheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      title: title ?? "Choose Action",
      message: message,
      items: items,
      cancelLabel: cancelLabel,
      onSelect: onSelect,
      onDismiss: onDismiss
    )

  case .icon(let name, let size, let tone, let description):
    return renderArkUIIcon(name, size: size, tone: tone, description: description, context: context)

  case .group(let children):
    return ArkUIGroup(children.map { renderArkUINode($0, context: context) })
  }
}

private func renderArkUIListChild(
  _ node: DazzMobileNode,
  context: ArkUIRenderContext
) -> any ArkUIElement {
  switch node {
  case .section:
    return renderArkUINode(node, context: context)
  case .listItem, .swipeRow:
    return renderArkUINode(node, context: context)
  default:
    return ListItem {
      renderArkUINode(node, context: context)
    }
  }
}

private func renderArkUIListChildItem(
  _ node: DazzMobileNode,
  context: ArkUIRenderContext
) -> any ArkUIElement {
  renderArkUINode(node, context: context)
}

private func wrapArkUIModals(
  _ modals: [DazzMobileNode],
  around base: any ArkUIElement,
  context: ArkUIRenderContext
) -> any ArkUIElement {
  guard !modals.isEmpty else { return base }
  var wrapped: any ArkUIElement = base
  var dialogSiblings: [any ArkUIElement] = []
  for modal in modals {
    switch modal {
    case .sheet(let isPresented, let presentationToken, let title, let detent, let onDismiss, let children):
      let currentWrapped = wrapped
      wrapped = Sheet(
        isPresented: isPresented,
        presentationToken: presentationToken,
        detent: detent == .large ? .large : .medium,
        title: title,
        onDismiss: onDismiss,
        sheetContent: {
          Column(space: 12, alignItems: .start, modifier: .empty.widthPercent(100)) {
            ArkUIGroup(children.map { renderArkUINode($0, context: context.withInsideList(false)) })
          }
        },
        content: {
          currentWrapped
        }
      )
    default:
      dialogSiblings.append(renderArkUINode(modal, context: context.withInsideList(false)))
    }
  }
  if dialogSiblings.isEmpty {
    return wrapped
  }
  return Stack(alignContent: .topStart, modifier: .empty.widthPercent(100)) {
    wrapped
    ArkUIGroup(dialogSiblings)
  }
}

private func renderArkUIIcon(
  _ name: DazzMobileIconName,
  size: Double,
  tone: DazzMobileTone?,
  description: String?,
  context: ArkUIRenderContext
) -> VectorIcon {
  let glyph = DazzMobileVectorGlyph.resolve(name, pack: context.iconPack)
  let explicitColor = tone.map { context.toneColor($0) }
  if glyph.isStroked {
    let scaledStroke = glyph.viewBox > 0 ? max(glyph.strokeWidth * (size / glyph.viewBox), 1.5) : 2.0
    return VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: nil,
      fillCurrentContent: false,
      strokeColor: explicitColor,
      strokeCurrentContent: explicitColor == nil,
      strokeWidth: scaledStroke,
      contentDescription: description
    )
  } else {
    return VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: explicitColor,
      fillCurrentContent: explicitColor == nil,
      strokeColor: nil,
      strokeCurrentContent: false,
      strokeWidth: 0,
      contentDescription: description
    )
  }
}

private func splitArkUIModals(_ nodes: [DazzMobileNode]) -> ([DazzMobileNode], [DazzMobileNode]) {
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

private func renderNonLazyArkUIGrid(
  columns: Int,
  spacing: Double,
  children: [DazzMobileNode],
  context: ArkUIRenderContext
) -> any ArkUIElement {
  var rows: [any ArkUIElement] = []
  var idx = 0
  while idx < children.count {
    let end = min(idx + columns, children.count)
    var rowCells: [any ArkUIElement] = []
    for cellIndex in idx..<end {
      let cell = children[cellIndex]
      rowCells.append(
        Column(alignItems: .start, modifier: .empty.weight(1)) {
          renderArkUINode(cell, context: context)
        }
      )
    }
    if end - idx < columns {
      for _ in 0..<(columns - (end - idx)) {
        rowCells.append(Blank(modifier: .empty.weight(1)))
      }
    }
    rows.append(
      Row(space: spacing, alignItems: .top, modifier: .empty.widthPercent(100)) {
        ArkUIGroup(rowCells)
      }
    )
    idx = end
  }
  return Column(space: spacing, alignItems: .start, modifier: .empty.widthPercent(100)) {
    ArkUIGroup(rows)
  }
}

private func mapArkUIEnterKeyType(_ action: DazzMobileSubmitAction) -> EnterKeyType {
  switch action {
  case .done: return .done
  case .next: return .next
  case .search: return .search
  case .send: return .send
  }
}

private func mapArkUIAlignment(_ alignment: DazzMobileAlignment) -> HorizontalAlign {
  switch alignment {
  case .leading: return .start
  case .center: return .center
  case .trailing: return .end
  }
}

private func mapArkUITextRole(
  _ role: DazzMobileTextRole,
  scheme: MobileArkUIColorScheme
) -> (Double, FontWeight, UInt32?) {
  switch role {
  case .title: return (22, .bold, scheme.fontPrimary)
  case .headline: return (16, .medium, scheme.fontPrimary)
  case .body: return (15, .normal, scheme.fontPrimary)
  case .subheadline: return (14, .normal, scheme.fontSecondary)
  case .caption: return (12, .normal, scheme.fontTertiary)
  }
}
#endif

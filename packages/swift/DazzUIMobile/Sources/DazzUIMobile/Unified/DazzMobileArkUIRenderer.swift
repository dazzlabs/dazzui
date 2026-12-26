#if canImport(SwiftArkUI)
import SwiftArkUI

private struct ArkUIRenderContext {
  let family: ThemeFamily
  let dark: Bool
  let variant: ThemeVariant
  let iconPack: DazzMobileIconPack
  let scheme: MobileArkUIColorScheme
  let insideList: Bool
  let insideColumn: Bool

  static var `default`: ArkUIRenderContext {
    let scheme = ThemeFamily.lime.arkUIColorScheme(isDark: false, variant: .tinted)
    return ArkUIRenderContext(
      family: .lime,
      dark: false,
      variant: .tinted,
      iconPack: .phosphor,
      scheme: scheme,
      insideList: false,
      insideColumn: false
    )
  }

  func withInsideList(_ inside: Bool) -> ArkUIRenderContext {
    ArkUIRenderContext(
      family: family,
      dark: dark,
      variant: variant,
      iconPack: iconPack,
      scheme: scheme,
      insideList: inside,
      insideColumn: insideColumn
    )
  }

  func withInsideColumn(_ inside: Bool) -> ArkUIRenderContext {
    ArkUIRenderContext(
      family: family,
      dark: dark,
      variant: variant,
      iconPack: iconPack,
      scheme: scheme,
      insideList: insideList,
      insideColumn: inside
    )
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
    case .neutral: return (scheme.compBackgroundSecondary, scheme.fontPrimary)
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
/// `WithTheme` tokens (zero color guessing).
public func renderDazzMobileToArkUI(_ node: DazzMobileNode) -> any ArkUIElement {
  renderArkUINode(node, context: .default)
}

private func renderArkUINode(
  _ node: DazzMobileNode,
  context: ArkUIRenderContext
) -> any ArkUIElement {
  switch node {
  case .themeScope(let family, let dark, let variant, let iconPack, let children):
    let scheme = family.arkUIColorScheme(isDark: dark, variant: variant)
    let nextContext = ArkUIRenderContext(
      family: family,
      dark: dark,
      variant: variant,
      iconPack: iconPack,
      scheme: scheme,
      insideList: false,
      insideColumn: false
    )
    return ArkTheme(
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
      backgroundPrimary: scheme.backgroundPrimary,
      backgroundSecondary: scheme.backgroundSecondary,
      backgroundTertiary: scheme.backgroundTertiary,
      compBackgroundPrimary: scheme.compBackgroundPrimary,
      compBackgroundSecondary: scheme.compBackgroundSecondary,
      compBackgroundTertiary: scheme.compBackgroundTertiary,
      compDivider: scheme.compDivider
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: nextContext) })
    }

  case .tabs(let selectedIndex, let onSelect, let tabs):
    return ArkTabs(index: selectedIndex, barPosition: .end, onChange: onSelect) {
      ArkUIGroup(
        tabs.map { tab in
          ArkTabContent(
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
    return ArkNavigation(
      title: title,
      titleMode: largeTitle ? .free : .mini,
      showBack: showBack,
      onBack: onBack,
      toastMessage: toastMessage,
      toastRevision: toastRevision
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .list(let spacing, let children):
    let (contentNodes, modalNodes) = splitArkUIModals(children)
    let listContext = context.withInsideList(true)
    let listElement = ArkList(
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
          ArkListItem {
            ArkText(
              footer,
              fontSize: 12,
              fontColor: context.scheme.fontSecondary,
              modifier: .empty.padding(horizontal: 4, vertical: 2)
            )
          }
        )
      }
      return ArkListItemGroup(header: header, space: 8) {
        ArkUIGroup(groupChildren)
      }
    }
    let body = ArkColumn(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let header, !header.isEmpty {
        ArkText(header, fontSize: 14, fontWeight: .medium, fontColor: context.scheme.fontEmphasize)
      }
      ArkUIGroup(contentNodes.map { renderArkUINode($0, context: context) })
      if let footer, !footer.isEmpty {
        ArkText(footer, fontSize: 12, fontColor: context.scheme.fontSecondary)
      }
    }
    return wrapArkUIModals(modalNodes, around: body, context: context)

  case .listItem(let title, let subtitle, let leadingIcon, let trailingText, let trailingBadge, let onTap):
    var mod = ArkUIModifier.empty
    if let onTap {
      mod = mod.onClick(onTap)
    }
    return ArkListItem(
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
          ArkText(
            trailingBadge,
            fontSize: 12,
            fontWeight: .medium,
            fontColor: context.scheme.fontOnPrimary,
            modifier: .empty
              .backgroundColor(context.scheme.brand)
              .borderRadius(999)
              .padding(horizontal: 10, vertical: 4)
          )
        } else if let trailingText, !trailingText.isEmpty {
          ArkText(trailingText, fontSize: 13, fontColor: context.scheme.fontSecondary)
        } else {
          EmptyArkUIElement()
        }
      }
    )

  case .column(let spacing, let alignment, let children):
    let colContext = context.withInsideColumn(true)
    return ArkColumn(
      space: spacing,
      alignItems: mapArkUIAlignment(alignment),
      modifier: .empty.widthPercent(100)
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: colContext) })
    }

  case .row(let spacing, let children):
    return ArkRow(
      space: spacing,
      alignItems: .center,
      modifier: .empty.widthPercent(100)
    ) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .spacer(let width, let height):
    if let height {
      return ArkBlank(min: height, modifier: .empty.height(height))
    }
    if let width {
      return ArkBlank(min: width)
    }
    return ArkBlank()

  case .text(let text, let role, let tone, let maxLines):
    let (fontSize, weight, defaultColor) = mapArkUITextRole(role, scheme: context.scheme)
    return ArkText(
      text,
      fontSize: fontSize,
      fontWeight: weight,
      fontColor: tone.map { context.toneColor($0) } ?? defaultColor,
      maxLines: maxLines
    )

  case .card(let variant, let selected, let accentColor, let onTap, let children):
    let cardVariant: ArkCardVariant
    switch variant {
    case .elevated: cardVariant = .elevated
    case .filled: cardVariant = .filled
    case .outlined: cardVariant = .outlined
    }
    var mod = ArkUIModifier.empty.widthPercent(100).padding(14)
    if selected {
      mod = mod
        .border(width: 2, color: accentColor ?? context.scheme.brand)
        .borderRadius(14)
    } else if variant == .outlined {
      mod = mod
        .border(width: 1, color: context.scheme.compDivider)
        .borderRadius(14)
    } else {
      mod = mod.borderRadius(14)
    }
    return ArkCard(
      variant: cardVariant,
      cornerRadius: 14,
      onClick: onTap,
      modifier: mod
    ) {
      ArkColumn(space: 8, alignItems: .start, modifier: .empty.widthPercent(100)) {
        if let accentColor {
          ArkRow(modifier: .empty.widthPercent(100).height(4).backgroundColor(accentColor).borderRadius(2)) {
            EmptyArkUIElement()
          }
        }
        ArkUIGroup(children.map { renderArkUINode($0, context: context) })
      }
    }

  case .divider:
    return ArkDivider(vertical: false, strokeWidth: 1, color: context.scheme.compDivider)

  case .button(let label, let role, let enabled, let onTap):
    switch role {
    case .filled:
      return ArkButton(label, type: .capsule, buttonStyle: .emphasized, enabled: enabled, onClick: onTap)
    case .tonal:
      return ArkButton(label, type: .capsule, buttonStyle: .normal, enabled: enabled, onClick: onTap)
    case .outlined:
      return ArkButton(
        label,
        type: .capsule,
        buttonStyle: .normal,
        enabled: enabled,
        modifier: .empty.border(width: 1, color: context.scheme.compDivider),
        onClick: onTap
      )
    case .plain:
      return ArkButton(label, type: .capsule, buttonStyle: .textual, enabled: enabled, onClick: onTap)
    case .destructive:
      return ArkButton(
        label,
        type: .capsule,
        buttonStyle: .emphasized,
        enabled: enabled,
        modifier: .empty.backgroundColor(context.scheme.alert),
        onClick: onTap
      )
    }

  case .toggleSwitch(let label, let isOn, let enabled, let onChange):
    return ArkRow(
      space: 12,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(vertical: 4)
    ) {
      ArkText(label, fontSize: 15, modifier: .empty.weight(1))
      ArkToggle(isOn: isOn, type: .switch, enabled: enabled, onChange: onChange)
    }

  case .checkbox(let label, let isChecked, let enabled, let onChange):
    return ArkRow(
      space: 10,
      alignItems: .center,
      modifier: .empty.widthPercent(100).padding(vertical: 4)
    ) {
      ArkCheckbox(selected: isChecked, enabled: enabled, onChange: onChange)
      ArkText(label, fontSize: 15, modifier: .empty.weight(1))
    }

  case .slider(let label, let value, let minVal, let maxVal, let steps, let enabled, let onChange):
    let span = max(maxVal - minVal, 0.01)
    let stepValue = steps > 0 ? span / Double(steps) : max(span / 100.0, 0.01)
    return ArkColumn(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let label {
        ArkText(label, fontSize: 14, fontWeight: .medium)
      }
      ArkSlider(
        value: value,
        min: minVal,
        max: maxVal,
        step: stepValue,
        enabled: enabled,
        modifier: .empty.widthPercent(100),
        onChange: onChange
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
    return ArkColumn(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if let label {
        ArkText(label, fontSize: 13, fontWeight: .medium, fontColor: context.scheme.fontSecondary)
      }
      ArkTextInput(
        text: value,
        placeholder: placeholder.isEmpty ? nil : placeholder,
        errorText: errorText,
        supportingText: supportingText,
        isSecure: isSecure,
        enabled: enabled,
        enterKeyType: mapArkUIEnterKeyType(submitAction),
        onChange: onChange,
        modifier: .empty.widthPercent(100),
        onSubmit: onSubmit.map { handler in { _ in handler() } }
      )
    }

  case .searchField(let query, let placeholder, let enabled, let onQueryChange, let onSubmit):
    return ArkSearch(
      value: query,
      placeholder: placeholder,
      enabled: enabled,
      onChange: onQueryChange,
      modifier: .empty.widthPercent(100),
      onSubmit: onSubmit
    )

  case .segmented(let options, let selectedIndex, let onSelect):
    return ArkSegmentButton(
      options: options,
      selectedIndex: selectedIndex,
      modifier: .empty.widthPercent(100),
      onSelect: onSelect
    )

  case .chip(let label, let selected, let enabled, _, let onTap):
    return ArkChip(label: label, activated: selected, enabled: enabled, onClick: onTap)

  case .badge(let text, let tone, let containerColor, let contentColor):
    let defaults = context.badgeColors(for: tone)
    return ArkText(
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
      indicator = ArkProgress(
        value: value,
        total: total > 0 ? total : 100.0,
        type: style == .circular ? .ring : .linear,
        color: tint,
        modifier: style == .linear ? .empty.widthPercent(100) : .empty.height(36)
      )
    } else {
      indicator = ArkLoadingProgress(
        color: tint,
        enableLoading: true,
        modifier: .empty.height(36)
      )
    }
    guard let label, !label.isEmpty else {
      return indicator
    }
    if value == nil || style == .circular {
      return ArkRow(space: 10, alignItems: .center, modifier: .empty.widthPercent(100)) {
        indicator
        ArkText(label, fontSize: 14, fontColor: context.scheme.fontSecondary)
      }
    }
    return ArkColumn(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
      ArkText(label, fontSize: 14, fontColor: context.scheme.fontSecondary)
      indicator
    }

  case .radioGroup(let label, let options, let selectedIndex, let enabled, let onSelect):
    let groupName = label ?? options.joined(separator: "_")
    var rows: [any ArkUIElement] = []
    if let label, !label.isEmpty {
      rows.append(
        ArkText(label, fontSize: 13, fontWeight: .medium, fontColor: context.scheme.fontSecondary)
      )
    }
    for (idx, option) in options.enumerated() {
      rows.append(
        ArkRow(
          space: 10,
          alignItems: .center,
          modifier: .empty.widthPercent(100).padding(vertical: 4)
        ) {
          ArkRadio(
            checked: idx == selectedIndex,
            value: option,
            group: groupName,
            enabled: enabled,
            onChange: { isChecked in
              if isChecked {
                onSelect(idx)
              }
            }
          )
          ArkText(option, fontSize: 15, modifier: .empty.weight(1))
        }
      )
    }
    return ArkColumn(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      ArkUIGroup(rows)
    }

  case .select(let label, let options, let selectedIndex, let enabled, _, _, let onSelect):
    let safeIndex = options.isEmpty ? 0 : min(max(selectedIndex, 0), options.count - 1)
    return ArkColumn(space: 4, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if !label.isEmpty {
        ArkText(label, fontSize: 13, fontWeight: .medium, fontColor: context.scheme.fontSecondary)
      }
      ArkSelect(
        options: options,
        selectedIndex: safeIndex,
        placeholder: label.isEmpty ? nil : label,
        enabled: enabled,
        modifier: .empty.widthPercent(100),
        onSelect: onSelect
      )
    }

  case .datePicker(let label, let isoDate, _, let onChange):
    return ArkColumn(space: 6, alignItems: .start, modifier: .empty.widthPercent(100)) {
      if !label.isEmpty {
        ArkText(
          "\(label): \(isoDate)",
          fontSize: 14,
          fontWeight: .medium,
          fontColor: context.scheme.fontSecondary
        )
      }
      ArkDatePicker(
        epochSeconds: DazzMobileDateCodec.epochSeconds(fromISODate: isoDate),
        modifier: .empty.widthPercent(100),
        onDateSelected: { epochSeconds in
          onChange(DazzMobileDateCodec.isoDate(fromEpochSeconds: epochSeconds))
        }
      )
    }

  case .pullToRefresh(let isRefreshing, let onRefresh, let children):
    return ArkRefresh(isRefreshing: isRefreshing, onRefresh: onRefresh) {
      ArkUIGroup(children.map { renderArkUINode($0, context: context) })
    }

  case .swipeRow(let startLabel, let endLabel, let onStart, let onEnd, let children):
    return ArkSwipeRow(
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
      return ArkGrid(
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
      return ArkGrid(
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
    return ArkSheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      detent: detent == .large ? .large : .medium,
      title: title,
      onDismiss: onDismiss,
      sheetContent: {
        ArkColumn(space: 12, alignItems: .start, modifier: .empty.widthPercent(100)) {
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
    return ArkAlertDialog(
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
    return ArkActionSheet(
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
    return ArkListItem {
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
      wrapped = ArkSheet(
        isPresented: isPresented,
        presentationToken: presentationToken,
        detent: detent == .large ? .large : .medium,
        title: title,
        onDismiss: onDismiss,
        sheetContent: {
          ArkColumn(space: 12, alignItems: .start, modifier: .empty.widthPercent(100)) {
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
  return ArkStack(alignContent: .topStart, modifier: .empty.widthPercent(100)) {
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
) -> ArkVectorIcon {
  let glyph = DazzMobileVectorGlyph.resolve(name, pack: context.iconPack)
  let explicitColor = tone.map { context.toneColor($0) }
  if glyph.isStroked {
    let scaledStroke = glyph.viewBox > 0 ? max(glyph.strokeWidth * (size / glyph.viewBox), 1.5) : 2.0
    return ArkVectorIcon(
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
    return ArkVectorIcon(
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
        ArkColumn(alignItems: .start, modifier: .empty.weight(1)) {
          renderArkUINode(cell, context: context)
        }
      )
    }
    if end - idx < columns {
      for _ in 0..<(columns - (end - idx)) {
        rowCells.append(ArkBlank(modifier: .empty.weight(1)))
      }
    }
    rows.append(
      ArkRow(space: spacing, alignItems: .top, modifier: .empty.widthPercent(100)) {
        ArkUIGroup(rowCells)
      }
    )
    idx = end
  }
  return ArkColumn(space: spacing, alignItems: .start, modifier: .empty.widthPercent(100)) {
    ArkUIGroup(rows)
  }
}

private func mapArkUIEnterKeyType(_ action: DazzMobileSubmitAction) -> ArkEnterKeyType {
  switch action {
  case .done: return .done
  case .next: return .next
  case .search: return .search
  case .send: return .send
  }
}

private func mapArkUIAlignment(_ alignment: DazzMobileAlignment) -> ArkHorizontalAlign {
  switch alignment {
  case .leading: return .start
  case .center: return .center
  case .trailing: return .end
  }
}

private func mapArkUITextRole(
  _ role: DazzMobileTextRole,
  scheme: MobileArkUIColorScheme
) -> (Double, ArkFontWeight, UInt32?) {
  switch role {
  case .title: return (22, .bold, scheme.fontPrimary)
  case .headline: return (16, .medium, scheme.fontPrimary)
  case .body: return (15, .normal, scheme.fontPrimary)
  case .subheadline: return (14, .normal, scheme.fontSecondary)
  case .caption: return (12, .normal, scheme.fontTertiary)
  }
}
#endif

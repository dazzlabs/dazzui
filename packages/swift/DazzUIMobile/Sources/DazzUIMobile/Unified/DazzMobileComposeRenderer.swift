#if canImport(SwiftCompose)
import SwiftCompose

private struct ComposeRenderContext {
  let family: ThemeFamily
  let dark: Bool
  let variant: ThemeVariant
  let iconPack: DazzMobileIconPack
  let scheme: MobileMaterialColorScheme
  let insideScrollable: Bool
  let insideColumn: Bool

  static var `default`: ComposeRenderContext {
    let scheme = ThemeFamily.lime.materialColorScheme(isDark: false, variant: .tinted)
    return ComposeRenderContext(
      family: .lime,
      dark: false,
      variant: .tinted,
      iconPack: .phosphor,
      scheme: scheme,
      insideScrollable: false,
      insideColumn: false
    )
  }

  func withScrollable(_ scrollable: Bool) -> ComposeRenderContext {
    ComposeRenderContext(
      family: family,
      dark: dark,
      variant: variant,
      iconPack: iconPack,
      scheme: scheme,
      insideScrollable: scrollable,
      insideColumn: insideColumn
    )
  }

  func withColumn(_ inColumn: Bool) -> ComposeRenderContext {
    ComposeRenderContext(
      family: family,
      dark: dark,
      variant: variant,
      iconPack: iconPack,
      scheme: scheme,
      insideScrollable: insideScrollable,
      insideColumn: inColumn
    )
  }

  func toneColor(_ tone: DazzMobileTone) -> UInt32 {
    switch tone {
    case .neutral: return scheme.onSurfaceVariant
    case .accent: return scheme.primary
    case .info: return scheme.tertiary
    case .success: return scheme.primary
    case .warning: return scheme.tertiary
    case .danger: return scheme.error
    }
  }

  func badgeColors(for tone: DazzMobileTone) -> (container: UInt32, content: UInt32) {
    switch tone {
    case .neutral: return (scheme.secondaryContainer, scheme.onSecondaryContainer)
    case .accent: return (scheme.primary, scheme.onPrimary)
    case .info: return (scheme.tertiaryContainer, scheme.onTertiaryContainer)
    case .success: return (scheme.primaryContainer, scheme.onPrimaryContainer)
    case .warning: return (scheme.tertiary, scheme.onTertiary)
    case .danger: return (scheme.error, scheme.onError)
    }
  }
}

/// Renders a cross-platform ``DazzMobileNode`` tree directly into `SwiftCompose`
/// native Jetpack Compose Material 3 elements fed by `ds`-generated
/// `MobileMaterialColorScheme` tokens (zero color guessing).
public func renderDazzMobileToCompose(_ node: DazzMobileNode) -> any ComposeElement {
  renderComposeNode(node, context: .default)
}

private func renderComposeNode(
  _ node: DazzMobileNode,
  context: ComposeRenderContext
) -> any ComposeElement {
  switch node {
  case .themeScope(let family, let dark, let variant, let iconPack, let children):
    let scheme = family.materialColorScheme(isDark: dark, variant: variant)
    let nextContext = ComposeRenderContext(
      family: family,
      dark: dark,
      variant: variant,
      iconPack: iconPack,
      scheme: scheme,
      insideScrollable: false,
      insideColumn: false
    )
    return M3Theme(
      darkTheme: dark,
      primary: scheme.primary,
      onPrimary: scheme.onPrimary,
      primaryContainer: scheme.primaryContainer,
      onPrimaryContainer: scheme.onPrimaryContainer,
      secondary: scheme.secondary,
      onSecondary: scheme.onSecondary,
      secondaryContainer: scheme.secondaryContainer,
      onSecondaryContainer: scheme.onSecondaryContainer,
      tertiary: scheme.tertiary,
      onTertiary: scheme.onTertiary,
      tertiaryContainer: scheme.tertiaryContainer,
      onTertiaryContainer: scheme.onTertiaryContainer,
      error: scheme.error,
      onError: scheme.onError,
      errorContainer: scheme.errorContainer,
      onErrorContainer: scheme.onErrorContainer,
      background: scheme.background,
      onBackground: scheme.onBackground,
      surface: scheme.surface,
      onSurface: scheme.onSurface,
      surfaceVariant: scheme.surfaceVariant,
      onSurfaceVariant: scheme.onSurfaceVariant,
      surfaceContainerLowest: scheme.surfaceContainerLowest,
      surfaceContainerLow: scheme.surfaceContainerLow,
      surfaceContainer: scheme.surfaceContainer,
      surfaceContainerHigh: scheme.surfaceContainerHigh,
      surfaceContainerHighest: scheme.surfaceContainerHighest,
      outline: scheme.outline,
      outlineVariant: scheme.outlineVariant,
      modifier: .empty.fillMaxSize()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: nextContext) })
    }

  case .tabs(let selectedIndex, let onSelect, let tabs):
    let clampedIndex = tabs.isEmpty ? 0 : min(max(selectedIndex, 0), tabs.count - 1)
    let activeTab = tabs.isEmpty ? nil : tabs[clampedIndex]
    let topTitle: String
    let showBack: Bool
    let onBack: (() -> Void)?
    let largeTitle: Bool
    let toastMessage: String?
    let toastRevision: Int
    let bodyNodes: [DazzMobileNode]
    if let tab = activeTab {
      if tab.content.count == 1,
        case .screen(
          let title,
          let screenShowBack,
          let screenOnBack,
          let screenLargeTitle,
          let screenToastMessage,
          let screenToastRevision,
          let screenChildren
        ) = tab.content[0]
      {
        topTitle = title
        showBack = screenShowBack
        onBack = screenOnBack
        largeTitle = screenLargeTitle
        toastMessage = screenToastMessage
        toastRevision = screenToastRevision
        bodyNodes = screenChildren
      } else {
        topTitle = tab.title
        showBack = false
        onBack = nil
        largeTitle = true
        toastMessage = nil
        toastRevision = 0
        bodyNodes = tab.content
      }
    } else {
      topTitle = ""
      showBack = false
      onBack = nil
      largeTitle = true
      toastMessage = nil
      toastRevision = 0
      bodyNodes = []
    }
    return M3Scaffold(
      snackbarMessage: toastMessage,
      snackbarRevision: toastRevision,
      modifier: .empty.fillMaxSize(),
      topBar: {
        M3TopAppBar(
          style: largeTitle ? .large : .small,
          showBack: showBack,
          onBack: onBack,
          title: {
            M3Text(topTitle, fontSize: 20, fontWeight: .semiBold)
          }
        )
      },
      bottomBar: {
        M3NavigationBar {
          ComposeGroup(
            tabs.enumerated().map { idx, tab in
              M3NavigationBarItem(
                selected: idx == clampedIndex,
                onClick: { onSelect(idx) },
                icon: {
                  renderComposeIcon(tab.icon, size: 22, tone: nil, description: tab.title, context: context)
                },
                label: {
                  M3Text(tab.title, fontSize: 12)
                }
              )
            }
          )
        }
      },
      content: {
        ComposeGroup(bodyNodes.map { renderComposeNode($0, context: context) })
      }
    )

  case .screen(let title, let showBack, let onBack, let largeTitle, let toastMessage, let toastRevision, let children):
    return M3Scaffold(
      snackbarMessage: toastMessage,
      snackbarRevision: toastRevision,
      modifier: .empty.fillMaxSize(),
      topBar: {
        M3TopAppBar(
          style: largeTitle ? .large : .small,
          showBack: showBack,
          onBack: onBack,
          title: {
            M3Text(title, fontSize: 20, fontWeight: .semiBold)
          }
        )
      },
      content: {
        ComposeGroup(children.map { renderComposeNode($0, context: context) })
      }
    )

  case .list(let spacing, let children):
    let (contentNodes, modalNodes) = splitComposeModals(children)
    let listContext = context.withScrollable(true)
    let lazyList = M3LazyColumn(
      verticalSpacing: spacing,
      modifier: .empty.fillMaxSize().padding(horizontal: 16, vertical: 12)
    ) {
      ComposeGroup(contentNodes.map { renderComposeNode($0, context: listContext) })
    }
    if modalNodes.isEmpty {
      return lazyList
    }
    return M3Box(modifier: .empty.fillMaxSize()) {
      lazyList
      ComposeGroup(modalNodes.map { renderComposeNode($0, context: context) })
    }

  case .section(let header, let footer, let children):
    let (contentNodes, modalNodes) = splitComposeModals(children)
    var elements: [any ComposeElement] = []
    if let header, !header.isEmpty {
      elements.append(
        M3Text(
          header,
          fontSize: 13,
          fontWeight: .semiBold,
          color: context.scheme.primary,
          modifier: .empty.padding(horizontal: 4, vertical: 4)
        )
      )
    }
    elements.append(
      M3Column(verticalSpacing: 8, modifier: .empty.fillMaxWidth()) {
        ComposeGroup(contentNodes.map { renderComposeNode($0, context: context) })
      }
    )
    if let footer, !footer.isEmpty {
      elements.append(
        M3Text(
          footer,
          fontSize: 12,
          color: context.scheme.onSurfaceVariant,
          modifier: .empty.padding(horizontal: 4, vertical: 2)
        )
      )
    }
    if !modalNodes.isEmpty {
      elements.append(ComposeGroup(modalNodes.map { renderComposeNode($0, context: context) }))
    }
    return M3Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
      ComposeGroup(elements)
    }

  case .listItem(let title, let subtitle, let leadingIcon, let trailingText, let trailingBadge, let onTap):
    var mod = ComposeModifier.empty.fillMaxWidth()
    if let onTap {
      mod = mod.clickable(onTap)
    }
    return M3ListItem(
      modifier: mod,
      headlineContent: {
        M3Text(title, fontSize: 16, fontWeight: .medium)
      },
      supportingContent: {
        if let subtitle, !subtitle.isEmpty {
          M3Text(subtitle, fontSize: 13, color: context.scheme.onSurfaceVariant)
        } else {
          EmptyComposeElement()
        }
      },
      leadingContent: {
        if let leadingIcon {
          renderComposeIcon(leadingIcon, size: 22, tone: .accent, description: nil, context: context)
        } else {
          EmptyComposeElement()
        }
      },
      trailingContent: {
        if let trailingBadge, !trailingBadge.isEmpty {
          M3Badge(
            text: trailingBadge,
            containerColor: context.scheme.primary,
            contentColor: context.scheme.onPrimary
          )
        } else if let trailingText, !trailingText.isEmpty {
          M3Text(trailingText, fontSize: 13, color: context.scheme.onSurfaceVariant)
        } else {
          EmptyComposeElement()
        }
      }
    )

  case .column(let spacing, let alignment, let children):
    let colContext = context.withColumn(true)
    return M3Column(
      verticalSpacing: spacing,
      horizontalAlignment: mapComposeAlignment(alignment),
      modifier: .empty.fillMaxWidth()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: colContext) })
    }

  case .row(let spacing, let children):
    return M3Row(
      horizontalSpacing: spacing,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: context) })
    }

  case .spacer(let width, let height):
    if width == nil && height == nil {
      return M3Spacer(modifier: .empty.weight(1))
    }
    return M3Spacer(width: width, height: height)

  case .text(let text, let role, let tone, let maxLines):
    let (fontSize, weight, defaultColor) = mapComposeTextRole(role, scheme: context.scheme)
    return M3Text(
      text,
      fontSize: fontSize,
      fontWeight: weight,
      color: tone.map { context.toneColor($0) } ?? defaultColor,
      maxLines: maxLines
    )

  case .card(let variant, let selected, let accentColor, let onTap, let children):
    let cardVariant: M3CardVariant
    switch variant {
    case .elevated: cardVariant = .elevated
    case .filled: cardVariant = .filled
    case .outlined: cardVariant = .outlined
    }
    var cardMod = ComposeModifier.empty.fillMaxWidth()
    if selected {
      cardMod = cardMod.border(
        width: 2,
        color: accentColor ?? context.scheme.primary,
        cornerRadius: 12
      )
    }
    return M3Card(
      variant: cardVariant,
      onClick: onTap,
      modifier: cardMod
    ) {
      M3Column(
        verticalSpacing: 8,
        modifier: .empty.fillMaxWidth().padding(14)
      ) {
        if let accentColor {
          M3Box(
            modifier: .empty
              .fillMaxWidth()
              .clipRounded(4)
              .background(accentColor)
              .padding(vertical: 3)
          ) {
            M3Spacer(height: 2)
          }
        }
        ComposeGroup(children.map { renderComposeNode($0, context: context) })
      }
    }

  case .divider:
    return M3HorizontalDivider(color: context.scheme.outlineVariant)

  case .button(let label, let role, let enabled, let onTap):
    switch role {
    case .filled:
      return M3Button(label, variant: .filled, enabled: enabled, onClick: onTap)
    case .tonal:
      return M3Button(label, variant: .tonal, enabled: enabled, onClick: onTap)
    case .outlined:
      return M3Button(label, variant: .outlined, enabled: enabled, onClick: onTap)
    case .plain:
      return M3Button(label, variant: .text, enabled: enabled, onClick: onTap)
    case .destructive:
      return M3Button(variant: .outlined, enabled: enabled, onClick: onTap) {
        M3Text(label, fontWeight: .semiBold, color: context.scheme.error)
      }
    }

  case .toggleSwitch(let label, let isOn, let enabled, let onChange):
    return M3Row(
      horizontalSpacing: 12,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(vertical: 4)
    ) {
      M3Text(label, fontSize: 15, modifier: .empty.weight(1))
      M3Switch(checked: isOn, enabled: enabled, onCheckedChange: onChange)
    }

  case .checkbox(let label, let isChecked, let enabled, let onChange):
    return M3Row(
      horizontalSpacing: 8,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(vertical: 2)
    ) {
      M3Checkbox(checked: isChecked, enabled: enabled, onCheckedChange: onChange)
      M3Text(label, fontSize: 15, modifier: .empty.weight(1))
    }

  case .slider(let label, let value, let minVal, let maxVal, let steps, let enabled, let onChange):
    return M3Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      if let label {
        M3Text(label, fontSize: 14, fontWeight: .medium)
      }
      M3Slider(
        value: value,
        min: minVal,
        max: maxVal,
        steps: steps,
        enabled: enabled,
        modifier: .empty.fillMaxWidth(),
        onValueChange: onChange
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
    let hasError = errorText != nil && !(errorText?.isEmpty ?? true)
    return M3OutlinedTextField(
      value: value,
      label: label,
      placeholder: placeholder.isEmpty ? nil : placeholder,
      supportingText: supportingText,
      errorText: errorText,
      isError: hasError,
      isSecure: isSecure,
      enabled: enabled,
      singleLine: true,
      imeAction: mapComposeImeAction(submitAction),
      onSubmit: onSubmit.map { handler in { _ in handler() } },
      modifier: .empty.fillMaxWidth(),
      onValueChange: onChange
    )

  case .searchField(let query, let placeholder, let enabled, let onQueryChange, let onSubmit):
    return M3SearchBar(
      query: query,
      placeholder: placeholder,
      enabled: enabled,
      onQueryChange: onQueryChange,
      modifier: .empty.fillMaxWidth(),
      onSearch: onSubmit
    )

  case .segmented(let options, let selectedIndex, let onSelect):
    return M3SingleChoiceSegmentedButtonRow(modifier: .empty.fillMaxWidth()) {
      ComposeGroup(
        options.enumerated().map { idx, option in
          M3SegmentedButton(
            selected: idx == selectedIndex,
            label: option,
            onClick: { onSelect(idx) }
          )
        }
      )
    }

  case .chip(let label, let selected, let enabled, let icon, let onTap):
    return M3FilterChip(
      selected: selected,
      label: label,
      enabled: enabled,
      onClick: onTap,
      leadingIcon: {
        if let icon {
          renderComposeIcon(icon, size: 16, tone: nil, description: nil, context: context)
        } else {
          EmptyComposeElement()
        }
      }
    )

  case .badge(let text, let tone, let containerColor, let contentColor):
    let defaults = context.badgeColors(for: tone)
    return M3Badge(
      text: text,
      containerColor: containerColor ?? defaults.container,
      contentColor: contentColor ?? defaults.content
    )

  case .progress(let value, let total, let label, let style, let tone):
    let normalized = value.map { total > 0 ? min(max($0 / total, 0), 1) : 0 }
    let tint = context.toneColor(tone)
    let indicator: any ComposeElement
    switch style {
    case .linear:
      indicator = M3LinearProgressIndicator(
        progress: normalized,
        color: tint,
        trackColor: context.scheme.surfaceContainerHighest,
        modifier: .empty.fillMaxWidth()
      )
    case .circular:
      indicator = M3CircularProgressIndicator(
        progress: normalized,
        color: tint,
        trackColor: context.scheme.surfaceContainerHighest
      )
    }
    guard let label, !label.isEmpty else {
      return indicator
    }
    if style == .circular {
      return M3Row(
        horizontalSpacing: 10,
        verticalAlignment: .centerVertically,
        modifier: .empty.fillMaxWidth()
      ) {
        indicator
        M3Text(label, fontSize: 14, color: context.scheme.onSurfaceVariant)
      }
    }
    return M3Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
      M3Text(label, fontSize: 14, color: context.scheme.onSurfaceVariant)
      indicator
    }

  case .radioGroup(let label, let options, let selectedIndex, let enabled, let onSelect):
    var rows: [any ComposeElement] = []
    if let label, !label.isEmpty {
      rows.append(
        M3Text(
          label,
          fontSize: 13,
          fontWeight: .medium,
          color: context.scheme.onSurfaceVariant
        )
      )
    }
    for (idx, option) in options.enumerated() {
      var rowMod = ComposeModifier.empty.fillMaxWidth().padding(vertical: 2)
      if enabled {
        rowMod = rowMod.clickable { onSelect(idx) }
      }
      rows.append(
        M3Row(
          horizontalSpacing: 8,
          verticalAlignment: .centerVertically,
          modifier: rowMod
        ) {
          M3RadioButton(
            selected: idx == selectedIndex,
            enabled: enabled,
            onClick: { onSelect(idx) }
          )
          M3Text(option, fontSize: 15, modifier: .empty.weight(1))
        }
      )
    }
    return M3Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      ComposeGroup(rows)
    }

  case .select(
    let label,
    let options,
    let selectedIndex,
    let enabled,
    let isExpanded,
    let onExpandedChange,
    let onSelect
  ):
    let safeIndex = options.isEmpty ? 0 : min(max(selectedIndex, 0), options.count - 1)
    let currentValue = options.isEmpty ? label : options[safeIndex]
    return M3Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      if !label.isEmpty {
        M3Text(label, fontSize: 13, fontWeight: .medium, color: context.scheme.onSurfaceVariant)
      }
      M3DropdownMenu(
        expanded: isExpanded,
        items: options,
        onSelect: { idx in
          onSelect(idx)
          onExpandedChange?(false)
        },
        onDismiss: {
          onExpandedChange?(false)
        },
        modifier: .empty.fillMaxWidth()
      ) {
        M3Button(
          currentValue,
          variant: .outlined,
          enabled: enabled,
          modifier: .empty.fillMaxWidth()
        ) {
          if let onExpandedChange {
            onExpandedChange(!isExpanded)
          } else if !options.isEmpty {
            onSelect((safeIndex + 1) % options.count)
          }
        }
      }
    }

  case .datePicker(let label, let isoDate, _, let onChange):
    return M3Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
      if !label.isEmpty {
        M3Text(
          "\(label): \(isoDate)",
          fontSize: 14,
          fontWeight: .medium,
          color: context.scheme.onSurfaceVariant
        )
      }
      M3DatePicker(
        epochSeconds: DazzMobileDateCodec.epochSeconds(fromISODate: isoDate),
        modifier: .empty.fillMaxWidth(),
        onDateSelected: { epochSeconds in
          onChange(DazzMobileDateCodec.isoDate(fromEpochSeconds: epochSeconds))
        }
      )
    }

  case .pullToRefresh(let isRefreshing, let onRefresh, let children):
    return M3PullToRefreshBox(
      isRefreshing: isRefreshing,
      onRefresh: onRefresh,
      modifier: .empty.fillMaxSize()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: context) })
    }

  case .swipeRow(let startLabel, let endLabel, let onStart, let onEnd, let children):
    return M3SwipeToDismissBox(
      enableStart: startLabel != nil || onStart != nil,
      enableEnd: endLabel != nil || onEnd != nil,
      startLabel: startLabel,
      endLabel: endLabel,
      startColor: context.scheme.primaryContainer,
      endColor: context.scheme.errorContainer,
      onDismissStart: onStart,
      onDismissEnd: onEnd,
      modifier: .empty.fillMaxWidth()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: context) })
    }

  case .grid(let columns, let spacing, let children):
    let cols = max(1, columns)
    if !context.insideScrollable {
      return M3LazyVerticalGrid(
        columns: cols,
        horizontalSpacing: spacing,
        verticalSpacing: spacing,
        modifier: context.insideColumn ? .empty.fillMaxWidth().weight(1) : .empty.fillMaxSize()
      ) {
        ComposeGroup(children.map { renderComposeNode($0, context: context.withScrollable(true)) })
      }
    }
    return renderNonLazyComposeGrid(columns: cols, spacing: spacing, children: children, context: context)

  case .adaptiveGrid(let minColumnWidth, let spacing, let children):
    let minWidth = max(44.0, minColumnWidth)
    let fallbackCols = max(1, Int(360.0 / minWidth))
    if !context.insideScrollable {
      let mod = (context.insideColumn ? ComposeModifier.empty.fillMaxWidth().weight(1) : ComposeModifier.empty.fillMaxSize())
        .padding(horizontal: 16, vertical: 8)
      return M3LazyVerticalGrid(
        columns: fallbackCols,
        horizontalSpacing: spacing,
        verticalSpacing: spacing,
        minColumnWidth: minWidth,
        modifier: mod
      ) {
        ComposeGroup(children.map { renderComposeNode($0, context: context.withScrollable(true)) })
      }
    }
    return renderNonLazyComposeGrid(columns: fallbackCols, spacing: spacing, children: children, context: context)

  case .sheet(let isPresented, let presentationToken, let title, _, let onDismiss, let children):
    return M3ModalBottomSheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      onDismiss: onDismiss
    ) {
      M3Column(verticalSpacing: 12, modifier: .empty.fillMaxWidth().padding(20)) {
        if let title, !title.isEmpty {
          M3Text(title, fontSize: 18, fontWeight: .semiBold)
        }
        ComposeGroup(children.map { renderComposeNode($0, context: context.withScrollable(false)) })
      }
    }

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
    return M3AlertDialog(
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
    _,
    let items,
    let destructiveIndex,
    let cancelLabel,
    let onSelect,
    let onDismiss
  ):
    return M3ActionSheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      title: title,
      items: items,
      destructiveIndex: destructiveIndex,
      cancelLabel: cancelLabel,
      onSelect: onSelect,
      onDismiss: onDismiss
    )

  case .icon(let name, let size, let tone, let description):
    return renderComposeIcon(name, size: size, tone: tone, description: description, context: context)

  case .group(let children):
    return ComposeGroup(children.map { renderComposeNode($0, context: context) })
  }
}

private func renderComposeIcon(
  _ name: DazzMobileIconName,
  size: Double,
  tone: DazzMobileTone?,
  description: String?,
  context: ComposeRenderContext
) -> M3VectorIcon {
  let glyph = DazzMobileVectorGlyph.resolve(name, pack: context.iconPack)
  let explicitColor = tone.map { context.toneColor($0) }
  if glyph.isStroked {
    return M3VectorIcon(
      svgPath: glyph.svgPath,
      viewBox: glyph.viewBox,
      size: size,
      fillColor: nil,
      fillCurrentContent: false,
      strokeColor: explicitColor,
      strokeCurrentContent: explicitColor == nil,
      strokeWidth: glyph.strokeWidth,
      contentDescription: description
    )
  } else {
    return M3VectorIcon(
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

private func splitComposeModals(_ nodes: [DazzMobileNode]) -> ([DazzMobileNode], [DazzMobileNode]) {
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

private func renderNonLazyComposeGrid(
  columns: Int,
  spacing: Double,
  children: [DazzMobileNode],
  context: ComposeRenderContext
) -> any ComposeElement {
  var rows: [any ComposeElement] = []
  var idx = 0
  while idx < children.count {
    let end = min(idx + columns, children.count)
    var rowCells: [any ComposeElement] = []
    for cellIndex in idx..<end {
      let cell = children[cellIndex]
      rowCells.append(
        M3Box(modifier: .empty.weight(1)) {
          renderComposeNode(cell, context: context)
        }
      )
    }
    if end - idx < columns {
      for _ in 0..<(columns - (end - idx)) {
        rowCells.append(M3Spacer(modifier: .empty.weight(1)))
      }
    }
    rows.append(
      M3Row(horizontalSpacing: spacing, modifier: .empty.fillMaxWidth()) {
        ComposeGroup(rowCells)
      }
    )
    idx = end
  }
  return M3Column(verticalSpacing: spacing, modifier: .empty.fillMaxWidth()) {
    ComposeGroup(rows)
  }
}

private func mapComposeImeAction(_ action: DazzMobileSubmitAction) -> M3ImeAction {
  switch action {
  case .done: return .done
  case .next: return .next
  case .search: return .search
  case .send: return .send
  }
}

private func mapComposeAlignment(_ alignment: DazzMobileAlignment) -> M3HorizontalAlignment {
  switch alignment {
  case .leading: return .start
  case .center: return .centerHorizontally
  case .trailing: return .end
  }
}

private func mapComposeTextRole(
  _ role: DazzMobileTextRole,
  scheme: MobileMaterialColorScheme
) -> (Double, M3FontWeight, UInt32?) {
  switch role {
  case .title: return (22, .semiBold, scheme.onSurface)
  case .headline: return (16, .semiBold, scheme.onSurface)
  case .body: return (15, .normal, scheme.onSurface)
  case .subheadline: return (14, .normal, scheme.onSurfaceVariant)
  case .caption: return (12, .medium, scheme.onSurfaceVariant)
  }
}
#endif

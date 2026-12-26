#if canImport(SwiftCompose)
import SwiftCompose

private struct ComposeRenderContext {
  let dark: Bool
  let variant: ThemeVariant
  let iconPack: DazzMobileIconPack
  let scheme: MobileMaterialColorScheme
  let surfaces: MaterialSurfaces
  var insideScrollable = false
  var insideColumn = false

  init(family: ThemeFamily, dark: Bool, variant: ThemeVariant, iconPack: DazzMobileIconPack) {
    self.dark = dark
    self.variant = variant
    self.iconPack = iconPack
    scheme = family.materialColorScheme(isDark: dark, variant: variant)
    surfaces = MaterialSurfaces(scheme: scheme, dark: dark, variant: variant)
  }

  static var `default`: ComposeRenderContext {
    ComposeRenderContext(family: .lime, dark: false, variant: .tinted, iconPack: .phosphor)
  }

  func withScrollable(_ inside: Bool) -> ComposeRenderContext {
    var copy = self
    copy.insideScrollable = inside
    return copy
  }

  func withColumn(_ inside: Bool) -> ComposeRenderContext {
    var copy = self
    copy.insideColumn = inside
    return copy
  }

  func cardAccent(_ accent: DazzMobileCardAccent) -> UInt32 {
    switch accent {
    case .family(let family): return family.materialColorScheme(isDark: dark, variant: variant).primary
    case .tone(let tone): return toneColor(tone)
    }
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
/// `MobileMaterialColorScheme` roles with separate page and grouped surfaces.
public func renderDazzMobileToCompose(_ node: DazzMobileNode) -> any ComposeElement {
  renderComposeNode(node, context: .default)
}

private func renderComposeNode(
  _ node: DazzMobileNode,
  context: ComposeRenderContext
) -> any ComposeElement {
  switch node {
  case .themeScope(let family, let dark, let variant, let iconPack, let children):
    let nextContext = ComposeRenderContext(
      family: family, dark: dark, variant: variant, iconPack: iconPack)
    let scheme = nextContext.scheme
    let surfaces = nextContext.surfaces
    return Theme(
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
      background: surfaces.surface,
      onBackground: scheme.onBackground,
      surface: surfaces.surface,
      onSurface: scheme.onSurface,
      surfaceVariant: surfaces.surfaceVariant,
      onSurfaceVariant: scheme.onSurfaceVariant,
      surfaceContainerLowest: surfaces.lowest,
      surfaceContainerLow: surfaces.low,
      surfaceContainer: surfaces.container,
      surfaceContainerHigh: surfaces.high,
      surfaceContainerHighest: surfaces.highest,
      outline: surfaces.outline,
      outlineVariant: surfaces.outlineVariant,
      modifier: .empty.fillMaxSize()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: nextContext) })
    }

  case .tabs(let selectedIndex, let onSelect, let tabs):
    let choice = MobilePickerSelection(
      count: tabs.count, selected: selectedIndex, onSelect: onSelect)
    let clampedIndex = choice.index ?? 0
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
    return Scaffold(
      snackbarMessage: toastMessage,
      snackbarRevision: toastRevision,
      modifier: .empty.fillMaxSize(),
      topBar: {
        TopAppBar(
          style: largeTitle ? .large : .small,
          showBack: showBack,
          onBack: onBack,
          title: {
            Text(topTitle)
          }
        )
      },
      bottomBar: {
        NavigationBar {
          ComposeGroup(
            tabs.enumerated().map { idx, tab in
              NavigationBarItem(
                selected: idx == clampedIndex,
                onClick: { choice.select(idx) },
                icon: {
                  renderComposeIcon(tab.icon, size: 22, tone: nil, description: tab.title, context: context)
                },
                label: {
                  Text(tab.title)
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
    return Scaffold(
      snackbarMessage: toastMessage,
      snackbarRevision: toastRevision,
      modifier: .empty.fillMaxSize(),
      topBar: {
        TopAppBar(
          style: largeTitle ? .large : .small,
          showBack: showBack,
          onBack: onBack,
          title: {
            Text(title)
          }
        )
      },
      content: {
        ComposeGroup(children.map { renderComposeNode($0, context: context) })
      }
    )

  case .list(let spacing, let scrollKey, let children):
    let (contentNodes, modalNodes) = splitComposeModals(children)
    let listContext = context.withScrollable(true)
    let lazyList = LazyColumn(
      scrollKey: scrollKey,
      verticalSpacing: spacing,
      modifier: .empty.fillMaxSize().padding(horizontal: 16, vertical: 12)
    ) {
      ComposeGroup(contentNodes.map { renderComposeNode($0, context: listContext) })
    }
    if modalNodes.isEmpty {
      return lazyList
    }
    return Box(modifier: .empty.fillMaxSize()) {
      lazyList
      ComposeGroup(modalNodes.map { renderComposeNode($0, context: context) })
    }

  case .section(let header, let footer, let children):
    let (contentNodes, modalNodes) = splitComposeModals(children)
    var elements: [any ComposeElement] = []
    if let header, !header.isEmpty {
      elements.append(
        Text(
          header,
          fontSize: 13,
          fontWeight: .semiBold,
          color: context.scheme.primary,
          modifier: .empty.padding(horizontal: 4, vertical: 4)
        )
      )
    }
    let grouped = context.insideScrollable && contentNodes.needsSectionSurface
    let rows = grouped && contentNodes.onlyListRows
    let section = Column(
      verticalSpacing: rows ? 0 : 8,
      modifier: grouped && !rows ? .empty.fillMaxWidth().padding(16) : .empty.fillMaxWidth()
    ) {
      ComposeGroup(contentNodes.map { renderComposeNode($0, context: context) })
    }
    if grouped {
      elements.append(Card(variant: rows ? .outlined : .filled, modifier: .empty.fillMaxWidth()) { section })
    } else {
      elements.append(section)
    }
    if let footer, !footer.isEmpty {
      elements.append(
        Text(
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
    return Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
      ComposeGroup(elements)
    }

  case .listItem(let title, let subtitle, let leadingIcon, let trailingText, let trailingBadge, let onTap):
    var mod = ComposeModifier.empty.fillMaxWidth()
    if let onTap {
      mod = mod.clickable(onTap)
    }
    return ListItem(
      modifier: mod,
      headlineContent: {
        Text(title)
      },
      supportingContent: {
        if let subtitle, !subtitle.isEmpty {
          Text(subtitle)
        } else {
          EmptyComposeElement()
        }
      },
      leadingContent: {
        if let leadingIcon {
          renderComposeIcon(leadingIcon, size: 24, tone: .accent, description: nil, context: context)
        } else {
          EmptyComposeElement()
        }
      },
      trailingContent: {
        if let trailingBadge, !trailingBadge.isEmpty {
          Badge(
            text: trailingBadge,
            containerColor: context.scheme.primary,
            contentColor: context.scheme.onPrimary
          )
        } else if let trailingText, !trailingText.isEmpty {
          Text(trailingText)
        } else if onTap != nil {
          renderComposeIcon(.chevronRight, size: 18, tone: .neutral, description: nil, context: context)
        } else {
          EmptyComposeElement()
        }
      }
    )

  case .column(let spacing, let alignment, let children):
    let colContext = context.withColumn(true)
    return Column(
      verticalSpacing: spacing,
      horizontalAlignment: mapComposeAlignment(alignment),
      modifier: .empty.fillMaxWidth()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: colContext) })
    }

  case .row(let spacing, let children):
    return Row(
      horizontalSpacing: spacing,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: context) })
    }

  case .flow(let horizontal, let vertical, let children):
    return FlowRow(
      horizontalSpacing: horizontal, verticalSpacing: vertical, modifier: .empty.fillMaxWidth()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: context) })
    }

  case .spacer(let width, let height):
    if width == nil && height == nil {
      return Spacer(modifier: .empty.weight(1))
    }
    return Spacer(width: width, height: height)

  case .text(let text, let role, let tone, let maxLines):
    let (fontSize, weight, defaultColor) = mapComposeTextRole(role, scheme: context.scheme)
    return Text(
      text,
      fontSize: fontSize,
      fontWeight: weight,
      color: tone.map { context.toneColor($0) } ?? defaultColor,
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
      modifier: .empty.fillMaxWidth()
    ) {
      Column(
        verticalSpacing: 8,
        modifier: .empty.fillMaxWidth().padding(16)
      ) {
        if let accent {
          Row(horizontalSpacing: 6, verticalAlignment: .centerVertically, modifier: .empty.fillMaxWidth().height(18)) {
            HorizontalDivider(color: context.cardAccent(accent), modifier: .empty.weight(1))
            if selected {
              renderComposeIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
            }
          }
        } else if selected {
          renderComposeIcon(.check, size: 18, tone: .accent, description: "Selected", context: context)
        }
        ComposeGroup(children.map { renderComposeNode($0, context: context) })
      }
    }

  case .divider:
    return HorizontalDivider()

  case .actionMenu(let label, let items, let contextual, let enabled, let onSelect):
    return ActionMenu(label: label, items: items, contextual: contextual, enabled: enabled, onSelect: onSelect)

  case .infoPopover(let label, let message, let enabled):
    return InfoPopover(label: label, message: message, enabled: enabled)

  case .webLink(let label, let url, let share, let enabled):
    return WebLink(label: label, url: url, share: share, enabled: enabled)

  case .stepper(let label, let value, let range, let enabled, let onChange):
    return renderComposeNode(mobileStepperLayout(label, value: value, range: range,
      enabled: enabled, onChange: onChange), context: context)

  case .colorPicker(let label, let color, let enabled, let onChange):
    return renderComposeNode(mobileColorLayout(label, color: color,
      enabled: enabled, onChange: onChange), context: context)

  case .disclosure(let label, let expanded, let enabled, let onChange, let children):
    return renderComposeNode(mobileDisclosureLayout(label, expanded: expanded,
      enabled: enabled, onChange: onChange, children: children), context: context)

  case .button(let label, let role, let enabled, let onTap):
    switch role {
    case .filled:
      return Button(label, variant: .filled, enabled: enabled, onClick: onTap)
    case .tonal:
      return Button(label, variant: .tonal, enabled: enabled, onClick: onTap)
    case .outlined:
      return Button(label, variant: .outlined, enabled: enabled, onClick: onTap)
    case .plain:
      return Button(label, variant: .text, enabled: enabled, onClick: onTap)
    case .destructive:
      return Button(variant: .outlined, enabled: enabled, onClick: onTap) {
        Text(label, color: context.scheme.error)
      }
    }

  case .toggleSwitch(let label, let isOn, let enabled, let onChange):
    return Row(
      horizontalSpacing: 12,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(vertical: 4)
    ) {
      Text(label, modifier: .empty.weight(1))
      Switch(checked: isOn, enabled: enabled, onCheckedChange: onChange)
    }

  case .checkbox(let label, let isChecked, let enabled, let onChange):
    return Row(
      horizontalSpacing: 8,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(vertical: 2)
    ) {
      Checkbox(checked: isChecked, enabled: enabled, onCheckedChange: onChange)
      Text(label, modifier: .empty.weight(1))
    }

  case .slider(let label, let value, let minVal, let maxVal, let steps, let enabled, let onChange):
    let scale = MobileSliderScale(value: value, min: minVal, max: maxVal, steps: steps,
      enabled: enabled, onChange: onChange)
    return Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      if let label {
        Text(label)
      }
      Slider(
        value: scale.value,
        min: scale.lower,
        max: scale.upper,
        steps: max(0, scale.intervals - 1),
        enabled: scale.enabled,
        modifier: .empty.fillMaxWidth(),
        onValueChange: scale.change
      )
    }

  case .textEditor(let label, let value, let enabled, let focus, let onChange):
    return TextField(
      value: value, label: label, enabled: enabled, minLines: 3, maxLines: 6,
      onFocusChange: focus, modifier: .empty.fillMaxWidth(),
      onValueChange: { if enabled { onChange($0) } }
    )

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
    return OutlinedTextField(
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
      onSubmit: enabled ? onSubmit.map { handler in { _ in handler() } } : nil,
      modifier: .empty.fillMaxWidth(),
      onValueChange: { if enabled { onChange($0) } }
    )

  case .searchField(let query, let placeholder, let enabled, let onQueryChange, let onSubmit):
    return SearchBar(
      query: query,
      placeholder: placeholder,
      enabled: enabled,
      onQueryChange: { if enabled { onQueryChange($0) } },
      modifier: .empty.fillMaxWidth(),
      onSearch: enabled ? onSubmit : nil
    )

  case .segmented(let options, let selectedIndex, let onSelect):
    let choice = MobilePickerSelection(
      count: options.count, selected: selectedIndex, onSelect: onSelect)
    return SingleChoiceSegmentedButtonRow(modifier: .empty.fillMaxWidth()) {
      ComposeGroup(
        options.enumerated().map { idx, option in
          SegmentedButton(
            selected: idx == choice.index,
            label: option,
            onClick: { choice.select(idx) }
          )
        }
      )
    }

  case .chip(let label, let selected, let enabled, let icon, let onTap):
    return FilterChip(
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
    return Badge(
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
      indicator = LinearProgressIndicator(
        progress: normalized,
        color: tint,
        modifier: .empty.fillMaxWidth()
      )
    case .circular:
      indicator = CircularProgressIndicator(
        progress: normalized,
        color: tint
      )
    }
    guard let label, !label.isEmpty else {
      return indicator
    }
    if style == .circular {
      return Row(
        horizontalSpacing: 10,
        verticalAlignment: .centerVertically,
        modifier: .empty.fillMaxWidth()
      ) {
        indicator
        Text(label, color: context.scheme.onSurfaceVariant)
      }
    }
    return Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
      Text(label, color: context.scheme.onSurfaceVariant)
      indicator
    }

  case .radioGroup(let label, let options, let selectedIndex, let enabled, let onSelect):
    let choice = MobilePickerSelection(
      count: options.count, selected: selectedIndex, enabled: enabled, onSelect: onSelect)
    var rows: [any ComposeElement] = []
    if let label, !label.isEmpty {
      rows.append(
        Text(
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
        rowMod = rowMod.clickable { choice.select(idx) }
      }
      rows.append(
        Row(
          horizontalSpacing: 8,
          verticalAlignment: .centerVertically,
          modifier: rowMod
        ) {
          RadioButton(
            selected: idx == choice.index,
            enabled: enabled,
            onClick: { choice.select(idx) }
          )
          Text(option, modifier: .empty.weight(1))
        }
      )
    }
    return Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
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
    let choice = MobilePickerSelection(
      count: options.count, selected: selectedIndex, enabled: enabled, onSelect: onSelect)
    let safeIndex = choice.index ?? 0
    let currentValue = options.isEmpty ? label : options[safeIndex]
    return Column(verticalSpacing: 4, modifier: .empty.fillMaxWidth()) {
      if !label.isEmpty {
        Text(label, color: context.scheme.onSurfaceVariant)
      }
      DropdownMenu(
        expanded: enabled && !options.isEmpty && isExpanded,
        items: options,
        onSelect: { idx in
          choice.select(idx)
          onExpandedChange?(false)
        },
        onDismiss: {
          onExpandedChange?(false)
        },
        modifier: .empty.fillMaxWidth()
      ) {
        Button(
          currentValue,
          variant: .outlined,
          enabled: enabled && !options.isEmpty,
          modifier: .empty.fillMaxWidth()
        ) {
          guard enabled, !options.isEmpty else { return }
          if let onExpandedChange {
            onExpandedChange(!isExpanded)
          } else {
            choice.select((safeIndex + 1) % options.count)
          }
        }
      }
    }

  case .datePicker(let label, let isoDate, let compact, let enabled, let onChange):
    let summary = label.isEmpty ? isoDate : "\(label): \(isoDate)"
    return Column(verticalSpacing: 6, modifier: .empty.fillMaxWidth()) {
      if !compact && !label.isEmpty {
        Text(
          summary,
          fontSize: 14,
          fontWeight: .medium,
          color: context.scheme.onSurfaceVariant
        )
      }
      DatePicker(
        dialogLabel: compact ? summary : nil,
        epochSeconds: DazzMobileDateCodec.epochSeconds(fromISODate: isoDate),
        enabled: enabled,
        modifier: .empty.fillMaxWidth(),
        onDateSelected: { epochSeconds in
          let next = DazzMobileDateCodec.isoDate(fromEpochSeconds: epochSeconds)
          if enabled && next != isoDate { onChange(next) }
        }
      )
    }

  case .pullToRefresh(let isRefreshing, let onRefresh, let children):
    return PullToRefreshBox(
      isRefreshing: isRefreshing,
      onRefresh: onRefresh,
      modifier: .empty.fillMaxSize()
    ) {
      ComposeGroup(children.map { renderComposeNode($0, context: context) })
    }

  case .swipeRow(let startLabel, let endLabel, let onStart, let onEnd, let children):
    return SwipeToDismissBox(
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
      return LazyVerticalGrid(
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
      return LazyVerticalGrid(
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
    return ModalBottomSheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      onDismiss: onDismiss
    ) {
      Column(verticalSpacing: 12, modifier: .empty.fillMaxWidth().padding(20)) {
        if let title, !title.isEmpty {
          Text(title)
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
    _,
    let items,
    let destructiveIndex,
    let cancelLabel,
    let onSelect,
    let onDismiss
  ):
    return ActionSheet(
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
) -> VectorIcon {
  let glyph = DazzMobileVectorGlyph.resolve(name, pack: context.iconPack)
  let explicitColor = tone.map { context.toneColor($0) }
  if glyph.isStroked {
    return VectorIcon(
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
        Box(modifier: .empty.weight(1)) {
          renderComposeNode(cell, context: context)
        }
      )
    }
    if end - idx < columns {
      for _ in 0..<(columns - (end - idx)) {
        rowCells.append(Spacer(modifier: .empty.weight(1)))
      }
    }
    rows.append(
      Row(horizontalSpacing: spacing, modifier: .empty.fillMaxWidth()) {
        ComposeGroup(rowCells)
      }
    )
    idx = end
  }
  return Column(verticalSpacing: spacing, modifier: .empty.fillMaxWidth()) {
    ComposeGroup(rows)
  }
}

private func mapComposeImeAction(_ action: DazzMobileSubmitAction) -> ImeAction {
  switch action {
  case .done: return .done
  case .next: return .next
  case .search: return .search
  case .send: return .send
  }
}

private func mapComposeAlignment(_ alignment: DazzMobileAlignment) -> HorizontalAlignment {
  switch alignment {
  case .leading: return .start
  case .center: return .centerHorizontally
  case .trailing: return .end
  }
}

private func mapComposeTextRole(
  _ role: DazzMobileTextRole,
  scheme: MobileMaterialColorScheme
) -> (Double, FontWeight, UInt32?) {
  switch role {
  case .title: return (22, .semiBold, scheme.onSurface)
  case .headline: return (16, .semiBold, scheme.onSurface)
  case .body: return (15, .normal, scheme.onSurface)
  case .subheadline: return (14, .normal, scheme.onSurfaceVariant)
  case .caption: return (12, .medium, scheme.onSurfaceVariant)
  }
}
#endif

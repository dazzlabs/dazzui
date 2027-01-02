import SwiftUI

/// A read-only CommonMark + GFM Markdown renderer.
///
/// Supports headings (H1–H6 and Setext), paragraphs, fenced and indented code
/// blocks, nested blockquotes and GitHub Alerts, nested unordered/ordered/task
/// lists, GFM tables with alignment and horizontal overflow scrolling, thematic
/// breaks, footnotes, inline emphasis/strong/strikethrough/code, inline and
/// reference links, bare and angle-bracket autolinks, remote HTTP(S) images,
/// HTML entities and `<br>` breaks.
public struct Markdown: View {
  /// Opt into a long-form measure. Code and tables retain the full available width.
  public enum Reading: Sendable { case chinese, latin }

  @Environment(\.theme) private var theme
  @Environment(\.openURL) private var environmentOpenURL

  private let document: MarkdownDocument
  private let reading: Reading?
  private let compact: Bool
  private let copyableCode: Bool
  private let breaks: Bool
  private let fontSize: CGFloat?
  private let lineHeight: CGFloat?
  private let foregroundColor: Color?
  private let onOpenLink: ((String) -> Void)?

  public init(
    _ source: String,
    reading: Reading? = nil,
    compact: Bool = false,
    copyableCode: Bool = true,
    breaks: Bool = false,
    fontSize: CGFloat? = nil,
    lineHeight: CGFloat? = nil,
    foregroundColor: Color? = nil,
    onOpenLink: ((String) -> Void)? = nil
  ) {
    self.document = MarkdownParser.parse(source)
    self.reading = reading
    self.compact = compact
    self.copyableCode = copyableCode
    self.breaks = breaks
    self.fontSize = fontSize
    self.lineHeight = lineHeight
    self.foregroundColor = foregroundColor
    self.onOpenLink = onOpenLink
  }

  public var body: some View {
    let v = theme.vars
    let width = reading.map { PlatformTypography.readingWidth(v, ideographic: $0 == .chinese) }
    let config = MarkdownRenderConfig(
      reading: reading,
      readingWidth: width,
      compact: compact,
      copyableCode: copyableCode,
      breaks: breaks,
      fontSize: fontSize,
      lineHeight: lineHeight,
      foregroundColor: foregroundColor,
      onOpenLink: onOpenLink
    )

    let content = VStack(
      alignment: .leading,
      spacing: reading != nil ? v.spacing3 : (compact ? v.spacing2 : v.spacing25)
    ) {
      MarkdownBlocksView(
        blocks: document.blocks,
        config: config,
        listDepth: 0,
        tintColor: foregroundColor
      )
      if !document.footnotes.isEmpty {
        footnotesView(config: config, v: v)
      }
    }
    .font(baseFont(v))
    .foregroundStyle(foregroundColor ?? v.colorContent)
    .tint(v.ramp(.primary)[700])
    .frame(maxWidth: .infinity, alignment: .leading)
    .fixedSize(horizontal: false, vertical: true)
    .textSelection(.enabled)

    if let onOpenLink {
      content.environment(
        \.openURL,
        OpenURLAction { url in
          onOpenLink(url.absoluteString)
          return .handled
        }
      )
    } else {
      content
    }
  }

  static func containerCornerRadius(for v: ThemeVariables) -> CGFloat {
    v.controlContainerRadius
  }

  private func baseFont(_ v: ThemeVariables) -> Font {
    if let fontSize {
      return .system(size: fontSize)
    }
    return reading != nil ? v.bodyLarge.font : v.bodyMedium.font
  }

  @ViewBuilder
  private func footnotesView(config: MarkdownRenderConfig, v: ThemeVariables) -> some View {
    VStack(alignment: .leading, spacing: v.spacing15) {
      Rectangle()
        .fill(v.colorBorder)
        .frame(height: v.strokeHairline)
        .accessibilityHidden(true)
      ForEach(document.footnotes.indices, id: \.self) { idx in
        let fn = document.footnotes[idx]
        HStack(alignment: .top, spacing: v.spacing2) {
          Text("\(fn.index).")
            .font(v.bodySmall.font.monospacedDigit())
            .foregroundStyle(v.colorContentMuted)
            .frame(minWidth: v.spacing4, alignment: .trailing)
          MarkdownBlocksView(
            blocks: fn.blocks,
            config: config.forFootnote(v),
            listDepth: 0,
            tintColor: v.colorContentMuted
          )
        }
      }
    }
    .padding(.top, v.spacing1)
    .readingColumn(config.readingWidth)
  }
}

private struct MarkdownRenderConfig {
  let reading: Markdown.Reading?
  let readingWidth: CGFloat?
  let compact: Bool
  let copyableCode: Bool
  let breaks: Bool
  let fontSize: CGFloat?
  let lineHeight: CGFloat?
  let foregroundColor: Color?
  let onOpenLink: ((String) -> Void)?

  func nested() -> MarkdownRenderConfig {
    MarkdownRenderConfig(
      reading: reading,
      readingWidth: nil,
      compact: true,
      copyableCode: copyableCode,
      breaks: breaks,
      fontSize: fontSize,
      lineHeight: lineHeight,
      foregroundColor: foregroundColor,
      onOpenLink: onOpenLink
    )
  }

  func forFootnote(_ v: ThemeVariables) -> MarkdownRenderConfig {
    MarkdownRenderConfig(
      reading: nil,
      readingWidth: nil,
      compact: true,
      copyableCode: copyableCode,
      breaks: breaks,
      fontSize: v.bodySmall.size,
      lineHeight: v.bodySmall.lineHeight,
      foregroundColor: v.colorContentMuted,
      onOpenLink: onOpenLink
    )
  }
}

private struct MarkdownBlocksView: View {
  let blocks: [MarkdownBlock]
  let config: MarkdownRenderConfig
  let listDepth: Int
  let tintColor: Color?

  @Environment(\.theme) private var theme
  @Environment(\.openURL) private var openURL

  private var blockSpacing: CGFloat {
    let v = theme.vars
    if config.reading != nil && listDepth == 0 {
      return v.spacing3
    }
    return config.compact ? v.spacing2 : v.spacing25
  }

  var body: some View {
    VStack(alignment: .leading, spacing: blockSpacing) {
      ForEach(blocks.indices, id: \.self) { index in
        renderBlock(blocks[index])
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  @ViewBuilder
  private func renderBlock(_ block: MarkdownBlock) -> some View {
    let v = theme.vars
    switch block {
    case .heading(let level, let inlines):
      renderHeading(level: level, inlines: inlines, v: v)

    case .paragraph(let inlines):
      renderParagraph(inlines: inlines, v: v)

    case .codeBlock(let language, let code):
      CodeBlock(
        code: code,
        language: (language?.isEmpty == false) ? language : nil,
        wrap: true,
        copyable: config.copyableCode
      )

    case .blockQuote(let alert, let innerBlocks):
      if let alert {
        renderAlert(kind: alert, innerBlocks: innerBlocks, v: v)
      } else {
        HStack(alignment: .top, spacing: v.spacing3) {
          Rectangle()
            .fill(v.colorBorderStrong)
            .frame(width: v.spacing05)
            .accessibilityHidden(true)
          MarkdownBlocksView(
            blocks: innerBlocks,
            config: config.nested(),
            listDepth: listDepth,
            tintColor: v.colorContentMuted
          )
          .padding(.vertical, v.spacing05)
        }
        .fixedSize(horizontal: false, vertical: true)
        .readingColumn(config.readingWidth)
      }

    case .unorderedList(let items):
      VStack(alignment: .leading, spacing: config.compact ? v.spacing1 : v.spacing15) {
        ForEach(items.indices, id: \.self) { idx in
          let item = items[idx]
          HStack(alignment: .top, spacing: v.spacing2) {
            listMarker(checked: item.checked, bullet: listDepth == 0 ? "•" : "◦", v: v)
            MarkdownBlocksView(
              blocks: item.blocks,
              config: config.nested(),
              listDepth: listDepth + 1,
              tintColor: tintColor
            )
          }
        }
      }
      .readingColumn(config.readingWidth)

    case .orderedList(let start, let items):
      VStack(alignment: .leading, spacing: config.compact ? v.spacing1 : v.spacing15) {
        ForEach(items.indices, id: \.self) { idx in
          let item = items[idx]
          HStack(alignment: .top, spacing: v.spacing2) {
            listMarker(checked: item.checked, bullet: "\(start + idx).", v: v)
            MarkdownBlocksView(
              blocks: item.blocks,
              config: config.nested(),
              listDepth: listDepth + 1,
              tintColor: tintColor
            )
          }
        }
      }
      .readingColumn(config.readingWidth)

    case .table(let headers, let alignments, let rows):
      renderTable(headers: headers, alignments: alignments, rows: rows, v: v)

    case .thematicBreak:
      Rectangle()
        .fill(v.colorBorder)
        .frame(height: v.strokeHairline)
        .padding(.vertical, v.spacing1)
        .accessibilityHidden(true)
        .readingColumn(config.readingWidth)
    }
  }

  // MARK: - Headings

  @ViewBuilder
  private func renderHeading(level: Int, inlines: [MarkdownInline], v: ThemeVariables) -> some View {
    let spec = headingSpec(level: level, v: v)
    let ink = level >= 6 ? v.colorContentMuted : (tintColor ?? v.colorContent)
    let textView: some View = Group {
      if inlines.count == 1, case .text(let raw) = inlines[0] {
        Text(verbatim: raw)
          .font(spec.font)
          .foregroundStyle(ink)
      } else {
        Text(buildAttributedString(inlines, size: spec.size, weight: spec.weight, ink: ink, v: v))
      }
    }
    .fixedSize(horizontal: false, vertical: true)
    .frame(maxWidth: .infinity, alignment: .leading)

    if config.readingWidth != nil, level <= 2 {
      BalancedHeading {
        textView.proseLineBox(v.titleLarge)
      }
      .accessibilityAddTraits(.isHeader)
      .readingColumn(config.readingWidth)
    } else {
      textView
        .lineSpacing(spec.lineSpacing)
        .accessibilityAddTraits(.isHeader)
        .readingColumn(config.readingWidth)
    }
  }

  private func headingSpec(
    level: Int, v: ThemeVariables
  ) -> (font: Font, size: CGFloat, weight: Font.Weight, lineSpacing: CGFloat) {
    if let customSize = config.fontSize {
      let scale: CGFloat
      let weight: Font.Weight
      switch level {
      case 1:
        scale = 1.28
        weight = .bold
      case 2:
        scale = 1.18
        weight = .bold
      case 3:
        scale = 1.09
        weight = .semibold
      default:
        scale = 1.02
        weight = .semibold
      }
      let size = (customSize * scale).rounded()
      let spacing = max(size * 0.35, 0)
      return (.system(size: size, weight: weight), size, weight, spacing)
    }

    let style: TypeStyle
    switch level {
    case 1: style = config.reading != nil ? v.titleLarge : v.titleMedium
    case 2: style = v.titleMedium
    case 3: style = v.titleSmall
    default: style = v.labelMedium
    }
    return (style.font, style.size, style.weight, max(style.lineHeight - style.size, 0))
  }

  // MARK: - Paragraphs & Images

  @ViewBuilder
  private func renderParagraph(inlines: [MarkdownInline], v: ThemeVariables) -> some View {
    // Standalone block image or linked image
    if let blockImage = standaloneImage(from: inlines) {
      renderBlockImage(
        alt: blockImage.alt,
        imageURL: blockImage.imageURL,
        linkURL: blockImage.linkURL,
        v: v
      )
      .readingColumn(config.readingWidth)
    } else if inlines.count == 1, case .text(let raw) = inlines[0] {
      // Preserve native single-run shaping & exact line-box metrics in reading & default modes.
      let ink = tintColor ?? v.colorContent
      if let customSize = config.fontSize {
        let spacing = config.lineHeight.map { max($0 - customSize, 0) } ?? 0
        Text(verbatim: raw)
          .font(.system(size: customSize))
          .lineSpacing(spacing)
          .foregroundStyle(ink)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
          .readingColumn(config.readingWidth)
      } else if config.reading != nil {
        let face = v.bodyLarge
        Text(verbatim: raw)
          .font(face.font)
          .foregroundStyle(ink)
          .proseLineBox(face, lineHeight: face.size * v.readingLeading)
          .readingColumn(config.readingWidth)
      } else {
        Text(raw)
          .foregroundStyle(ink)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    } else {
      let bodySize = config.fontSize ?? (config.reading != nil ? v.bodyLarge.size : v.bodyMedium.size)
      let bodyWeight = config.reading != nil ? v.bodyLarge.weight : v.bodyMedium.weight
      let ink = tintColor ?? v.colorContent
      let attributed = buildAttributedString(
        inlines, size: bodySize, weight: bodyWeight, ink: ink, v: v
      )
      if let customSize = config.fontSize {
        let spacing = config.lineHeight.map { max($0 - customSize, 0) } ?? 0
        Text(attributed)
          .lineSpacing(spacing)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
          .readingColumn(config.readingWidth)
      } else if config.reading != nil {
        let face = v.bodyLarge
        Text(attributed)
          .proseLineBox(face, lineHeight: face.size * v.readingLeading)
          .readingColumn(config.readingWidth)
      } else {
        let spacing = max(v.bodyMedium.lineHeight - v.bodyMedium.size, 0)
        Text(attributed)
          .lineSpacing(spacing)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
  }

  private func standaloneImage(
    from inlines: [MarkdownInline]
  ) -> (alt: String, imageURL: String?, linkURL: String?)? {
    guard inlines.count == 1 else { return nil }
    switch inlines[0] {
    case .image(let alt, let url, _):
      return (alt, url, nil)
    case .link(let label, let linkURL, _):
      if label.count == 1, case .image(let alt, let imgURL, _) = label[0] {
        return (alt, imgURL, linkURL)
      }
      return nil
    default:
      return nil
    }
  }

  @ViewBuilder
  private func renderBlockImage(
    alt: String, imageURL: String?, linkURL: String?, v: ThemeVariables
  ) -> some View {
    let cornerRadius = Markdown.containerCornerRadius(for: v)
    let maxHeight: CGFloat = config.compact ? 200 : 340
    let body: some View = Group {
      if let imageURL, let parsed = URL(string: imageURL) {
        AsyncImage(url: parsed) { phase in
          switch phase {
          case .success(let image):
            image
              .resizable()
              .scaledToFit()
              .frame(maxWidth: .infinity, maxHeight: maxHeight, alignment: .leading)
              .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .circular))
              .accessibilityLabel(alt.isEmpty ? "Image" : alt)
          case .failure:
            imageFallback(alt: alt, v: v)
          case .empty:
            HStack(spacing: v.spacing2) {
              Spinner(size: .small)
              if !alt.isEmpty {
                Text(alt)
                  .font(v.bodySmall.font)
                  .foregroundStyle(v.colorContentMuted)
              }
            }
            .padding(.horizontal, v.spacing25)
            .padding(.vertical, v.spacing2)
            .background(v.colorSurfaceMuted)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .circular))
          @unknown default:
            imageFallback(alt: alt, v: v)
          }
        }
      } else {
        imageFallback(alt: alt, v: v)
      }
    }

    if let linkURL, let target = URL(string: linkURL) {
      Pressable(action: {
        if let onOpenLink = config.onOpenLink {
          onOpenLink(linkURL)
        } else {
          openURL(target)
        }
      }) { _ in
        body
      }
      .accessibilityAddTraits(.isLink)
    } else {
      body
    }
  }

  private func imageFallback(alt: String, v: ThemeVariables) -> some View {
    let cornerRadius = Markdown.containerCornerRadius(for: v)
    return HStack(spacing: v.spacing15) {
      Icon(.file, size: v.iconSmall)
        .foregroundStyle(v.colorContentMuted)
      Text(alt.isEmpty ? "Image" : alt)
        .font(v.bodySmall.font)
        .foregroundStyle(v.colorContentMuted)
    }
    .padding(.horizontal, v.spacing25)
    .padding(.vertical, v.spacing15)
    .background(v.colorSurfaceMuted)
    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .circular))
    .border(v.colorBorder, width: v.strokeHairline, cornerRadius: cornerRadius)
  }

  // MARK: - Alerts

  @ViewBuilder
  private func renderAlert(
    kind: MarkdownAlertKind, innerBlocks: [MarkdownBlock], v: ThemeVariables
  ) -> some View {
    let spec = alertSpec(kind)
    let accent = v.ramp(spec.tint)[600]
    let titleInk = v.ramp(spec.tint)[700]

    HStack(alignment: .top, spacing: 0) {
      Rectangle()
        .fill(accent)
        .frame(width: v.spacing1)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: v.spacing15) {
        HStack(spacing: v.spacing15) {
          Icon(spec.icon, size: v.iconSmall)
            .foregroundStyle(accent)
          Text(spec.title)
            .font(v.labelMedium.font)
            .foregroundStyle(titleInk)
        }
        if !innerBlocks.isEmpty {
          MarkdownBlocksView(
            blocks: innerBlocks,
            config: config.nested(),
            listDepth: listDepth,
            tintColor: tintColor
          )
        }
      }
      .padding(.horizontal, v.spacing3)
      .padding(.vertical, v.spacing2)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(accent.opacity(v.washSurface))
    .clipShape(RoundedRectangle(cornerRadius: Markdown.containerCornerRadius(for: v), style: .circular))
    .fixedSize(horizontal: false, vertical: true)
    .readingColumn(config.readingWidth)
  }

  private func alertSpec(_ kind: MarkdownAlertKind) -> (tint: Tint, icon: SystemIcon, title: String) {
    switch kind {
    case .note: return (.info, .info, "Note")
    case .tip: return (.success, .success, "Tip")
    case .important: return (.primary, .info, "Important")
    case .warning: return (.warning, .warning, "Warning")
    case .caution: return (.danger, .danger, "Caution")
    }
  }

  // MARK: - List Markers

  @ViewBuilder
  private func listMarker(checked: Bool?, bullet: String, v: ThemeVariables) -> some View {
    let size = config.fontSize ?? (config.reading != nil ? v.bodyLarge.size : v.bodyMedium.size)
    let boxLineHeight = config.lineHeight ?? (config.reading != nil ? size * v.readingLeading : v.bodyMedium.lineHeight)

    if let checked {
      let boxSize = min(max(size, 13), 16)
      ZStack {
        RoundedRectangle(cornerRadius: v.radiusTiny, style: .circular)
          .fill(checked ? v.colorPrimary[600] : Color.clear)
          .overlay {
            if !checked {
              RoundedRectangle(cornerRadius: v.radiusTiny, style: .circular)
                .strokeBorder(v.colorBorderStrong, lineWidth: v.strokeHairline)
            }
          }
        if checked {
          Icon(.check, size: boxSize - 4)
            .foregroundStyle(Color.white)
        }
      }
      .frame(width: boxSize, height: boxSize)
      .frame(minHeight: boxLineHeight, alignment: .center)
      .accessibilityElement()
      .accessibilityLabel(checked ? "Complete" : "Incomplete")
    } else {
      Text(bullet)
        .font(.system(size: size).monospacedDigit())
        .foregroundStyle(v.colorContentMuted)
        .frame(minWidth: bullet.count > 1 ? v.spacing5 : v.spacing3, minHeight: boxLineHeight, alignment: .leading)
        .accessibilityHidden(true)
    }
  }

  // MARK: - Tables

  @ViewBuilder
  private func renderTable(
    headers: [[MarkdownInline]],
    alignments: [MarkdownTableAlignment],
    rows: [[[MarkdownInline]]],
    v: ThemeVariables
  ) -> some View {
    let baseSize = config.fontSize.map { max($0 - (config.compact ? 1 : 2), 12) } ?? v.bodyMedium.size
    let minColWidth: CGFloat = config.compact ? 96 : 112
    let needsScrollFallback = alignments.count >= 4

    if needsScrollFallback {
      ViewThatFits(in: .horizontal) {
        tableGrid(
          headers: headers,
          alignments: alignments,
          rows: rows,
          cellSize: baseSize,
          minColumnWidth: minColWidth,
          expandColumns: true,
          v: v
        )
        ScrollView(.horizontal, showsIndicators: true) {
          tableGrid(
            headers: headers,
            alignments: alignments,
            rows: rows,
            cellSize: baseSize,
            minColumnWidth: minColWidth,
            expandColumns: false,
            v: v
          )
        }
      }
    } else {
      tableGrid(
        headers: headers,
        alignments: alignments,
        rows: rows,
        cellSize: baseSize,
        minColumnWidth: nil,
        expandColumns: true,
        v: v
      )
    }
  }

  private func tableGrid(
    headers: [[MarkdownInline]],
    alignments: [MarkdownTableAlignment],
    rows: [[[MarkdownInline]]],
    cellSize: CGFloat,
    minColumnWidth: CGFloat?,
    expandColumns: Bool,
    v: ThemeVariables
  ) -> some View {
    let cornerRadius = Markdown.containerCornerRadius(for: v)
    return VStack(alignment: .leading, spacing: 0) {
      tableRow(
        cells: headers,
        alignments: alignments,
        cellSize: cellSize,
        isHeader: true,
        minColumnWidth: minColumnWidth,
        expandColumns: expandColumns,
        v: v
      )
      .background(v.colorSurfaceMuted)
      ForEach(rows.indices, id: \.self) { r in
        Rectangle().fill(v.colorBorder).frame(height: v.strokeHairline)
        tableRow(
          cells: rows[r],
          alignments: alignments,
          cellSize: cellSize,
          isHeader: false,
          minColumnWidth: minColumnWidth,
          expandColumns: expandColumns,
          v: v
        )
      }
    }
    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .circular))
    .border(v.colorBorder, width: v.strokeHairline, cornerRadius: cornerRadius)
  }

  private func tableRow(
    cells: [[MarkdownInline]],
    alignments: [MarkdownTableAlignment],
    cellSize: CGFloat,
    isHeader: Bool,
    minColumnWidth: CGFloat?,
    expandColumns: Bool,
    v: ThemeVariables
  ) -> some View {
    let weight: Font.Weight = isHeader ? v.labelMedium.weight : v.bodyMedium.weight
    let ink = tintColor ?? v.colorContent

    return HStack(alignment: .top, spacing: 0) {
      ForEach(alignments.indices, id: \.self) { col in
        if col > 0 {
          Rectangle().fill(v.colorBorder).frame(width: v.strokeHairline)
        }
        let inlines = col < cells.count ? cells[col] : []
        let align = alignments[col]
        let cellText = Text(
          buildAttributedString(inlines, size: cellSize, weight: weight, ink: ink, v: v)
        )
        .multilineTextAlignment(swiftUITextAlignment(align))
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, v.spacing2)
        .padding(.vertical, v.spacing15)

        if expandColumns {
          cellText.frame(
            minWidth: minColumnWidth,
            maxWidth: .infinity,
            alignment: swiftUIAlignment(align)
          )
        } else {
          cellText.frame(
            minWidth: minColumnWidth ?? 112,
            alignment: swiftUIAlignment(align)
          )
        }
      }
    }
    .fixedSize(horizontal: false, vertical: true)
  }

  private func swiftUIAlignment(_ align: MarkdownTableAlignment) -> Alignment {
    switch align {
    case .leading: return .leading
    case .center: return .center
    case .trailing: return .trailing
    }
  }

  private func swiftUITextAlignment(_ align: MarkdownTableAlignment) -> TextAlignment {
    switch align {
    case .leading: return .leading
    case .center: return .center
    case .trailing: return .trailing
    }
  }

  // MARK: - Inline AttributedString Builder

  private struct InlineTraits {
    var bold = false
    var italic = false
    var strikethrough = false
    var link: URL?
  }

  private func buildAttributedString(
    _ inlines: [MarkdownInline],
    size: CGFloat,
    weight: Font.Weight,
    ink: Color,
    v: ThemeVariables
  ) -> AttributedString {
    var output = AttributedString()
    appendInlines(
      inlines,
      into: &output,
      size: size,
      weight: weight,
      ink: ink,
      traits: InlineTraits(),
      v: v
    )
    return output
  }

  private func appendInlines(
    _ inlines: [MarkdownInline],
    into output: inout AttributedString,
    size: CGFloat,
    weight: Font.Weight,
    ink: Color,
    traits: InlineTraits,
    v: ThemeVariables
  ) {
    let linkColor = v.ramp(.primary)[700]

    for (index, inline) in inlines.enumerated() {
      switch inline {
      case .text(let value):
        var run = AttributedString(value)
        run.font = inlineFont(size: size, weight: weight, bold: traits.bold, italic: traits.italic)
        run.foregroundColor = traits.link != nil ? linkColor : ink
        if traits.strikethrough {
          run.strikethroughStyle = .single
        }
        if let link = traits.link {
          run.link = link
          run.underlineStyle = .single
        }
        output.append(run)

      case .softBreak:
        var br = AttributedString(config.breaks ? "\n" : " ")
        br.font = inlineFont(size: size, weight: weight, bold: false, italic: false)
        output.append(br)

      case .hardBreak:
        var br = AttributedString("\n")
        br.font = inlineFont(size: size, weight: weight, bold: false, italic: false)
        output.append(br)

      case .code(let literal):
        let codeSize = max(size - 1, 11)
        let codeBg = v.colorContent.opacity(0.08)

        if let prev = output.characters.last, needsOuterCodeGap(before: prev) {
          var gap = AttributedString("\u{2009}")
          gap.font = .system(size: max(codeSize * 0.75, 9))
          output.append(gap)
        }

        var leadingPad = AttributedString("\u{202F}")
        leadingPad.font = .system(size: codeSize)
        leadingPad.backgroundColor = codeBg
        output.append(leadingPad)

        var run = AttributedString(literal)
        run.font = v.codeFont(size: codeSize, weight: traits.bold ? .semibold : .regular)
        run.foregroundColor = traits.link != nil ? linkColor : ink
        run.backgroundColor = codeBg
        if traits.strikethrough {
          run.strikethroughStyle = .single
        }
        if let link = traits.link {
          run.link = link
          run.underlineStyle = .single
        }
        output.append(run)

        var trailingPad = AttributedString("\u{202F}")
        trailingPad.font = .system(size: codeSize)
        trailingPad.backgroundColor = codeBg
        output.append(trailingPad)

        if index + 1 < inlines.count,
          let next = firstCharacter(of: inlines[index + 1]),
          needsOuterCodeGap(after: next)
        {
          var gap = AttributedString("\u{2009}")
          gap.font = .system(size: max(codeSize * 0.75, 9))
          output.append(gap)
        }

      case .strong(let inner):
        var next = traits
        next.bold = true
        appendInlines(
          inner, into: &output, size: size, weight: weight, ink: ink, traits: next, v: v
        )

      case .emphasis(let inner):
        var next = traits
        next.italic = true
        appendInlines(
          inner, into: &output, size: size, weight: weight, ink: ink, traits: next, v: v
        )

      case .strikethrough(let inner):
        var next = traits
        next.strikethrough = true
        appendInlines(
          inner, into: &output, size: size, weight: weight, ink: ink, traits: next, v: v
        )

      case .link(let label, let urlString, _):
        var next = traits
        if let urlString, let parsed = URL(string: urlString) {
          next.link = parsed
        }
        appendInlines(
          label, into: &output, size: size, weight: weight, ink: ink, traits: next, v: v
        )

      case .image(let alt, let urlString, _):
        let display = alt.isEmpty ? "[image]" : "[\(alt)]"
        var run = AttributedString(display)
        run.font = inlineFont(size: size, weight: weight, bold: traits.bold, italic: true)
        if let link = traits.link {
          run.foregroundColor = linkColor
          run.link = link
          run.underlineStyle = .single
        } else if let urlString, let parsed = URL(string: urlString) {
          run.foregroundColor = linkColor
          run.link = parsed
        } else {
          run.foregroundColor = v.colorContentMuted
        }
        output.append(run)

      case .footnoteRef(_, let fnIndex):
        var run = AttributedString("[\(fnIndex)]")
        run.font = .system(size: max(size * 0.78, 10), weight: .medium).monospacedDigit()
        run.foregroundColor = linkColor
        run.baselineOffset = size * 0.25
        output.append(run)
      }
    }
  }

  private func inlineFont(
    size: CGFloat, weight: Font.Weight, bold: Bool, italic: Bool
  ) -> Font {
    let resolvedWeight: Font.Weight = bold ? .bold : weight
    var font = Font.system(size: size, weight: resolvedWeight)
    if italic {
      font = font.italic()
    }
    return font
  }

  private func needsOuterCodeGap(before previous: Character) -> Bool {
    if previous.isWhitespace || previous.isNewline { return false }
    return !"([{\"“‘（【「『《".contains(previous)
  }

  private func needsOuterCodeGap(after next: Character) -> Bool {
    if next.isWhitespace || next.isNewline { return false }
    return !")]}.,:;!?\"”’），。、：；！？】」』》".contains(next)
  }

  private func firstCharacter(of inline: MarkdownInline) -> Character? {
    switch inline {
    case .text(let value): return value.first
    case .softBreak: return config.breaks ? "\n" : " "
    case .hardBreak: return "\n"
    case .code(let literal): return literal.first
    case .strong(let inner), .emphasis(let inner), .strikethrough(let inner),
      .link(let inner, _, _):
      return inner.lazy.compactMap(firstCharacter(of:)).first
    case .image, .footnoteRef:
      return "["
    }
  }
}

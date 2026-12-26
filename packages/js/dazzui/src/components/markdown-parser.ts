export type MarkdownAlertKind =
  | 'note'
  | 'tip'
  | 'important'
  | 'warning'
  | 'caution'

export type MarkdownTableAlignment = 'left' | 'center' | 'right'

export interface MarkdownListItem {
  checked?: boolean
  blocks: MarkdownBlock[]
}

export interface MarkdownFootnote {
  id: string
  index: number
  blocks: MarkdownBlock[]
}

export type MarkdownBlock =
  | { type: 'heading'; level: number; inlines: MarkdownInline[] }
  | { type: 'paragraph'; inlines: MarkdownInline[] }
  | { type: 'codeBlock'; language?: string; code: string }
  | { type: 'blockQuote'; alert?: MarkdownAlertKind; blocks: MarkdownBlock[] }
  | { type: 'unorderedList'; items: MarkdownListItem[] }
  | { type: 'orderedList'; start: number; items: MarkdownListItem[] }
  | {
      type: 'table'
      headers: MarkdownInline[][]
      alignments: MarkdownTableAlignment[]
      rows: MarkdownInline[][][]
    }
  | { type: 'thematicBreak' }

export type MarkdownInline =
  | { type: 'text'; value: string }
  | { type: 'softBreak' }
  | { type: 'hardBreak' }
  | { type: 'code'; value: string }
  | { type: 'strong'; children: MarkdownInline[] }
  | { type: 'emphasis'; children: MarkdownInline[] }
  | { type: 'strikethrough'; children: MarkdownInline[] }
  | { type: 'link'; label: MarkdownInline[]; url?: string; title?: string }
  | { type: 'image'; alt: string; url?: string; title?: string }
  | { type: 'footnoteRef'; id: string; index: number }

export interface MarkdownDocument {
  blocks: MarkdownBlock[]
  footnotes: MarkdownFootnote[]
}

interface LinkDefinition {
  url: string
  title?: string
}

interface ParseContext {
  linkDefs: Map<string, LinkDefinition>
  footnoteDefs: Map<string, string[]>
  footnoteOrder: string[]
  footnoteIndex: Map<string, number>
}

const NAMED_ENTITIES: Record<string, string> = {
  amp: '&',
  lt: '<',
  gt: '>',
  quot: '"',
  apos: "'",
  nbsp: '\u00A0',
  mdash: '\u2014',
  ndash: '\u2013',
  hellip: '\u2026',
  copy: '\u00A9',
  reg: '\u00AE',
  trade: '\u2122',
  times: '\u00D7',
  divide: '\u00F7',
  plusmn: '\u00B1',
  laquo: '\u00AB',
  raquo: '\u00BB',
  lsquo: '\u2018',
  rsquo: '\u2019',
  ldquo: '\u201C',
  rdquo: '\u201D',
  bull: '\u2022',
  middot: '\u00B7',
  deg: '\u00B0',
  euro: '\u20AC',
  pound: '\u00A3',
  yen: '\u00A5',
  cent: '\u00A2',
  sect: '\u00A7',
  para: '\u00B6',
  larr: '\u2190',
  rarr: '\u2192',
  uarr: '\u2191',
  darr: '\u2193',
}

const ESCAPABLE_PUNCT = '!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}~'

const ALERT_KINDS: Record<string, MarkdownAlertKind> = {
  note: 'note',
  tip: 'tip',
  important: 'important',
  warning: 'warning',
  caution: 'caution',
}

export function parseMarkdown(source: string): MarkdownDocument {
  const normalized = source.replaceAll('\r\n', '\n').replaceAll('\r', '\n')
  const rawLines = normalized.split('\n')

  const ctx: ParseContext = {
    linkDefs: new Map(),
    footnoteDefs: new Map(),
    footnoteOrder: [],
    footnoteIndex: new Map(),
  }

  const bodyLines = extractDefinitions(rawLines, ctx)
  const blocks = parseBlocks(bodyLines, ctx)

  const footnotes: MarkdownFootnote[] = []
  let cursor = 0
  while (cursor < ctx.footnoteOrder.length) {
    const id = ctx.footnoteOrder[cursor]!
    cursor++
    const defLines = ctx.footnoteDefs.get(id)
    if (!defLines) continue
    const index = ctx.footnoteIndex.get(id)!
    const fnBlocks = parseBlocks(defLines, ctx)
    footnotes.push({
      id,
      index,
      blocks:
        fnBlocks.length > 0
          ? fnBlocks
          : [{ type: 'paragraph', inlines: [{ type: 'text', value: '' }] }],
    })
  }

  return { blocks, footnotes }
}

function hasControlChar(text: string): boolean {
  for (let i = 0; i < text.length; i++) {
    const code = text.charCodeAt(i)
    if (code < 0x20 || code === 0x7f) return true
  }
  return false
}

export function safeLinkUrl(raw: string): string | undefined {
  const trimmed = raw.trim()
  if (!trimmed || hasControlChar(trimmed)) return undefined
  const lower = trimmed.toLowerCase()
  if (
    lower.startsWith('http://') ||
    lower.startsWith('https://') ||
    lower.startsWith('mailto:')
  ) {
    return trimmed
  }
  return undefined
}

export function safeImageUrl(raw: string): string | undefined {
  const trimmed = raw.trim()
  if (!trimmed || hasControlChar(trimmed)) return undefined
  const lower = trimmed.toLowerCase()
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    return trimmed
  }
  return undefined
}

function normalizeRefLabel(raw: string): string {
  return raw.trim().replace(/\s+/g, ' ').toLowerCase()
}

// ── Pass 1: Reference link & footnote definitions ────────────────────────────

function extractDefinitions(lines: string[], ctx: ParseContext): string[] {
  const out: string[] = []
  let activeFence: { marker: string; length: number } | undefined
  let i = 0

  while (i < lines.length) {
    const line = lines[i]!

    if (activeFence) {
      out.push(line)
      if (isFenceClose(line, activeFence.marker, activeFence.length)) {
        activeFence = undefined
      }
      i++
      continue
    }

    const fence = parseFenceOpen(line)
    if (fence) {
      activeFence = { marker: fence.marker, length: fence.length }
      out.push(line)
      i++
      continue
    }

    // Footnote definition: [^id]: body (with optional indented continuation)
    const fnMatch = parseFootnoteDefStart(line)
    if (fnMatch) {
      const key = normalizeRefLabel(fnMatch.id)
      const defLines: string[] = [fnMatch.rest]
      i++
      while (i < lines.length) {
        const next = lines[i]!
        if (next.trim().length === 0) {
          let look = i + 1
          while (look < lines.length && lines[look]!.trim().length === 0) look++
          if (look < lines.length && leadingIndentWidth(lines[look]!) >= 4) {
            defLines.push('')
            i = look
            continue
          }
          break
        }
        if (leadingIndentWidth(next) >= 2) {
          defLines.push(
            stripLeadingSpaces(next, Math.min(4, leadingIndentWidth(next)))
          )
          i++
          continue
        }
        break
      }
      if (!ctx.footnoteDefs.has(key)) {
        ctx.footnoteDefs.set(key, defLines)
      }
      continue
    }

    // Reference link definition: [label]: destination "optional title"
    const linkDef = parseLinkDefinition(lines, i)
    if (linkDef) {
      const key = normalizeRefLabel(linkDef.label)
      if (key && !ctx.linkDefs.has(key)) {
        ctx.linkDefs.set(key, { url: linkDef.url, title: linkDef.title })
      }
      i = linkDef.nextIndex
      continue
    }

    out.push(line)
    i++
  }

  return out
}

function parseFootnoteDefStart(
  line: string
): { id: string; rest: string } | undefined {
  const trimmed = stripUpToThreeSpaces(line)
  if (!trimmed.startsWith('[^')) return undefined
  const close = trimmed.indexOf(']:', 2)
  if (close <= 2) return undefined
  const id = trimmed.slice(2, close)
  if (/[\s[\]]/.test(id)) return undefined
  let rest = trimmed.slice(close + 2)
  if (rest.startsWith(' ') || rest.startsWith('\t')) rest = rest.slice(1)
  return { id, rest }
}

function parseLinkDefinition(
  lines: string[],
  startIndex: number
):
  | { label: string; url: string; title?: string; nextIndex: number }
  | undefined {
  const line = stripUpToThreeSpaces(lines[startIndex]!)
  if (!line.startsWith('[') || line.startsWith('[^')) return undefined

  let closeBracket = -1
  for (let idx = 1; idx < line.length; idx++) {
    const ch = line[idx]!
    if (ch === '\\') {
      idx++
      continue
    }
    if (ch === '[') return undefined
    if (ch === ']') {
      closeBracket = idx
      break
    }
  }
  if (closeBracket <= 1 || line[closeBracket + 1] !== ':') return undefined

  const label = line.slice(1, closeBracket)
  if (!label.trim()) return undefined

  let rest = line.slice(closeBracket + 2).trim()
  let nextIndex = startIndex + 1

  if (!rest && nextIndex < lines.length) {
    rest = lines[nextIndex]!.trim()
    nextIndex++
  }
  if (!rest) return undefined

  let url = ''
  let cursor = 0
  if (rest[0] === '<') {
    const end = rest.indexOf('>', 1)
    if (end === -1) return undefined
    url = rest.slice(1, end)
    cursor = end + 1
  } else {
    while (cursor < rest.length && !/\s/.test(rest[cursor]!)) {
      url += rest[cursor]!
      cursor++
    }
  }
  if (!url) return undefined

  let title: string | undefined
  const afterUrl = rest.slice(cursor).trim()
  if (afterUrl) {
    const parsed = parseTitleLiteral(afterUrl)
    if (!parsed) return undefined
    title = parsed
  } else if (nextIndex < lines.length) {
    const candidate = lines[nextIndex]!.trim()
    const parsed = parseTitleLiteral(candidate)
    if (parsed !== undefined) {
      title = parsed
      nextIndex++
    }
  }

  return { label, url, title, nextIndex }
}

function parseTitleLiteral(raw: string): string | undefined {
  if (raw.length < 2) return undefined
  const open = raw[0]!
  const close = open === '(' ? ')' : open === '"' || open === "'" ? open : ''
  if (!close || raw[raw.length - 1] !== close) return undefined
  return unescapeBackslashes(raw.slice(1, -1))
}

// ── Pass 2: Block parser ─────────────────────────────────────────────────────

function parseBlocks(lines: string[], ctx: ParseContext): MarkdownBlock[] {
  const blocks: MarkdownBlock[] = []
  let index = 0

  while (index < lines.length) {
    const line = lines[index]!

    if (line.trim().length === 0) {
      index++
      continue
    }

    // 1. Fenced code block (``` or ~~~, tolerant of unclosed streaming fences)
    const fence = parseFenceOpen(line)
    if (fence) {
      const language = fence.info.split(/\s+/)[0] || undefined
      index++
      const codeLines: string[] = []
      while (index < lines.length) {
        const candidate = lines[index]!
        if (isFenceClose(candidate, fence.marker, fence.length)) {
          index++
          break
        }
        codeLines.push(candidate)
        index++
      }
      blocks.push({
        type: 'codeBlock',
        language,
        code: codeLines.join('\n'),
      })
      continue
    }

    // 2. Indented code block (4 spaces or tab)
    if (leadingIndentWidth(line) >= 4) {
      const codeLines: string[] = []
      while (index < lines.length) {
        const candidate = lines[index]!
        if (candidate.trim().length === 0) {
          codeLines.push('')
          index++
          continue
        }
        if (leadingIndentWidth(candidate) >= 4) {
          codeLines.push(stripLeadingSpaces(candidate, 4))
          index++
          continue
        }
        break
      }
      while (
        codeLines.length > 0 &&
        codeLines[codeLines.length - 1]!.trim().length === 0
      ) {
        codeLines.pop()
      }
      blocks.push({ type: 'codeBlock', code: codeLines.join('\n') })
      continue
    }

    // 3. ATX heading (# .. ######)
    const heading = parseATXHeading(line)
    if (heading) {
      blocks.push({
        type: 'heading',
        level: heading.level,
        inlines: parseInlines(heading.content, ctx),
      })
      index++
      continue
    }

    // 4. Thematic break (---, ***, ___)
    if (isThematicBreak(line)) {
      blocks.push({ type: 'thematicBreak' })
      index++
      continue
    }

    // 5. Blockquote (> ...) + GitHub Alerts
    const firstQuote = stripBlockQuoteLine(line)
    if (firstQuote !== undefined) {
      const quoteLines: string[] = [firstQuote]
      index++
      while (index < lines.length) {
        const nextQuote = stripBlockQuoteLine(lines[index]!)
        if (nextQuote === undefined) break
        quoteLines.push(nextQuote)
        index++
      }
      let alert: MarkdownAlertKind | undefined
      if (quoteLines.length > 0) {
        const detected = parseAlertHeader(quoteLines[0]!)
        if (detected) {
          alert = detected
          quoteLines.shift()
        }
      }
      blocks.push({
        type: 'blockQuote',
        alert,
        blocks: parseBlocks(quoteLines, ctx),
      })
      continue
    }

    // 6. GFM table (header + alignment delimiter row with 1+ dashes)
    if (
      index + 1 < lines.length &&
      line.includes('|') &&
      parseTableDelimiterRow(lines[index + 1]!)
    ) {
      const alignments = parseTableDelimiterRow(lines[index + 1]!)!
      const headerCells = splitTableRow(line, alignments.length)
      index += 2
      const bodyRows: MarkdownInline[][][] = []
      while (index < lines.length) {
        const rowLine = lines[index]!
        const trimmedRow = rowLine.trim()
        if (
          !trimmedRow ||
          !trimmedRow.includes('|') ||
          isNonTableBlockStarter(rowLine)
        ) {
          break
        }
        const cells = splitTableRow(rowLine, alignments.length)
        bodyRows.push(cells.map(c => parseInlines(c, ctx)))
        index++
      }
      blocks.push({
        type: 'table',
        headers: headerCells.map(c => parseInlines(c, ctx)),
        alignments,
        rows: bodyRows,
      })
      continue
    }

    // 6b. Compatibility pipe-bordered rows without delimiter (e.g. |Key|Value|\n|A|B|)
    if (
      index + 1 < lines.length &&
      isPipeBorderedRow(line) &&
      isPipeBorderedRow(lines[index + 1]!)
    ) {
      const headerCells = splitRawTableCells(line.trim()).map(s => s.trim())
      const colCount = headerCells.length
      const alignments: MarkdownTableAlignment[] = Array(colCount).fill('left')
      index++
      const bodyRows: MarkdownInline[][][] = []
      while (index < lines.length && isPipeBorderedRow(lines[index]!)) {
        const cells = splitTableRow(lines[index]!, colCount)
        bodyRows.push(cells.map(c => parseInlines(c, ctx)))
        index++
      }
      blocks.push({
        type: 'table',
        headers: headerCells.map(c => parseInlines(c, ctx)),
        alignments,
        rows: bodyRows,
      })
      continue
    }

    // 7. Unordered, ordered, or task list
    const marker = parseListMarker(line)
    if (marker) {
      const parsed = parseList(lines, index, marker, ctx)
      blocks.push(parsed.block)
      index = parsed.nextIndex
      continue
    }

    // 8. Setext heading
    if (index + 1 < lines.length) {
      const setext = parseSetextUnderline(lines[index + 1]!)
      if (setext) {
        blocks.push({
          type: 'heading',
          level: setext,
          inlines: parseInlines(line.trim(), ctx),
        })
        index += 2
        continue
      }
    }

    // 9. Paragraph
    const paragraphLines: string[] = [line]
    index++
    let promotedSetext: number | undefined
    while (index < lines.length) {
      const next = lines[index]!
      if (next.trim().length === 0) break
      const setext = parseSetextUnderline(next)
      if (setext) {
        promotedSetext = setext
        index++
        break
      }
      if (isBlockStarter(lines, index)) break
      paragraphLines.push(next)
      index++
    }
    if (promotedSetext) {
      const joined = paragraphLines.map(l => l.trim()).join('\n')
      blocks.push({
        type: 'heading',
        level: promotedSetext,
        inlines: parseInlines(joined, ctx),
      })
    } else {
      blocks.push({
        type: 'paragraph',
        inlines: parseParagraphInlines(paragraphLines, ctx),
      })
    }
  }

  return blocks
}

function isNonTableBlockStarter(line: string): boolean {
  return Boolean(
    parseFenceOpen(line) ||
    parseATXHeading(line) ||
    isThematicBreak(line) ||
    stripBlockQuoteLine(line) !== undefined ||
    parseListMarker(line)
  )
}

function isBlockStarter(lines: string[], index: number): boolean {
  const line = lines[index]!
  if (isNonTableBlockStarter(line)) {
    return true
  }
  if (
    index + 1 < lines.length &&
    line.includes('|') &&
    parseTableDelimiterRow(lines[index + 1]!)
  ) {
    return true
  }
  if (
    index + 1 < lines.length &&
    isPipeBorderedRow(line) &&
    isPipeBorderedRow(lines[index + 1]!)
  ) {
    return true
  }
  return false
}

function parseParagraphInlines(
  lines: string[],
  ctx: ParseContext
): MarkdownInline[] {
  if (lines.length === 1) {
    return parseInlines(lines[0]!.trimStart(), ctx)
  }
  // Preserve hard break markers (`  \n` or `\\\n`) using a private sentinel
  // so inline emphasis can still span across soft/hard line breaks cleanly.
  const HARD_SENTINEL = '\uE000'
  let combined = ''
  for (let i = 0; i < lines.length; i++) {
    let part = i === 0 ? lines[i]!.trimStart() : lines[i]!.trimStart()
    if (i < lines.length - 1) {
      if (part.endsWith('  ')) {
        part = part.replace(/ +$/, '')
        combined += part + HARD_SENTINEL
      } else if (part.endsWith('\\')) {
        part = part.slice(0, -1)
        combined += part + HARD_SENTINEL
      } else {
        combined += part.replace(/ +$/, '') + '\n'
      }
    } else {
      combined += part
    }
  }
  return parseInlines(combined, ctx)
}

// ── Block helpers ────────────────────────────────────────────────────────────

function stripUpToThreeSpaces(line: string): string {
  let i = 0
  while (i < line.length && i < 3 && line[i] === ' ') i++
  return line.slice(i)
}

function leadingIndentWidth(line: string): number {
  let spaces = 0
  for (let i = 0; i < line.length; i++) {
    if (line[i] === ' ') spaces++
    else if (line[i] === '\t') spaces += 4 - (spaces % 4)
    else break
  }
  return spaces
}

function stripLeadingSpaces(line: string, count: number): string {
  let remaining = count
  let i = 0
  while (i < line.length && remaining > 0) {
    if (line[i] === ' ') {
      remaining--
      i++
    } else if (line[i] === '\t') {
      const step = Math.min(4, remaining)
      remaining -= step
      i++
    } else {
      break
    }
  }
  return line.slice(i)
}

function parseFenceOpen(
  line: string
): { marker: string; length: number; info: string } | undefined {
  const trimmed = stripUpToThreeSpaces(line)
  const first = trimmed[0]
  if (first !== '`' && first !== '~') return undefined
  let len = 0
  while (len < trimmed.length && trimmed[len] === first) len++
  if (len < 3) return undefined
  const rest = trimmed.slice(len)
  if (first === '`' && rest.includes('`')) return undefined
  return { marker: first, length: len, info: rest.trim() }
}

function isFenceClose(
  line: string,
  marker: string,
  minLength: number
): boolean {
  const trimmed = stripUpToThreeSpaces(line)
  if (trimmed[0] !== marker) return false
  let len = 0
  while (len < trimmed.length && trimmed[len] === marker) len++
  if (len < minLength) return false
  return trimmed.slice(len).trim().length === 0
}

function parseATXHeading(
  line: string
): { level: number; content: string } | undefined {
  const trimmed = stripUpToThreeSpaces(line)
  let hashes = 0
  while (hashes < trimmed.length && trimmed[hashes] === '#') hashes++
  if (hashes < 1 || hashes > 6) return undefined
  const rest = trimmed.slice(hashes)
  if (rest.length > 0 && rest[0] !== ' ' && rest[0] !== '\t') return undefined
  let content = rest.trim()
  content = content.replace(/(?:^|\s+)#+\s*$/, '').trim()
  return { level: hashes, content }
}

function parseSetextUnderline(line: string): number | undefined {
  const trimmed = stripUpToThreeSpaces(line).trim()
  if (trimmed.length < 3) return undefined
  if (/^=+$/.test(trimmed)) return 1
  if (/^-+$/.test(trimmed)) return 2
  return undefined
}

function isThematicBreak(line: string): boolean {
  const trimmed = stripUpToThreeSpaces(line)
  const first = trimmed[0]
  if (first !== '-' && first !== '*' && first !== '_') return false
  let count = 0
  for (let i = 0; i < trimmed.length; i++) {
    const ch = trimmed[i]!
    if (ch === first) count++
    else if (ch !== ' ' && ch !== '\t') return false
  }
  return count >= 3
}

function stripBlockQuoteLine(line: string): string | undefined {
  const trimmed = stripUpToThreeSpaces(line)
  if (trimmed[0] !== '>') return undefined
  const after = trimmed.slice(1)
  return after[0] === ' ' ? after.slice(1) : after
}

function parseAlertHeader(line: string): MarkdownAlertKind | undefined {
  const trimmed = line.trim()
  if (!trimmed.startsWith('[!') || !trimmed.endsWith(']')) return undefined
  const inner = trimmed.slice(2, -1).toLowerCase()
  return ALERT_KINDS[inner]
}

// ── Lists ────────────────────────────────────────────────────────────────────

interface ListMarker {
  ordered: boolean
  delim: string
  number: number
  indent: number
  contentIndent: number
  checked?: boolean
  rest: string
}

function parseListMarker(line: string): ListMarker | undefined {
  if (isThematicBreak(line)) return undefined
  const indent = leadingIndentWidth(line)
  const rest = line.trimStart()
  if (!rest) return undefined
  const first = rest[0]!

  if (first === '-' || first === '*' || first === '+') {
    const after = rest.slice(1)
    if (after[0] !== ' ' && after[0] !== '\t') return undefined
    let spaceCount = 0
    while (
      spaceCount < after.length &&
      (after[spaceCount] === ' ' || after[spaceCount] === '\t')
    ) {
      spaceCount++
    }
    const body = after.slice(spaceCount)
    const { checked, text } = extractTaskPrefix(body)
    return {
      ordered: false,
      delim: first,
      number: 1,
      indent,
      contentIndent: indent + 1 + Math.max(spaceCount, 1),
      checked,
      rest: text,
    }
  }

  const orderedMatch = /^(\d{1,9})([.)])([ \t]+)(.*)$/.exec(rest)
  if (orderedMatch) {
    const digits = orderedMatch[1]!
    const delim = orderedMatch[2]!
    const spaces = orderedMatch[3]!
    const body = orderedMatch[4]!
    const { checked, text } = extractTaskPrefix(body)
    return {
      ordered: true,
      delim,
      number: Number(digits),
      indent,
      contentIndent: indent + digits.length + 1 + Math.max(spaces.length, 1),
      checked,
      rest: text,
    }
  }

  return undefined
}

function extractTaskPrefix(text: string): { checked?: boolean; text: string } {
  const match = /^\[([ xX])\](?:[ \t]+(.*)|$)/.exec(text)
  if (!match) return { text }
  return {
    checked: match[1] !== ' ',
    text: (match[2] ?? '').trimStart(),
  }
}

function parseList(
  lines: string[],
  startIndex: number,
  firstMarker: ListMarker,
  ctx: ParseContext
): { block: MarkdownBlock; nextIndex: number } {
  const items: MarkdownListItem[] = []
  let index = startIndex
  const baseIndent = firstMarker.indent

  const sameListKind = (m: ListMarker) =>
    m.ordered === firstMarker.ordered &&
    (!m.ordered || m.delim === firstMarker.delim)

  while (index < lines.length) {
    const line = lines[index]!
    if (line.trim().length === 0) {
      let look = index + 1
      while (look < lines.length && lines[look]!.trim().length === 0) look++
      if (look < lines.length) {
        const nextMarker = parseListMarker(lines[look]!)
        if (
          nextMarker &&
          Math.abs(nextMarker.indent - baseIndent) <= 1 &&
          sameListKind(nextMarker)
        ) {
          index = look
          continue
        }
      }
      break
    }

    const marker = parseListMarker(line)
    if (
      !marker ||
      Math.abs(marker.indent - baseIndent) > 1 ||
      !sameListKind(marker)
    ) {
      break
    }

    const itemLines: string[] = [marker.rest]
    index++

    while (index < lines.length) {
      const sub = lines[index]!
      if (sub.trim().length === 0) {
        let look = index + 1
        while (look < lines.length && lines[look]!.trim().length === 0) look++
        if (
          look < lines.length &&
          leadingIndentWidth(lines[look]!) >= marker.contentIndent
        ) {
          itemLines.push('')
          index = look
          continue
        }
        break
      }

      const subSpaces = leadingIndentWidth(sub)
      const subMarker = parseListMarker(sub)
      if (subMarker) {
        if (subMarker.indent > baseIndent + 1) {
          const drop = Math.min(subSpaces, marker.contentIndent)
          itemLines.push(stripLeadingSpaces(sub, drop))
          index++
          continue
        }
        break
      }

      if (subSpaces >= marker.contentIndent) {
        itemLines.push(stripLeadingSpaces(sub, marker.contentIndent))
        index++
        continue
      }

      if (isBlockStarter(lines, index)) {
        break
      }

      // Lazy continuation line
      itemLines.push(sub.trimStart())
      index++
    }

    const itemBlocks = parseBlocks(itemLines, ctx)
    items.push({
      checked: marker.checked,
      blocks:
        itemBlocks.length > 0
          ? itemBlocks
          : [{ type: 'paragraph', inlines: [{ type: 'text', value: '' }] }],
    })
  }

  return firstMarker.ordered
    ? {
        block: { type: 'orderedList', start: firstMarker.number, items },
        nextIndex: index,
      }
    : { block: { type: 'unorderedList', items }, nextIndex: index }
}

// ── Tables ───────────────────────────────────────────────────────────────────

function parseTableDelimiterRow(
  line: string
): MarkdownTableAlignment[] | undefined {
  const trimmed = line.trim()
  if (!trimmed.includes('|') || !trimmed.includes('-')) return undefined
  const rawCells = splitRawTableCells(trimmed)
  if (rawCells.length === 0) return undefined
  const alignments: MarkdownTableAlignment[] = []
  for (const rawCell of rawCells) {
    const cell = rawCell.trim()
    const leftColon = cell.startsWith(':')
    const rightColon = cell.endsWith(':')
    const core = cell.replace(/^:+|:+$/g, '')
    // GFM permits 1+ dashes per column (e.g. `|-|`, `| :- | -: |`)
    if (core.length < 1 || !/^-+$/.test(core)) return undefined
    if (leftColon && rightColon) alignments.push('center')
    else if (rightColon) alignments.push('right')
    else alignments.push('left')
  }
  return alignments
}

function isPipeBorderedRow(line: string): boolean {
  const trimmed = line.trim()
  return trimmed.length >= 2 && trimmed.startsWith('|') && trimmed.endsWith('|')
}

function splitTableRow(line: string, columnCount: number): string[] {
  const cells = splitRawTableCells(line.trim()).map(c => c.trim())
  while (cells.length < columnCount) cells.push('')
  return cells.slice(0, columnCount)
}

function splitRawTableCells(trimmed: string): string[] {
  let slice = trimmed
  if (slice.startsWith('|')) slice = slice.slice(1)
  if (slice.endsWith('|') && !slice.endsWith('\\|')) slice = slice.slice(0, -1)

  const cells: string[] = []
  let current = ''
  let inCode = false
  for (let i = 0; i < slice.length; i++) {
    const ch = slice[i]!
    if (ch === '\\' && i + 1 < slice.length && slice[i + 1] === '|') {
      current += '|'
      i++
      continue
    }
    if (ch === '`') {
      inCode = !inCode
      current += ch
    } else if (ch === '|' && !inCode) {
      cells.push(current)
      current = ''
    } else {
      current += ch
    }
  }
  cells.push(current)
  return cells
}

// ── Pass 3: Inline parser (CommonMark delimiters + GFM) ──────────────────────

type InlineToken =
  | { kind: 'inline'; node: MarkdownInline }
  | {
      kind: 'delim'
      marker: string
      count: number
      origCount: number
      canOpen: boolean
      canClose: boolean
    }

function parseInlines(
  input: string,
  ctx: ParseContext,
  insideLink = false
): MarkdownInline[] {
  const tokens: InlineToken[] = []
  let buffer = ''
  let i = 0
  const len = input.length

  const flush = () => {
    if (buffer) {
      tokens.push({ kind: 'inline', node: { type: 'text', value: buffer } })
      buffer = ''
    }
  }

  while (i < len) {
    const ch = input[i]!

    // Hard break sentinel from paragraph joining
    if (ch === '\uE000') {
      flush()
      tokens.push({ kind: 'inline', node: { type: 'hardBreak' } })
      i++
      continue
    }

    // Soft break
    if (ch === '\n') {
      flush()
      tokens.push({ kind: 'inline', node: { type: 'softBreak' } })
      i++
      continue
    }

    // Backslash escape for ASCII punctuation
    if (ch === '\\' && i + 1 < len && ESCAPABLE_PUNCT.includes(input[i + 1]!)) {
      buffer += input[i + 1]!
      i += 2
      continue
    }

    // Inline code span
    if (ch === '`') {
      let tickLen = 0
      while (i + tickLen < len && input[i + tickLen] === '`') tickLen++
      const closeIdx = findClosingBackticks(input, i + tickLen, tickLen)
      if (closeIdx !== -1) {
        flush()
        let literal = input
          .slice(i + tickLen, closeIdx)
          .replaceAll('\uE000', ' ')
          .replaceAll('\n', ' ')
        if (
          literal.length >= 2 &&
          literal.startsWith(' ') &&
          literal.endsWith(' ') &&
          !/^ +$/.test(literal)
        ) {
          literal = literal.slice(1, -1)
        }
        tokens.push({ kind: 'inline', node: { type: 'code', value: literal } })
        i = closeIdx + tickLen
        continue
      }
      buffer += '`'.repeat(tickLen)
      i += tickLen
      continue
    }

    // <br> / <br/> / <br /> or angle-bracket autolink
    if (ch === '<') {
      const brMatch = /^<br\s*\/?>/i.exec(input.slice(i))
      if (brMatch) {
        flush()
        tokens.push({ kind: 'inline', node: { type: 'hardBreak' } })
        i += brMatch[0].length
        continue
      }
      if (!insideLink) {
        const auto = parseAngleAutolink(input, i)
        if (auto) {
          flush()
          tokens.push({
            kind: 'inline',
            node: {
              type: 'link',
              label: [{ type: 'text', value: auto.display }],
              url: auto.url,
            },
          })
          i = auto.nextIndex
          continue
        }
      }
    }

    // HTML entity (&amp;, &#123;, &#x1F600;)
    if (ch === '&') {
      const ent = decodeEntityAt(input, i)
      if (ent) {
        buffer += ent.value
        i = ent.nextIndex
        continue
      }
    }

    // Image ![alt](url) or ![alt][ref]
    if (ch === '!' && i + 1 < len && input[i + 1] === '[') {
      const parsed = parseLinkOrRef(input, i + 1, ctx)
      if (parsed) {
        flush()
        const altInlines = parseInlines(parsed.labelRaw, ctx, true)
        const alt = extractPlainText(altInlines)
        tokens.push({
          kind: 'inline',
          node: {
            type: 'image',
            alt,
            url: safeImageUrl(parsed.destination),
            title: parsed.title,
          },
        })
        i = parsed.nextIndex
        continue
      }
    }

    // Footnote ref [^id] or Link [label](url) / [label][ref]
    if (ch === '[') {
      if (input[i + 1] === '^') {
        const fnRef = parseFootnoteRef(input, i, ctx)
        if (fnRef) {
          flush()
          tokens.push({
            kind: 'inline',
            node: { type: 'footnoteRef', id: fnRef.id, index: fnRef.index },
          })
          i = fnRef.nextIndex
          continue
        }
      }
      if (!insideLink) {
        const parsed = parseLinkOrRef(input, i, ctx)
        if (parsed) {
          flush()
          const label = parseInlines(parsed.labelRaw, ctx, true)
          tokens.push({
            kind: 'inline',
            node: {
              type: 'link',
              label,
              url: safeLinkUrl(parsed.destination),
              title: parsed.title,
            },
          })
          i = parsed.nextIndex
          continue
        }
      }
    }

    // Delimiter runs (*, _, ~)
    if (ch === '*' || ch === '_' || ch === '~') {
      let runLen = 0
      while (i + runLen < len && input[i + runLen] === ch) runLen++

      if (ch === '~') {
        if (runLen === 2) {
          flush()
          const prev = i > 0 ? input[i - 1]! : ' '
          const next = i + runLen < len ? input[i + runLen]! : ' '
          const { canOpen, canClose } = delimiterFlanking(ch, prev, next)
          tokens.push({
            kind: 'delim',
            marker: ch,
            count: runLen,
            origCount: runLen,
            canOpen,
            canClose,
          })
          i += runLen
          continue
        }
        buffer += '~'.repeat(runLen)
        i += runLen
        continue
      }

      const prev = i > 0 ? input[i - 1]! : ' '
      const next = i + runLen < len ? input[i + runLen]! : ' '
      const { canOpen, canClose } = delimiterFlanking(ch, prev, next)
      if (canOpen || canClose) {
        flush()
        tokens.push({
          kind: 'delim',
          marker: ch,
          count: runLen,
          origCount: runLen,
          canOpen,
          canClose,
        })
      } else {
        buffer += ch.repeat(runLen)
      }
      i += runLen
      continue
    }

    // GFM bare URL / email autolink
    if (!insideLink) {
      const bare = tryParseBareAutolink(input, i)
      if (bare) {
        flush()
        tokens.push({
          kind: 'inline',
          node: {
            type: 'link',
            label: [{ type: 'text', value: bare.display }],
            url: bare.url,
          },
        })
        i = bare.nextIndex
        continue
      }
    }

    buffer += ch
    i++
  }

  flush()
  return resolveDelimiters(tokens)
}

function delimiterFlanking(
  marker: string,
  prev: string,
  next: string
): { canOpen: boolean; canClose: boolean } {
  const prevWs = isWhitespaceChar(prev)
  const nextWs = isWhitespaceChar(next)
  const prevPunct = isUnicodePunct(prev)
  const nextPunct = isUnicodePunct(next)

  const leftFlanking = !nextWs && (!nextPunct || prevWs || prevPunct)
  const rightFlanking = !prevWs && (!prevPunct || nextWs || nextPunct)

  if (marker === '_') {
    return {
      canOpen: leftFlanking && (!rightFlanking || prevPunct),
      canClose: rightFlanking && (!leftFlanking || nextPunct),
    }
  }
  return { canOpen: leftFlanking, canClose: rightFlanking }
}

function isWhitespaceChar(ch: string): boolean {
  return /\s/.test(ch) || ch === '\uE000'
}

function isUnicodePunct(ch: string): boolean {
  return /[\p{P}\p{S}]/u.test(ch)
}

function resolveDelimiters(tokens: InlineToken[]): MarkdownInline[] {
  // Match closing delimiters left-to-right against nearest valid opener.
  const list = [...tokens]
  let closerIdx = 0

  while (closerIdx < list.length) {
    const closer = list[closerIdx]!
    if (closer.kind !== 'delim' || !closer.canClose || closer.count <= 0) {
      closerIdx++
      continue
    }

    let openerIdx = -1
    for (let j = closerIdx - 1; j >= 0; j--) {
      const cand = list[j]!
      if (cand.kind !== 'delim' || !cand.canOpen || cand.count <= 0) continue
      if (cand.marker !== closer.marker) continue

      // CommonMark rule of 3 for interior flanking runs
      if (
        (closer.canOpen || cand.canClose) &&
        closer.origCount % 3 !== 0 &&
        (cand.origCount + closer.origCount) % 3 === 0
      ) {
        continue
      }
      openerIdx = j
      break
    }

    if (openerIdx === -1) {
      closerIdx++
      continue
    }

    const opener = list[openerIdx] as Extract<InlineToken, { kind: 'delim' }>
    const useCount =
      closer.marker === '~' ? 2 : opener.count >= 2 && closer.count >= 2 ? 2 : 1

    const innerTokens = list.slice(openerIdx + 1, closerIdx)
    const innerInlines = tokensToInlines(innerTokens)

    const wrapped: MarkdownInline =
      closer.marker === '~'
        ? { type: 'strikethrough', children: innerInlines }
        : useCount === 2
          ? { type: 'strong', children: innerInlines }
          : { type: 'emphasis', children: innerInlines }

    opener.count -= useCount
    closer.count -= useCount

    const replacement: InlineToken[] = []
    if (opener.count > 0) replacement.push(opener)
    replacement.push({ kind: 'inline', node: wrapped })
    if (closer.count > 0) replacement.push(closer)

    list.splice(openerIdx, closerIdx - openerIdx + 1, ...replacement)
    closerIdx = openerIdx + (opener.count > 0 ? 2 : 1)
  }

  return tokensToInlines(list)
}

function tokensToInlines(tokens: InlineToken[]): MarkdownInline[] {
  const out: MarkdownInline[] = []
  for (const tok of tokens) {
    const node: MarkdownInline =
      tok.kind === 'inline'
        ? tok.node
        : { type: 'text', value: tok.marker.repeat(tok.count) }
    if (node.type === 'text' && !node.value) continue
    const prev = out[out.length - 1]
    if (node.type === 'text' && prev?.type === 'text') {
      prev.value += node.value
    } else {
      out.push(node)
    }
  }
  return out
}

function findClosingBackticks(
  input: string,
  start: number,
  length: number
): number {
  let i = start
  while (i < input.length) {
    if (input[i] === '`') {
      let run = 0
      while (i + run < input.length && input[i + run] === '`') run++
      if (run === length) return i
      i += run
    } else {
      i++
    }
  }
  return -1
}

function skipInlineCode(input: string, index: number): number {
  let tickLen = 0
  while (index + tickLen < input.length && input[index + tickLen] === '`') {
    tickLen++
  }
  const close = findClosingBackticks(input, index + tickLen, tickLen)
  return close === -1 ? -1 : close + tickLen
}

function parseLinkOrRef(
  input: string,
  bracketStart: number,
  ctx: ParseContext
):
  | {
      labelRaw: string
      destination: string
      title?: string
      nextIndex: number
    }
  | undefined {
  let depth = 0
  let i = bracketStart
  let labelEnd = -1

  while (i < input.length) {
    const ch = input[i]!
    if (ch === '\\') {
      i += 2
      continue
    }
    if (ch === '`') {
      const skip = skipInlineCode(input, i)
      if (skip !== -1) {
        i = skip
        continue
      }
    }
    if (ch === '[') depth++
    else if (ch === ']') {
      depth--
      if (depth === 0) {
        labelEnd = i
        break
      }
    }
    i++
  }
  if (labelEnd === -1) return undefined
  const labelRaw = input.slice(bracketStart + 1, labelEnd)

  // 1. Inline link: [label](destination "title")
  if (input[labelEnd + 1] === '(') {
    const inline = parseInlineDestination(input, labelEnd + 2)
    if (inline) {
      return {
        labelRaw,
        destination: inline.destination,
        title: inline.title,
        nextIndex: inline.nextIndex,
      }
    }
  }

  // 2. Full or collapsed reference link: [label][ref] or [label][]
  if (input[labelEnd + 1] === '[') {
    let refEnd = -1
    for (let j = labelEnd + 2; j < input.length; j++) {
      if (input[j] === '\\') {
        j++
        continue
      }
      if (input[j] === '[') break
      if (input[j] === ']') {
        refEnd = j
        break
      }
    }
    if (refEnd !== -1) {
      const refRaw = input.slice(labelEnd + 2, refEnd)
      const key = normalizeRefLabel(refRaw || labelRaw)
      const def = ctx.linkDefs.get(key)
      if (def) {
        return {
          labelRaw,
          destination: def.url,
          title: def.title,
          nextIndex: refEnd + 1,
        }
      }
    }
  }

  // 3. Shortcut reference link: [label]
  const shortcutKey = normalizeRefLabel(labelRaw)
  const def = ctx.linkDefs.get(shortcutKey)
  if (def && input[labelEnd + 1] !== '[') {
    return {
      labelRaw,
      destination: def.url,
      title: def.title,
      nextIndex: labelEnd + 1,
    }
  }

  return undefined
}

function parseInlineDestination(
  input: string,
  start: number
): { destination: string; title?: string; nextIndex: number } | undefined {
  let cursor = start
  const len = input.length
  while (cursor < len && (input[cursor] === ' ' || input[cursor] === '\t')) {
    cursor++
  }
  if (cursor >= len) return undefined

  let destination = ''
  if (input[cursor] === '<') {
    cursor++
    while (cursor < len && input[cursor] !== '>' && input[cursor] !== '\n') {
      destination += input[cursor]!
      cursor++
    }
    if (cursor >= len || input[cursor] !== '>') return undefined
    cursor++
  } else {
    let parenDepth = 0
    while (cursor < len) {
      const ch = input[cursor]!
      if (ch === '\\' && cursor + 1 < len) {
        destination += input[cursor + 1]!
        cursor += 2
        continue
      }
      if (/\s/.test(ch)) break
      if (ch === '(') {
        parenDepth++
        destination += ch
      } else if (ch === ')') {
        if (parenDepth === 0) break
        parenDepth--
        destination += ch
      } else {
        destination += ch
      }
      cursor++
    }
  }

  while (cursor < len && (input[cursor] === ' ' || input[cursor] === '\t')) {
    cursor++
  }

  let title: string | undefined
  if (cursor < len && (input[cursor] === '"' || input[cursor] === "'")) {
    const quote = input[cursor]!
    cursor++
    let buf = ''
    while (cursor < len && input[cursor] !== quote) {
      if (input[cursor] === '\\' && cursor + 1 < len) {
        buf += input[cursor + 1]!
        cursor += 2
        continue
      }
      buf += input[cursor]!
      cursor++
    }
    if (cursor >= len || input[cursor] !== quote) return undefined
    title = buf
    cursor++
    while (cursor < len && (input[cursor] === ' ' || input[cursor] === '\t')) {
      cursor++
    }
  }

  if (cursor >= len || input[cursor] !== ')') return undefined
  return { destination, title, nextIndex: cursor + 1 }
}

function parseFootnoteRef(
  input: string,
  start: number,
  ctx: ParseContext
): { id: string; index: number; nextIndex: number } | undefined {
  const close = input.indexOf(']', start + 2)
  if (close <= start + 2) return undefined
  const rawId = input.slice(start + 2, close)
  if (/[\s[\]]/.test(rawId)) return undefined
  const key = normalizeRefLabel(rawId)
  if (!ctx.footnoteDefs.has(key)) return undefined
  let index = ctx.footnoteIndex.get(key)
  if (index === undefined) {
    index = ctx.footnoteOrder.length + 1
    ctx.footnoteOrder.push(key)
    ctx.footnoteIndex.set(key, index)
  }
  return { id: key, index, nextIndex: close + 1 }
}

function parseAngleAutolink(
  input: string,
  start: number
): { display: string; url: string; nextIndex: number } | undefined {
  let cursor = start + 1
  while (
    cursor < input.length &&
    input[cursor] !== '>' &&
    !/\s/.test(input[cursor]!)
  ) {
    cursor++
  }
  if (cursor >= input.length || input[cursor] !== '>') return undefined
  const raw = input.slice(start + 1, cursor)
  const url = safeLinkUrl(raw)
  if (url) return { display: raw, url, nextIndex: cursor + 1 }
  if (
    /^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$/.test(
      raw
    )
  ) {
    return { display: raw, url: `mailto:${raw}`, nextIndex: cursor + 1 }
  }
  return undefined
}

function tryParseBareAutolink(
  input: string,
  start: number
): { display: string; url: string; nextIndex: number } | undefined {
  const prev = start > 0 ? input[start - 1]! : ''
  if (prev && /[A-Za-z0-9_@/]/.test(prev)) return undefined

  const rest = input.slice(start)

  // Bare http(s):// or www. URL
  const urlMatch = /^(?:https?:\/\/|www\.)[^\s<>\uE000]+/i.exec(rest)
  if (urlMatch) {
    let raw = urlMatch[0]
    raw = trimAutolinkTrailing(raw)
    if (raw.length < 8) return undefined
    const candidate = raw.toLowerCase().startsWith('www.')
      ? `https://${raw}`
      : raw
    if (!/^https?:\/\/[^/\s]+\.[^/\s]+/i.test(candidate)) return undefined
    const safe = safeLinkUrl(candidate)
    if (!safe) return undefined
    return { display: raw, url: safe, nextIndex: start + raw.length }
  }

  // Bare email address
  const emailMatch =
    /^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+/.exec(rest)
  if (emailMatch) {
    const raw = emailMatch[0].replace(/[._+-]+$/, '')
    if (!raw.includes('.') || raw.endsWith('.')) return undefined
    return { display: raw, url: `mailto:${raw}`, nextIndex: start + raw.length }
  }

  return undefined
}

function trimAutolinkTrailing(raw: string): string {
  let out = raw
  while (out.length > 0) {
    const last = out[out.length - 1]!
    if ('.,;:!?*_\'~"'.includes(last)) {
      out = out.slice(0, -1)
      continue
    }
    if (last === ')') {
      const opens = (out.match(/\(/g) ?? []).length
      const closes = (out.match(/\)/g) ?? []).length
      if (closes > opens) {
        out = out.slice(0, -1)
        continue
      }
    }
    if (last === ']') {
      const opens = (out.match(/\[/g) ?? []).length
      const closes = (out.match(/\]/g) ?? []).length
      if (closes > opens) {
        out = out.slice(0, -1)
        continue
      }
    }
    break
  }
  return out
}

function decodeEntityAt(
  input: string,
  start: number
): { value: string; nextIndex: number } | undefined {
  const semi = input.indexOf(';', start + 2)
  if (semi === -1 || semi - start > 12) return undefined
  const body = input.slice(start + 1, semi)
  if (body.startsWith('#x') || body.startsWith('#X')) {
    const hex = body.slice(2)
    if (!/^[0-9a-fA-F]{1,6}$/.test(hex)) return undefined
    const cp = Number.parseInt(hex, 16)
    return { value: safeCodePoint(cp), nextIndex: semi + 1 }
  }
  if (body.startsWith('#')) {
    const dec = body.slice(1)
    if (!/^[0-9]{1,7}$/.test(dec)) return undefined
    const cp = Number.parseInt(dec, 10)
    return { value: safeCodePoint(cp), nextIndex: semi + 1 }
  }
  const named = NAMED_ENTITIES[body.toLowerCase()]
  if (named !== undefined) {
    return { value: named, nextIndex: semi + 1 }
  }
  return undefined
}

function safeCodePoint(cp: number): string {
  if (cp <= 0 || cp > 0x10ffff || (cp >= 0xd800 && cp <= 0xdfff)) {
    return '\uFFFD'
  }
  return String.fromCodePoint(cp)
}

function unescapeBackslashes(text: string): string {
  let out = ''
  for (let i = 0; i < text.length; i++) {
    if (
      text[i] === '\\' &&
      i + 1 < text.length &&
      ESCAPABLE_PUNCT.includes(text[i + 1]!)
    ) {
      out += text[i + 1]!
      i++
    } else {
      out += text[i]!
    }
  }
  return out
}

function extractPlainText(inlines: MarkdownInline[]): string {
  return inlines
    .map(inline => {
      switch (inline.type) {
        case 'text':
        case 'code':
          return inline.value
        case 'image':
          return inline.alt
        case 'softBreak':
        case 'hardBreak':
          return ' '
        case 'footnoteRef':
          return `[${inline.index}]`
        case 'strong':
        case 'emphasis':
        case 'strikethrough':
          return extractPlainText(inline.children)
        case 'link':
          return extractPlainText(inline.label)
      }
    })
    .join('')
}

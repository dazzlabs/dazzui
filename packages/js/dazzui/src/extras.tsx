import { Fragment, type ReactNode } from 'react'
import { Code, CodeBlock } from './components/code'
import {
  parseMarkdown,
  type MarkdownAlertKind,
  type MarkdownBlock,
  type MarkdownInline,
} from './markdown-parser'

const ALERT_LABELS: Record<MarkdownAlertKind, string> = {
  note: 'Note',
  tip: 'Tip',
  important: 'Important',
  warning: 'Warning',
  caution: 'Caution',
}

export interface MarkdownProps {
  source: string
  /** Long-form typography. Set lang here or inherit it from the document. */
  reading?: boolean
  lang?: string
  /** Tighter spacing and scale for embedded surfaces (cards, popovers). */
  compact?: boolean
  /** Render a copy button on fenced and indented code blocks. */
  copyableCode?: boolean
  /** Treat single newlines inside paragraphs as hard line breaks. */
  breaks?: boolean
  /** Optional custom handler invoked when a safe external link is clicked. */
  onOpenLink?: (href: string) => void
}

/** Read-only CommonMark + GFM renderer. Never interprets raw HTML. */
export function Markdown({
  source,
  reading = false,
  lang,
  compact = false,
  copyableCode = true,
  breaks = false,
  onOpenLink,
}: MarkdownProps) {
  const doc = parseMarkdown(source)
  const opts: RenderOptions = { copyableCode, breaks, onOpenLink }

  return (
    <article
      className="dz-markdown"
      data-width={reading ? 'reading' : undefined}
      data-density={compact ? 'compact' : undefined}
      lang={lang}
    >
      {doc.blocks.map((block, i) => renderBlock(block, i, opts))}
      {doc.footnotes.length > 0 ? (
        <section className="dz-markdown-footnotes" aria-label="Footnotes">
          <ol>
            {doc.footnotes.map(fn => (
              <li key={fn.id} value={fn.index}>
                {fn.blocks.map((block, i) => renderBlock(block, i, opts))}
              </li>
            ))}
          </ol>
        </section>
      ) : null}
    </article>
  )
}

interface RenderOptions {
  copyableCode: boolean
  breaks: boolean
  onOpenLink?: (href: string) => void
}

function renderBlock(
  block: MarkdownBlock,
  key: number,
  opts: RenderOptions
): ReactNode {
  switch (block.type) {
    case 'heading': {
      const content = renderInlines(block.inlines, opts)
      switch (block.level) {
        case 1:
          return <h1 key={key}>{content}</h1>
        case 2:
          return <h2 key={key}>{content}</h2>
        case 3:
          return <h3 key={key}>{content}</h3>
        case 4:
          return <h4 key={key}>{content}</h4>
        case 5:
          return <h5 key={key}>{content}</h5>
        default:
          return <h6 key={key}>{content}</h6>
      }
    }
    case 'paragraph':
      return <p key={key}>{renderInlines(block.inlines, opts)}</p>
    case 'codeBlock':
      return (
        <CodeBlock
          key={key}
          code={block.code}
          language={block.language}
          wrap
          copyable={opts.copyableCode}
        />
      )
    case 'blockQuote':
      if (block.alert) {
        return (
          <div
            key={key}
            className="dz-markdown-alert"
            data-alert={block.alert}
            role="note"
          >
            <div className="dz-markdown-alert__title">
              {ALERT_LABELS[block.alert]}
            </div>
            <div className="dz-markdown-alert__body">
              {block.blocks.map((inner, idx) => renderBlock(inner, idx, opts))}
            </div>
          </div>
        )
      }
      return (
        <blockquote key={key}>
          {block.blocks.map((inner, idx) => renderBlock(inner, idx, opts))}
        </blockquote>
      )
    case 'unorderedList': {
      const isTask = block.items.some(item => item.checked !== undefined)
      return (
        <ul key={key} className={isTask ? 'dz-markdown-tasks' : undefined}>
          {block.items.map((item, idx) => (
            <li
              key={idx}
              className={
                item.checked !== undefined ? 'dz-markdown-task' : undefined
              }
            >
              {renderListItem(item.checked, item.blocks, opts)}
            </li>
          ))}
        </ul>
      )
    }
    case 'orderedList':
      return (
        <ol key={key} start={block.start === 1 ? undefined : block.start}>
          {block.items.map((item, idx) => (
            <li
              key={idx}
              className={
                item.checked !== undefined ? 'dz-markdown-task' : undefined
              }
            >
              {renderListItem(item.checked, item.blocks, opts)}
            </li>
          ))}
        </ol>
      )
    case 'table':
      return (
        <div key={key} className="dz-markdown-table">
          <table>
            <thead>
              <tr>
                {block.headers.map((cell, c) => (
                  <th
                    key={c}
                    scope="col"
                    style={
                      block.alignments[c] && block.alignments[c] !== 'left'
                        ? { textAlign: block.alignments[c] }
                        : undefined
                    }
                  >
                    {renderInlines(cell, opts)}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {block.rows.map((row, r) => (
                <tr key={r}>
                  {row.map((cell, c) => (
                    <td
                      key={c}
                      style={
                        block.alignments[c] && block.alignments[c] !== 'left'
                          ? { textAlign: block.alignments[c] }
                          : undefined
                      }
                    >
                      {renderInlines(cell, opts)}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )
    case 'thematicBreak':
      return <hr key={key} />
  }
}

function renderListItem(
  checked: boolean | undefined,
  blocks: MarkdownBlock[],
  opts: RenderOptions
): ReactNode {
  if (checked === undefined) {
    if (blocks.length === 1 && blocks[0]!.type === 'paragraph') {
      return renderInlines(blocks[0]!.inlines, opts)
    }
    return blocks.map((b, i) => renderBlock(b, i, opts))
  }

  const first = blocks[0]
  const rest = blocks.slice(1)
  return (
    <>
      <label className="dz-markdown-task__label">
        <input type="checkbox" checked={checked} disabled />
        <span>
          {first?.type === 'paragraph'
            ? renderInlines(first.inlines, opts)
            : first
              ? renderBlock(first, 0, opts)
              : null}
        </span>
      </label>
      {rest.map((b, i) => renderBlock(b, i + 1, opts))}
    </>
  )
}

function renderInlines(
  inlines: MarkdownInline[],
  opts: RenderOptions
): ReactNode {
  return inlines.map((inline, i) => {
    switch (inline.type) {
      case 'text':
        return <Fragment key={i}>{inline.value}</Fragment>
      case 'softBreak':
        return opts.breaks ? (
          <br key={i} />
        ) : (
          <Fragment key={i}>{'\n'}</Fragment>
        )
      case 'hardBreak':
        return <br key={i} />
      case 'code':
        return <Code key={i}>{inline.value}</Code>
      case 'strong':
        return <strong key={i}>{renderInlines(inline.children, opts)}</strong>
      case 'emphasis':
        return <em key={i}>{renderInlines(inline.children, opts)}</em>
      case 'strikethrough':
        return <del key={i}>{renderInlines(inline.children, opts)}</del>
      case 'link': {
        const label = renderInlines(inline.label, opts)
        if (!inline.url) return <Fragment key={i}>{label}</Fragment>
        const href = inline.url
        return (
          <a
            key={i}
            href={href}
            title={inline.title}
            target={href.startsWith('mailto:') ? undefined : '_blank'}
            rel={href.startsWith('mailto:') ? undefined : 'noopener noreferrer'}
            onClick={
              opts.onOpenLink
                ? event => {
                    event.preventDefault()
                    opts.onOpenLink?.(href)
                  }
                : undefined
            }
          >
            {label}
          </a>
        )
      }
      case 'image':
        if (!inline.url) {
          return (
            <span key={i} className="dz-markdown-image-fallback">
              {inline.alt || 'image'}
            </span>
          )
        }
        return (
          <img
            key={i}
            src={inline.url}
            alt={inline.alt}
            title={inline.title}
            loading="lazy"
          />
        )
      case 'footnoteRef':
        return (
          <sup key={i} className="dz-markdown-fn-ref">
            [{inline.index}]
          </sup>
        )
    }
  })
}

export interface DiffRow {
  old?: string
  new?: string
}
export function DiffViewer({
  rows,
  layout = 'unified',
}: {
  rows: readonly DiffRow[]
  layout?: 'unified' | 'split'
}) {
  let left = 0,
    right = 0
  function line(
    text: string | undefined,
    n: number,
    change: 'add' | 'remove' | 'same'
  ) {
    const tone = text === undefined ? 'same' : change
    return (
      <div data-change={tone}>
        <span>{text === undefined ? '' : n}</span>
        <span>{tone === 'add' ? '+' : tone === 'remove' ? '−' : ' '}</span>
        <code>{text}</code>
      </div>
    )
  }
  return (
    <div className="dz-diff" data-layout={layout}>
      {rows.map((row, i) => {
        if (row.old === undefined && row.new === undefined) return null
        if (row.old !== undefined) left++
        if (row.new !== undefined) right++
        const same = row.old === row.new
        const split = layout === 'split'
        return (
          <div key={i}>
            {(split || (!same && row.old !== undefined)) &&
              line(row.old, left, same ? 'same' : 'remove')}
            {(split || row.new !== undefined) &&
              line(row.new, right, same ? 'same' : 'add')}
          </div>
        )
      })}
    </div>
  )
}

export interface TimelineItem {
  time: string
  title: string
  tone?: 'neutral' | 'success' | 'danger'
}
export function Timeline({ items }: { items: readonly TimelineItem[] }) {
  return (
    <ol className="dz-timeline">
      {items.map(({ title, time, tone = 'neutral' }, i) => (
        <li key={i} data-tone={tone}>
          <time>{time}</time>
          <span>{title}</span>
        </li>
      ))}
    </ol>
  )
}

export function Sparkline({ samples }: { samples: readonly number[] }) {
  const values = samples.filter(Number.isFinite)
  if (!values.length) return null
  let lo = Infinity,
    hi = -Infinity
  for (const v of values) {
    lo = Math.min(lo, v)
    hi = Math.max(hi, v)
  }
  const points =
    values.length === 1
      ? '0,16 100,16'
      : values
          .map((v, i) =>
            [
              (100 * i) / (values.length - 1),
              hi === lo ? 16 : 2 + (28 * (hi - v)) / (hi - lo),
            ].join(',')
          )
          .join(' ')
  return (
    <svg
      viewBox="0 0 100 32"
      preserveAspectRatio="none"
      className="dz-sparkline"
      role="img"
      aria-label={'Trend: ' + values.join(', ')}
    >
      <polyline
        points={points}
        vectorEffect="non-scaling-stroke"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinejoin="round"
      />
    </svg>
  )
}

export interface StatProps {
  label: string
  value: string
  change: number
  samples?: readonly number[]
}
export function Stat({ label, value, change, samples = [] }: StatProps) {
  return (
    <div
      className="dz-stat"
      data-tone={change > 0 ? 'success' : change < 0 ? 'danger' : 'neutral'}
    >
      <span>{label}</span>
      <div>
        <strong>{value}</strong>
        <span>
          {change === 0 ? '' : change > 0 ? '↑ ' : '↓ '}
          {Math.abs(change)}%
        </span>
      </div>
      <Sparkline samples={samples} />
    </div>
  )
}

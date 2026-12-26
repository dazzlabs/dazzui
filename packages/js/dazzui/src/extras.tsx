import type { ReactNode } from 'react'
import { CodeBlock } from './components/code'

/** Read-only block subset. Never interpret raw HTML or fetch remote resources. */
export function Markdown({
  source,
  reading = false,
  lang,
}: {
  source: string
  /** Long-form typography. Set lang here or inherit it from the document. */
  reading?: boolean
  lang?: string
}) {
  const lines = source.replaceAll('\r\n', '\n').split('\n')
  const blocks: ReactNode[] = []
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i]!
    const key = i
    if (line.startsWith('```')) {
      const code: string[] = []
      while (++i < lines.length && !lines[i]!.startsWith('```'))
        code.push(lines[i]!)
      blocks.push(
        <CodeBlock
          key={key}
          code={code.join('\n')}
          language={line.slice(3)}
          wrap
        />
      )
    } else if (line.startsWith('# '))
      blocks.push(<h2 key={key}>{line.slice(2)}</h2>)
    else if (line.startsWith('> '))
      blocks.push(<blockquote key={key}>{line.slice(2)}</blockquote>)
    else if (/^- \[[ x]\] /i.test(line))
      blocks.push(
        <label key={key}>
          <input type="checkbox" checked={line[3] !== ' '} disabled />
          {line.slice(6)}
        </label>
      )
    else if (line.startsWith('|')) {
      const rows: string[][] = []
      while (true) {
        const cells = lines[i]!.replace(/^\|+|\|+$/g, '')
          .split('|')
          .map(s => s.trim())
        if (
          i !== key + 1 ||
          !cells.every(s => s.includes('-') && /^[-:]+$/.test(s))
        )
          rows.push(cells)
        if (!lines[i + 1]?.startsWith('|')) break
        i++
      }
      blocks.push(
        <table key={key}>
          <tbody>
            {rows.map((row, r) => (
              <tr key={r}>
                {row.map((cell, c) =>
                  r === 0 ? (
                    <th key={c} scope="col">
                      {cell}
                    </th>
                  ) : (
                    <td key={c}>{cell}</td>
                  )
                )}
              </tr>
            ))}
          </tbody>
        </table>
      )
    } else if (line) blocks.push(<p key={key}>{line}</p>)
  }
  return (
    <article
      className="dz-markdown"
      data-width={reading ? 'reading' : undefined}
      lang={lang}
    >
      {blocks}
    </article>
  )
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

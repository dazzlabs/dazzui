import { Badge, Code, type Tint } from '@dazzlabs/dazzui'
import { getMessages, type Locale } from '@/lib/i18n'
import type { ConformanceTier, PlatformEntry } from '@/lib/platforms-data'

function tierTint(tier: ConformanceTier): Tint {
  switch (tier) {
    case 'reference':
      return 'primary'
    case 'verified':
      return 'success'
    case 'native-color':
      return 'info'
    case 'initial':
      return 'warning'
  }
}

export function PlatformTable({
  locale,
  captionId,
  caption,
  entries,
}: {
  locale: Locale
  captionId: string
  caption: string
  entries: readonly PlatformEntry[]
}) {
  const headers = getMessages(locale).platformsPage.tableHeaders

  return (
    <div
      tabIndex={0}
      role="region"
      aria-labelledby={captionId}
      className="responsive-table-wrap"
    >
      <table className="responsive-table">
        <caption id={captionId} className="sr-only">
          {caption}
        </caption>
        <thead>
          <tr>
            <th scope="col">{headers.platform}</th>
            <th scope="col">{headers.packageName}</th>
            <th scope="col">{headers.language}</th>
            <th scope="col">{headers.strategy}</th>
            <th scope="col">{headers.conformance}</th>
            <th scope="col">{headers.path}</th>
          </tr>
        </thead>
        <tbody>
          {entries.map(entry => (
            <tr key={entry.id}>
              <th scope="row">{entry.toolkit}</th>
              <td data-label={headers.packageName}>
                <Code>{entry.packageName}</Code>
              </td>
              <td data-label={headers.language}>
                <Badge variant="outlined" tint="neutral" size="small">
                  {entry.language}
                </Badge>
              </td>
              <td data-label={headers.strategy} className="text-fg-secondary">
                {entry.strategy[locale]}
              </td>
              <td data-label={headers.conformance}>
                <Badge
                  variant="tinted"
                  tint={tierTint(entry.conformanceTier)}
                  size="small"
                >
                  {entry.conformanceLabel[locale]}
                </Badge>
              </td>
              <td data-label={headers.path}>
                <Code>{entry.path}</Code>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

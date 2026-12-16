import { Badge, Code, Icon } from '@dazzlabs/dazzui'
import {
  ArrowUpRight16Regular,
  BookOpen16Regular,
  Checkmark16Regular,
  Code16Regular,
  Copy16Regular,
} from '@fluentui/react-icons'
import { Fragment, useMemo, useState } from 'react'
import type { Locale } from '@/lib/i18n'
import { desktopPlatforms } from '@/lib/platforms-data'
import { githubRepoUrl } from '@/lib/site'
import {
  COMPONENT_CATEGORIES,
  getComponentApi,
  getExampleCode,
  getStoriesByCategory,
  slugifyHeading,
  type CatalogStory,
} from '@/lib/stories-catalog'
import { DemoCard } from './demo-card'
import { DocsShell, type PageLink, type TocItem } from './docs-shell'

function renderInlineCode(text: string) {
  const parts = text.split(/(`[^`]+`)/g)
  return parts.map((part, index) => {
    if (part.startsWith('`') && part.endsWith('`')) {
      return <Code key={index}>{part.slice(1, -1)}</Code>
    }
    return <Fragment key={index}>{part}</Fragment>
  })
}

export function ComponentDocPage({
  locale,
  story,
}: {
  locale: Locale
  story: CatalogStory
}) {
  const isZh = locale === 'zh'
  const [copiedMd, setCopiedMd] = useState(false)

  const categoryMeta = COMPONENT_CATEGORIES.find(
    item => item.id === story.category
  )
  const apiTables = useMemo(() => getComponentApi(story.id), [story.id])

  const { prev, next } = useMemo<{ prev?: PageLink; next?: PageLink }>(() => {
    const ordered = getStoriesByCategory().flatMap(group => group.stories)
    const idx = ordered.findIndex(item => item.id === story.id)
    const prevStory = idx > 0 ? ordered[idx - 1] : undefined
    const nextStory =
      idx >= 0 && idx < ordered.length - 1 ? ordered[idx + 1] : undefined
    return {
      prev: prevStory
        ? { label: prevStory.name, href: `/components/${prevStory.id}` }
        : {
            label: isZh ? '全部组件总览' : 'All components',
            href: '/components',
          },
      next: nextStory
        ? { label: nextStory.name, href: `/components/${nextStory.id}` }
        : undefined,
    }
  }, [story.id, isZh])

  const exampleEntries = useMemo(
    () =>
      story.examples.map((example, index) => ({
        example,
        slug: slugifyHeading(example.title) || `example-${index + 1}`,
      })),
    [story.examples]
  )

  const toc = useMemo<TocItem[]>(() => {
    const items: TocItem[] = exampleEntries.map(({ example, slug }) => ({
      id: slug,
      label: example.title,
      level: 2 as const,
    }))
    if (apiTables.length > 0) {
      items.push({
        id: 'api',
        label: isZh ? 'Props API' : 'API',
        level: 2,
      })
      if (apiTables.length > 1) {
        for (const table of apiTables) {
          items.push({
            id: `api-${slugifyHeading(table.component)}`,
            label: `<${table.component} />`,
            level: 3,
          })
        }
      }
    }
    items.push({
      id: 'platforms-and-source',
      label: isZh ? '跨平台支持与源码' : 'Platforms & Source',
      level: 2,
    })
    return items
  }, [exampleEntries, apiTables, isZh])

  async function copyMarkdown() {
    const firstTitle = story.examples[0]?.title ?? story.name
    const reactCode = getExampleCode(story, firstTitle, 'react')
    const apiSection =
      apiTables.length > 0
        ? '\n\n## API\n\n' +
          apiTables
            .map(
              table =>
                `### ${table.component}\n\n| Prop | Type | Default | Description |\n| --- | --- | --- | --- |\n` +
                table.props
                  .map(
                    p =>
                      `| \`${p.name}${p.required ? '*' : ''}\` | \`${p.type.replaceAll('|', '\\|')}\` | ${p.defaultValue ? `\`${p.defaultValue}\`` : '—'} | ${p.description} |`
                  )
                  .join('\n')
            )
            .join('\n\n')
        : ''
    const markdown = `# ${story.name}\n\n${story.summary}\n\n## Example: ${firstTitle}\n\n\`\`\`tsx\n${reactCode}\n\`\`\`${apiSection}\n`
    try {
      await navigator.clipboard.writeText(markdown)
      setCopiedMd(true)
      window.setTimeout(() => setCopiedMd(false), 1800)
    } catch {
      // Ignore unavailable clipboard.
    }
  }

  const supportedPlatforms = story.isCrossPlatform
    ? desktopPlatforms
    : desktopPlatforms.filter(p => p.id === 'react')

  const propHeaders = {
    name: isZh ? '属性' : 'Name',
    type: isZh ? '类型' : 'Type',
    defaultValue: isZh ? '默认值' : 'Default',
    description: isZh ? '说明' : 'Description',
  }

  return (
    <DocsShell
      locale={locale}
      pagePath={`/components/${story.id}`}
      toc={toc}
      editPath={story.sourceFile}
      prev={prev}
      next={next}
    >
      {/* Title & Lead */}
      <header className="space-y-4">
        <div className="flex flex-wrap items-center gap-2">
          {categoryMeta && (
            <Badge variant="tinted" size="small">
              {categoryMeta.label[locale]}
            </Badge>
          )}
          <Badge
            variant="outlined"
            tint={story.isCrossPlatform ? 'success' : 'neutral'}
            size="small"
          >
            {story.isCrossPlatform
              ? isZh
                ? '跨平台共享 Story'
                : 'Shared cross-platform story'
              : isZh
                ? 'React 扩展组件'
                : 'React package'}
          </Badge>
        </div>

        <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">
          {story.name}
        </h1>
        <p className="text-base leading-7 text-fg-tertiary sm:text-lg">
          {story.summary}
        </p>

        {/* MUI-style action pill bar */}
        <div className="flex flex-wrap items-center gap-2 pt-1">
          <button
            type="button"
            onClick={() => void copyMarkdown()}
            className="inline-flex items-center gap-1.5 rounded-pill border bg-card px-3 py-1 text-xs font-medium text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
          >
            <Icon
              icon={copiedMd ? Checkmark16Regular : Copy16Regular}
              size={13}
            />
            {copiedMd
              ? isZh
                ? '已复制 Markdown'
                : 'Copied Markdown'
              : isZh
                ? '复制为 Markdown'
                : 'Copy as Markdown'}
          </button>

          <a
            href={`${githubRepoUrl}/blob/main/${story.sourceFile}`}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-1.5 rounded-pill border bg-card px-3 py-1 text-xs font-medium text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
          >
            <Icon icon={Code16Regular} size={13} />
            <span>{isZh ? 'Story 源码' : 'Story source'}</span>
            <Icon icon={ArrowUpRight16Regular} size={12} />
          </a>

          {apiTables[0]?.sourceFile && (
            <a
              href={`${githubRepoUrl}/blob/main/${apiTables[0].sourceFile}`}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-1.5 rounded-pill border bg-card px-3 py-1 text-xs font-medium text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
            >
              <Icon icon={Code16Regular} size={13} />
              <span>{isZh ? '组件源码' : 'Component source'}</span>
              <Icon icon={ArrowUpRight16Regular} size={12} />
            </a>
          )}

          <a
            href={`${githubRepoUrl}/blob/main/specs/components.md`}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-1.5 rounded-pill border bg-card px-3 py-1 text-xs font-medium text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
          >
            <Icon icon={BookOpen16Regular} size={13} />
            <span>{isZh ? '组件规范' : 'Component spec'}</span>
            <Icon icon={ArrowUpRight16Regular} size={12} />
          </a>
        </div>
      </header>

      {/* Interactive Demo sections */}
      <div className="mt-10 space-y-10">
        {exampleEntries.map(({ example, slug }, idx) => (
          <section key={slug} id={slug} className="scroll-mt-20 space-y-3">
            <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
              {example.title}
            </h2>
            {example.note && (
              <p className="text-sm leading-6 text-fg-tertiary">
                {example.note}
              </p>
            )}
            <DemoCard
              story={story}
              title={example.title}
              locale={locale}
              defaultExpanded={idx === 0}
            >
              <example.Demo />
            </DemoCard>
          </section>
        ))}
      </div>

      {/* Auto-extracted Props API section */}
      {apiTables.length > 0 && (
        <section
          id="api"
          className="mt-12 scroll-mt-20 space-y-6 border-t pt-8"
        >
          <div>
            <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
              {isZh ? 'Props API' : 'API'}
            </h2>
            <p className="mt-1 text-sm text-fg-tertiary">
              {isZh
                ? '以下属性表由 TypeScript 源码与 JSDoc 自动提取生成。带 * 为必填属性。'
                : 'Props are automatically extracted from the TypeScript source and JSDoc comments. Required props are marked with *.'}
            </p>
          </div>

          <div className="space-y-8">
            {apiTables.map(table => {
              const tableAnchor = `api-${slugifyHeading(table.component)}`
              const captionId = `${tableAnchor}-caption`
              return (
                <div
                  key={table.interfaceName}
                  id={tableAnchor}
                  className="scroll-mt-20 space-y-3"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <h3 className="text-base font-semibold text-fg">
                      <Code>{`<${table.component} />`}</Code>
                    </h3>
                    <span className="font-mono text-xs text-fg-muted">
                      {table.interfaceName}
                    </span>
                  </div>

                  <div
                    tabIndex={0}
                    role="region"
                    aria-labelledby={captionId}
                    className="responsive-table-wrap"
                  >
                    <table className="responsive-table">
                      <caption id={captionId} className="sr-only">
                        {table.component} props
                      </caption>
                      <thead>
                        <tr>
                          <th scope="col">{propHeaders.name}</th>
                          <th scope="col">{propHeaders.type}</th>
                          <th scope="col">{propHeaders.defaultValue}</th>
                          <th scope="col">{propHeaders.description}</th>
                        </tr>
                      </thead>
                      <tbody>
                        {table.props.map(prop => (
                          <tr key={prop.name}>
                            <th scope="row">
                              <Code>{prop.name}</Code>
                              {prop.required && (
                                <span
                                  className="ml-0.5 font-bold text-danger"
                                  title={isZh ? '必填' : 'Required'}
                                >
                                  *
                                </span>
                              )}
                            </th>
                            <td data-label={propHeaders.type}>
                              <span className="font-mono text-xs break-words text-accent-text">
                                {prop.type}
                              </span>
                            </td>
                            <td data-label={propHeaders.defaultValue}>
                              {prop.defaultValue ? (
                                <Code>{prop.defaultValue}</Code>
                              ) : (
                                <span className="text-fg-faint">—</span>
                              )}
                            </td>
                            <td
                              data-label={propHeaders.description}
                              className="text-xs leading-5 text-fg-secondary"
                            >
                              {prop.description ? (
                                renderInlineCode(prop.description)
                              ) : (
                                <span className="text-fg-faint">—</span>
                              )}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )
            })}
          </div>
        </section>
      )}

      {/* Platforms & Source section */}
      <section
        id="platforms-and-source"
        className="mt-12 scroll-mt-20 space-y-4 border-t pt-8"
      >
        <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
          {isZh ? '跨平台支持与源码位置' : 'Platforms & Source'}
        </h2>
        <p className="text-sm leading-6 text-fg-tertiary">
          {story.isCrossPlatform
            ? isZh
              ? '该组件属于 DazzUI 跨平台共享 Story，由 @dazzlabs/dazzui-codegen 编译至其他桌面工具包画廊并接受一致性校验。'
              : 'This component belongs to the shared story suite compiled by @dazzlabs/dazzui-codegen across desktop toolkits and verified by conformance.'
            : isZh
              ? '该组件为 React 包专属扩展实现，依赖桌面 Web 原语与 Base UI。'
              : 'This component is provided in the React desktop package on top of Base UI primitives.'}
        </p>

        <div className="flex flex-wrap gap-2">
          {supportedPlatforms.map(item => (
            <Badge key={item.id} variant="outlined" tint="neutral">
              {item.toolkit} · {item.language}
            </Badge>
          ))}
        </div>

        <div className="rounded-box border bg-card p-4 text-xs text-fg-secondary">
          <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
            <span>
              {isZh ? '引入包：' : 'Package: '}
              <Code>@dazzlabs/dazzui</Code>
            </span>
            <span>
              {isZh ? 'Story 文件：' : 'Story file: '}
              <Code>{story.sourceFile}</Code>
            </span>
          </div>
        </div>
      </section>
    </DocsShell>
  )
}

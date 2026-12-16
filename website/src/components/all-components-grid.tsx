import { Badge, SearchField, Skeleton } from '@dazzlabs/dazzui'
import { useNavigate } from '@tanstack/react-router'
import { useEffect, useMemo, useState, type MouseEvent } from 'react'
import { cn } from '@/lib/cn'
import { localizedPath, type Locale } from '@/lib/i18n'
import { CATALOG_STORIES, getStoriesByCategory } from '@/lib/stories-catalog'

const COMPACT_PREVIEW_IDS = new Set([
  'calendar',
  'date-picker',
  'date-range-picker',
  'color-picker',
  'command-palette',
  'data-grid',
  'tree-data-grid',
  'desktop-controls',
  'dock-area',
  'file-dropzone',
  'inspector',
  'list-view',
  'preferences',
  'sidebar',
  'window-frame',
  'table',
])

/**
 * MUI-style "All components" overview catalog rendering live previews of all
 * 55+ DazzUI components grouped by category, with instant inline search.
 */
export function AllComponentsGrid({ locale }: { locale: Locale }) {
  const isZh = locale === 'zh'
  const navigate = useNavigate()
  const [query, setQuery] = useState('')
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
  }, [])

  const groups = useMemo(() => {
    const q = query.trim().toLowerCase()
    return getStoriesByCategory()
      .map(group => ({
        ...group,
        stories: q
          ? group.stories.filter(
              story =>
                story.name.toLowerCase().includes(q) ||
                story.id.toLowerCase().includes(q) ||
                story.summary.toLowerCase().includes(q)
            )
          : group.stories,
      }))
      .filter(group => group.stories.length > 0)
  }, [query])

  function follow(event: MouseEvent<HTMLAnchorElement>, id: string) {
    if (
      event.defaultPrevented ||
      event.button !== 0 ||
      event.metaKey ||
      event.ctrlKey ||
      event.shiftKey ||
      event.altKey
    ) {
      return
    }
    event.preventDefault()
    void navigate({
      href: localizedPath(locale, `/components/${id}`),
      resetScroll: true,
    })
  }

  return (
    <div className="space-y-8">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="w-full sm:max-w-xs">
          <SearchField
            value={query}
            onValueChange={setQuery}
            placeholder={
              isZh
                ? `筛选 ${CATALOG_STORIES.length} 个组件…`
                : `Filter ${CATALOG_STORIES.length} components…`
            }
            aria-label={isZh ? '筛选组件' : 'Filter components'}
          />
        </div>
        <span className="text-xs text-fg-tertiary">
          {isZh
            ? `共 ${groups.reduce((n, g) => n + g.stories.length, 0)} 个组件`
            : `${groups.reduce((n, g) => n + g.stories.length, 0)} components`}
        </span>
      </div>

      {groups.length === 0 ? (
        <p className="rounded-card border bg-card py-12 text-center text-sm text-fg-tertiary">
          {isZh ? '没有匹配的组件' : 'No components match your filter'}
        </p>
      ) : (
        <div className="space-y-12">
          {groups.map(({ category, stories }) => (
            <section
              key={category.id}
              id={category.id}
              className="scroll-mt-20 space-y-4"
            >
              <div className="flex items-center gap-2 border-b pb-2">
                <h2 className="text-xl font-bold tracking-tight">
                  {category.label[locale]}
                </h2>
                <Badge variant="outlined" tint="neutral" size="small">
                  {stories.length}
                </Badge>
              </div>

              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                {stories.map(story => {
                  const isTall = COMPACT_PREVIEW_IDS.has(story.id)
                  return (
                    <a
                      key={story.id}
                      href={localizedPath(locale, `/components/${story.id}`)}
                      onClick={event => follow(event, story.id)}
                      className="group flex flex-col overflow-hidden rounded-card border bg-window transition-all hover:border-accent hover:shadow-lift"
                    >
                      <div className="demo-stage pointer-events-none flex h-40 items-center justify-center overflow-hidden border-b px-4 py-3">
                        {mounted ? (
                          <div
                            className={cn(
                              'flex items-center justify-center',
                              isTall ? 'origin-center scale-[0.55]' : 'scale-90'
                            )}
                          >
                            <story.Preview />
                          </div>
                        ) : (
                          <Skeleton width="65%" height={28} />
                        )}
                      </div>
                      <div className="flex flex-1 flex-col gap-1 p-4">
                        <div className="flex items-center justify-between gap-2">
                          <span className="text-sm font-semibold text-fg group-hover:text-accent-text">
                            {story.name}
                          </span>
                          <span className="text-[11px] text-fg-muted">
                            {story.examples.length} {isZh ? '个示例' : 'demos'}
                          </span>
                        </div>
                        <p className="line-clamp-2 text-xs leading-5 text-fg-tertiary">
                          {story.summary}
                        </p>
                      </div>
                    </a>
                  )
                })}
              </div>
            </section>
          ))}
        </div>
      )}
    </div>
  )
}

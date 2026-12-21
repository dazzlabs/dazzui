import {
  Badge,
  Dialog,
  DialogBody,
  Icon,
  KeyCap,
  SearchField,
  THEME_FAMILIES,
  THEMES,
  THEME_FAMILY_META,
  useTheme,
  type ThemeFamily,
} from '@dazzlabs/dazzui'
import {
  BookOpen16Regular,
  Color16Regular,
  Cube16Regular,
  Desktop16Regular,
} from '@fluentui/react-icons'
import { useNavigate } from '@tanstack/react-router'
import { useEffect, useMemo, useState, type KeyboardEvent } from 'react'
import { cn } from '@/lib/cn'
import { docSections } from '@/lib/docs-data'
import { localizedPath, type Locale } from '@/lib/i18n'
import { platformEntries } from '@/lib/platforms-data'
import { CATALOG_STORIES } from '@/lib/stories-catalog'

interface SearchItem {
  id: string
  group: 'components' | 'docs' | 'platforms' | 'themes'
  title: string
  subtitle: string
  href?: string
  themeFamily?: ThemeFamily
  keywords: string
}

/**
 * Global ⌘K / Ctrl+K command palette searching components, theme
 * families, 12 platforms, and documentation sections.
 */
export function CommandSearch({
  locale,
  open,
  onOpenChange,
}: {
  locale: Locale
  open: boolean
  onOpenChange: (open: boolean) => void
}) {
  const isZh = locale === 'zh'
  const navigate = useNavigate()
  const { setFamily } = useTheme()
  const [query, setQuery] = useState('')
  const [activeIndex, setActiveIndex] = useState(0)

  useEffect(() => {
    function onKeyDown(event: globalThis.KeyboardEvent) {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault()
        onOpenChange(!open)
      }
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [open, onOpenChange])

  useEffect(() => {
    if (!open) {
      setQuery('')
      setActiveIndex(0)
    }
  }, [open])

  const allItems = useMemo<SearchItem[]>(() => {
    const componentItems: SearchItem[] = CATALOG_STORIES.map(story => ({
      id: `comp-${story.id}`,
      group: 'components',
      title: story.name,
      subtitle: story.summary,
      href: localizedPath(locale, `/components/${story.id}`),
      keywords:
        `${story.id} ${story.name} ${story.summary} ${story.category}`.toLowerCase(),
    }))

    const docItems: SearchItem[] = [
      {
        id: 'doc-overview',
        group: 'docs',
        title: isZh ? '概览与快速开始' : 'Overview & Getting Started',
        subtitle: isZh
          ? 'DazzUI 设计系统首页与快速接入'
          : 'DazzUI design system overview and quick install',
        href: localizedPath(locale, '/'),
        keywords: 'overview getting started home install',
      },
      ...docSections.map(section => ({
        id: `doc-${section.id}`,
        group: 'docs' as const,
        title: section.title[locale],
        subtitle: section.summary[locale],
        href: `${localizedPath(locale, '/docs')}#${section.id}`,
        keywords:
          `${section.id} ${section.title.en} ${section.title.zh} ${section.summary[locale]}`.toLowerCase(),
      })),
    ]

    const platformItems: SearchItem[] = platformEntries.map(entry => ({
      id: `plat-${entry.id}`,
      group: 'platforms',
      title: `${entry.toolkit} (${entry.packageName})`,
      subtitle: entry.summary[locale],
      href: `${localizedPath(locale, '/platforms')}#${entry.category}`,
      keywords:
        `${entry.id} ${entry.toolkit} ${entry.packageName} ${entry.language} ${entry.path}`.toLowerCase(),
    }))

    const themeItems: SearchItem[] = THEME_FAMILIES.map(fam => ({
      id: `theme-${fam}`,
      group: 'themes',
      title: `${THEME_FAMILY_META[fam].title} Theme`,
      subtitle: isZh
        ? `点击立即切换到 ${THEME_FAMILY_META[fam].title} 主题`
        : `Apply ${THEME_FAMILY_META[fam].title} theme live`,
      themeFamily: fam,
      href: localizedPath(locale, '/themes'),
      keywords:
        `theme ${fam} ${THEME_FAMILY_META[fam].title} ${THEME_FAMILY_META[fam].group}`.toLowerCase(),
    }))

    return [...componentItems, ...docItems, ...platformItems, ...themeItems]
  }, [locale, isZh])

  const results = useMemo(() => {
    const q = query.trim().toLowerCase()
    if (!q) {
      return [
        ...allItems.filter(i => i.group === 'components').slice(0, 8),
        ...allItems.filter(i => i.group === 'docs').slice(0, 4),
      ]
    }
    return allItems.filter(item => item.keywords.includes(q)).slice(0, 18)
  }, [allItems, query])

  const safeIndex =
    results.length === 0 ? 0 : Math.min(activeIndex, results.length - 1)

  function selectItem(item: SearchItem) {
    if (item.themeFamily) {
      setFamily(item.themeFamily)
    }
    onOpenChange(false)
    if (item.href) {
      void navigate({ href: item.href, resetScroll: true })
    }
  }

  function onInputKeyDown(event: KeyboardEvent<HTMLDivElement>) {
    if (results.length === 0) return
    if (event.key === 'ArrowDown') {
      event.preventDefault()
      setActiveIndex(prev => (prev + 1) % results.length)
    } else if (event.key === 'ArrowUp') {
      event.preventDefault()
      setActiveIndex(prev => (prev - 1 + results.length) % results.length)
    } else if (event.key === 'Enter') {
      event.preventDefault()
      const current = results[safeIndex]
      if (current) selectItem(current)
    }
  }

  const groupLabels: Record<SearchItem['group'], string> = {
    components: isZh ? '组件' : 'Components',
    docs: isZh ? '文档' : 'Docs',
    platforms: isZh ? '平台' : 'Platforms',
    themes: isZh ? '主题' : 'Themes',
  }

  const groupIcons = {
    components: Cube16Regular,
    docs: BookOpen16Regular,
    platforms: Desktop16Regular,
    themes: Color16Regular,
  }

  return (
    <Dialog open={open} onOpenChange={onOpenChange} width={580}>
      <DialogBody className="p-0">
        <div onKeyDown={onInputKeyDown} className="flex flex-col">
          <div className="border-b p-3">
            <SearchField
              value={query}
              onValueChange={value => {
                setQuery(value)
                setActiveIndex(0)
              }}
              placeholder={
                isZh
                  ? `搜索 ${CATALOG_STORIES.length} 个组件、${THEMES.length} 套主题、平台与文档…`
                  : `Search ${CATALOG_STORIES.length} components, ${THEMES.length} themes, platforms, docs…`
              }
              autoFocus
              onDismiss={() => onOpenChange(false)}
              aria-label={isZh ? '站内搜索' : 'Search documentation'}
            />
          </div>

          <div className="docs-scroll max-h-[380px] overflow-y-auto p-2">
            {results.length === 0 ? (
              <p className="py-10 text-center text-sm text-fg-tertiary">
                {isZh ? '未找到匹配结果' : 'No matching results'}
              </p>
            ) : (
              <ul className="flex flex-col gap-0.5" role="listbox">
                {results.map((item, idx) => {
                  const active = idx === safeIndex
                  return (
                    <li key={item.id} role="option" aria-selected={active}>
                      <button
                        type="button"
                        onMouseEnter={() => setActiveIndex(idx)}
                        onClick={() => selectItem(item)}
                        className={cn(
                          'flex w-full items-center gap-3 rounded-control px-3 py-2 text-left transition-colors',
                          active
                            ? 'bg-accent-surface text-fg'
                            : 'text-fg-secondary hover:bg-subtle'
                        )}
                      >
                        <span className="flex size-7 shrink-0 items-center justify-center rounded-chip border bg-window text-fg-tertiary">
                          <Icon icon={groupIcons[item.group]} size={14} />
                        </span>
                        <div className="min-w-0 flex-1">
                          <p className="truncate text-sm font-medium text-fg">
                            {item.title}
                          </p>
                          <p className="truncate text-xs text-fg-tertiary">
                            {item.subtitle}
                          </p>
                        </div>
                        <Badge variant="outlined" tint="neutral" size="small">
                          {groupLabels[item.group]}
                        </Badge>
                      </button>
                    </li>
                  )
                })}
              </ul>
            )}
          </div>

          <div className="flex items-center justify-between border-t px-3.5 py-2 text-[11px] text-fg-muted">
            <div className="flex items-center gap-2">
              <span className="inline-flex items-center gap-1">
                <KeyCap size="small">↑</KeyCap>
                <KeyCap size="small">↓</KeyCap>
                {isZh ? '选择' : 'Navigate'}
              </span>
              <span className="inline-flex items-center gap-1">
                <KeyCap size="small">↵</KeyCap>
                {isZh ? '打开' : 'Open'}
              </span>
              <span className="inline-flex items-center gap-1">
                <KeyCap size="small">Esc</KeyCap>
                {isZh ? '关闭' : 'Close'}
              </span>
            </div>
            <span>{CATALOG_STORIES.length} components</span>
          </div>
        </div>
      </DialogBody>
    </Dialog>
  )
}

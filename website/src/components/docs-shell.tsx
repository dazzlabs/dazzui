import {
  Badge,
  Button,
  Drawer,
  Icon,
  IconButton,
  KeyCap,
  Menu,
  THEMES,
  THEME_FAMILY_META,
  Tooltip,
  useTheme,
  type AppearanceMode,
} from '@dazzlabs/dazzui'
import {
  ArrowLeft16Regular,
  ArrowRight16Regular,
  ArrowUp16Regular,
  ArrowUpRight16Regular,
  ChevronDown12Regular,
  ChevronRight12Regular,
  Color16Regular,
  Edit16Regular,
  Navigation16Regular,
  Search16Regular,
  WeatherMoon16Regular,
  WeatherSunny16Regular,
} from '@fluentui/react-icons'
import { useNavigate } from '@tanstack/react-router'
import {
  useEffect,
  useMemo,
  useState,
  type MouseEvent,
  type ReactNode,
} from 'react'
import { cn } from '@/lib/cn'
import { localePath, localizedPath, type Locale } from '@/lib/i18n'
import { githubRepoUrl, specsUrl } from '@/lib/site'
import { getStoriesByCategory } from '@/lib/stories-catalog'
import { ALL_TOOLKITS, useToolkit } from '@/lib/toolkit-context'
import { CommandSearch } from './command-search'
import { Logo } from './logo'
import { SettingsDrawer } from './settings-drawer'

export interface TocItem {
  id: string
  label: string
  level?: 2 | 3
}

export interface PageLink {
  label: string
  href: string
}

function GithubGlyph({ className }: { className?: string }) {
  return (
    <svg
      viewBox="0 0 16 16"
      fill="currentColor"
      aria-hidden="true"
      className={className}
    >
      <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27s1.36.09 2 .27c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8Z" />
    </svg>
  )
}

function SidebarTree({
  locale,
  pagePath,
  onNavigate,
}: {
  locale: Locale
  pagePath: string
  onNavigate?: () => void
}) {
  const isZh = locale === 'zh'
  const navigate = useNavigate()
  const [gettingStartedOpen, setGettingStartedOpen] = useState(true)
  const [componentsOpen, setComponentsOpen] = useState(true)
  const [specsOpen, setSpecsOpen] = useState(false)

  const groupedStories = useMemo(() => getStoriesByCategory(), [])

  function follow(event: MouseEvent<HTMLAnchorElement>, path: string) {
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
    onNavigate?.()
    void navigate({ href: localizedPath(locale, path), resetScroll: true })
  }

  const gettingStartedLinks = [
    { path: '/', label: isZh ? '概览与快速开始' : 'Overview' },
    { path: '/docs', label: isZh ? '开发指南与 Token' : 'Guides & Tokens' },
    { path: '/platforms', label: isZh ? '全平台矩阵' : 'Platform Matrix' },
    {
      path: '/themes',
      label: isZh
        ? `主题实验室 (${THEMES.length})`
        : `Themes Studio (${THEMES.length})`,
    },
  ]

  const specLinks = [
    { label: isZh ? 'Token 规范' : 'tokens.md', file: 'tokens.md' },
    { label: isZh ? '主题规范' : 'themes.md', file: 'themes.md' },
    { label: isZh ? '组件规范' : 'components.md', file: 'components.md' },
    { label: isZh ? '一致性规范' : 'conformance.md', file: 'conformance.md' },
    { label: isZh ? '画廊规范' : 'playgrounds.md', file: 'playgrounds.md' },
  ]

  return (
    <nav
      aria-label={isZh ? '文档导航' : 'Documentation'}
      className="flex flex-col gap-1 px-3 py-4 text-[13px]"
    >
      {/* Getting started collapsible section */}
      <div>
        <button
          type="button"
          onClick={() => setGettingStartedOpen(prev => !prev)}
          aria-expanded={gettingStartedOpen}
          className="flex w-full items-center gap-1.5 rounded-control px-2 py-1.5 font-semibold text-fg transition-colors hover:bg-subtle"
        >
          <span className="text-fg-tertiary" aria-hidden>
            {gettingStartedOpen ? (
              <ChevronDown12Regular />
            ) : (
              <ChevronRight12Regular />
            )}
          </span>
          <span>{isZh ? '开始使用' : 'Getting started'}</span>
        </button>

        {gettingStartedOpen && (
          <ul className="docs-nav-tree mt-0.5 flex flex-col gap-0.5 pl-4">
            {gettingStartedLinks.map(item => (
              <li key={item.path}>
                <a
                  href={localizedPath(locale, item.path)}
                  onClick={event => follow(event, item.path)}
                  aria-current={pagePath === item.path ? 'page' : undefined}
                  className="docs-nav-item block rounded-control px-2.5 py-1.5 text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
                >
                  {item.label}
                </a>
              </li>
            ))}
          </ul>
        )}
      </div>

      {/* Components collapsible section */}
      <div className="mt-1">
        <button
          type="button"
          onClick={() => setComponentsOpen(prev => !prev)}
          aria-expanded={componentsOpen}
          className="flex w-full items-center gap-1.5 rounded-control px-2 py-1.5 font-semibold text-fg transition-colors hover:bg-subtle"
        >
          <span className="text-fg-tertiary" aria-hidden>
            {componentsOpen ? (
              <ChevronDown12Regular />
            ) : (
              <ChevronRight12Regular />
            )}
          </span>
          <span>{isZh ? '组件库' : 'Components'}</span>
          <Badge
            variant="outlined"
            tint="neutral"
            size="small"
            className="ml-auto"
          >
            {groupedStories.reduce((acc, g) => acc + g.stories.length, 0)}
          </Badge>
        </button>

        {componentsOpen && (
          <div className="docs-nav-tree mt-0.5 flex flex-col gap-3 pl-4">
            <a
              href={localizedPath(locale, '/components')}
              onClick={event => follow(event, '/components')}
              aria-current={pagePath === '/components' ? 'page' : undefined}
              className="docs-nav-item block rounded-control px-2.5 py-1.5 text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
            >
              {isZh ? '全部组件总览' : 'All components'}
            </a>

            {groupedStories.map(({ category, stories }) => (
              <div key={category.id} className="space-y-0.5">
                <p className="px-2.5 pt-1 pb-1 text-[11px] font-bold tracking-wider text-fg-muted uppercase">
                  {category.label[locale]}
                </p>
                <ul className="flex flex-col gap-0.5">
                  {stories.map(story => {
                    const targetPath = `/components/${story.id}`
                    return (
                      <li key={story.id}>
                        <a
                          href={localizedPath(locale, targetPath)}
                          onClick={event => follow(event, targetPath)}
                          aria-current={
                            pagePath === targetPath ? 'page' : undefined
                          }
                          className="docs-nav-item flex items-center justify-between gap-2 rounded-control px-2.5 py-1.5 text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
                        >
                          <span className="truncate">{story.name}</span>
                          {!story.isCrossPlatform && (
                            <span className="rounded-chip border px-1 py-0.2 text-[10px] text-fg-muted">
                              Web
                            </span>
                          )}
                        </a>
                      </li>
                    )
                  })}
                </ul>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Specifications external links */}
      <div className="mt-1">
        <button
          type="button"
          onClick={() => setSpecsOpen(prev => !prev)}
          aria-expanded={specsOpen}
          className="flex w-full items-center gap-1.5 rounded-control px-2 py-1.5 font-semibold text-fg transition-colors hover:bg-subtle"
        >
          <span className="text-fg-tertiary" aria-hidden>
            {specsOpen ? <ChevronDown12Regular /> : <ChevronRight12Regular />}
          </span>
          <span>{isZh ? '设计规范 (Specs)' : 'Specifications'}</span>
        </button>

        {specsOpen && (
          <ul className="docs-nav-tree mt-0.5 flex flex-col gap-0.5 pl-4">
            {specLinks.map(spec => (
              <li key={spec.file}>
                <a
                  href={`${githubRepoUrl}/blob/main/specs/${spec.file}`}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="flex items-center justify-between rounded-control px-2.5 py-1.5 text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
                >
                  <span>{spec.label}</span>
                  <Icon icon={ArrowUpRight16Regular} size={12} />
                </a>
              </li>
            ))}
          </ul>
        )}
      </div>
    </nav>
  )
}

/**
 * MUI-style 3-column documentation shell:
 * - 57px sticky frosted top bar with toolkit switcher, ⌘K search, GitHub, quick
 *   appearance toggle, and Settings Drawer
 * - 280px sticky scrollable left navigation sidebar (slide-over Drawer on < lg)
 * - Centered main content column with edit bar, prev/next navigation, and footer
 * - 232px sticky right "Contents" TOC with scroll-spy (plus tablet minimap)
 */
export function DocsShell({
  locale,
  pagePath,
  toc = [],
  editPath,
  prev,
  next,
  children,
}: {
  locale: Locale
  pagePath: string
  toc?: readonly TocItem[]
  editPath?: string
  prev?: PageLink
  next?: PageLink
  children: ReactNode
}) {
  const isZh = locale === 'zh'
  const navigate = useNavigate()
  const { family, appearance, setMode } = useTheme()
  const { toolkit, setToolkit } = useToolkit()
  const [mobileNavOpen, setMobileNavOpen] = useState(false)
  const [searchOpen, setSearchOpen] = useState(false)
  const [settingsOpen, setSettingsOpen] = useState(false)
  const [activeId, setActiveId] = useState<string>(toc[0]?.id ?? '')
  const [showTop, setShowTop] = useState(false)

  const currentToolkit =
    ALL_TOOLKITS.find(item => item.id === toolkit) ?? ALL_TOOLKITS[0]

  useEffect(() => {
    setActiveId(toc[0]?.id ?? '')
  }, [pagePath, toc])

  useEffect(() => {
    if (toc.length === 0) return
    const elements = toc
      .map(item => document.getElementById(item.id))
      .filter((el): el is HTMLElement => el !== null)
    if (elements.length === 0) return

    const observer = new IntersectionObserver(
      entries => {
        const visible = entries
          .filter(entry => entry.isIntersecting)
          .sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top)
        if (visible[0]?.target.id) {
          setActiveId(visible[0].target.id)
        }
      },
      { rootMargin: '-72px 0px -65% 0px', threshold: 0 }
    )

    for (const el of elements) observer.observe(el)
    return () => observer.disconnect()
  }, [toc])

  useEffect(() => {
    function onScroll() {
      setShowTop(window.scrollY > 480)
    }
    window.addEventListener('scroll', onScroll, { passive: true })
    onScroll()
    return () => window.removeEventListener('scroll', onScroll)
  }, [])

  function quickToggleAppearance() {
    const target = appearance === 'dark' ? 'light' : 'dark'
    const systemDark =
      typeof window !== 'undefined' &&
      window.matchMedia('(prefers-color-scheme: dark)').matches
    const systemAppearance = systemDark ? 'dark' : 'light'
    const nextMode: AppearanceMode =
      target === systemAppearance ? 'system' : target
    setMode(nextMode)
  }

  function followLink(event: MouseEvent<HTMLAnchorElement>, href: string) {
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
    void navigate({ href, resetScroll: true })
  }

  return (
    <div className="min-h-svh bg-window text-fg">
      {/* 57px Sticky Top Bar */}
      <header className="docs-header-glass fixed inset-x-0 top-0 z-(--layer-window-chrome) flex h-(--header-height) items-center border-b">
        {/* Left brand + product/toolkit switcher aligned to sidebar width on lg+ */}
        <div className="flex h-full shrink-0 items-center gap-2 px-3 lg:w-(--docs-sidebar-width) lg:border-r lg:px-4">
          <div className="lg:hidden">
            <Drawer
              side="left"
              size={300}
              open={mobileNavOpen}
              onOpenChange={setMobileNavOpen}
              title="DazzUI"
              description={
                isZh ? '设计系统文档与组件目录' : 'Design system navigation'
              }
              trigger={
                <IconButton
                  size="medium"
                  label={isZh ? '打开导航菜单' : 'Open main navigation'}
                >
                  <Icon icon={Navigation16Regular} />
                </IconButton>
              }
            >
              <SidebarTree
                locale={locale}
                pagePath={pagePath}
                onNavigate={() => setMobileNavOpen(false)}
              />
            </Drawer>
          </div>

          <a
            href={localePath(locale)}
            onClick={event => followLink(event, localePath(locale))}
            className="flex items-center gap-2 rounded-control px-1 py-1 transition-colors hover:bg-subtle"
          >
            <Logo className="size-6 shrink-0" />
            <span className="text-sm font-bold tracking-tight text-fg">
              DazzUI
            </span>
          </a>

          <Menu
            trigger={
              <button
                type="button"
                className="inline-flex items-center gap-1 rounded-control px-2 py-1 text-xs font-semibold text-accent-text transition-colors hover:bg-accent-surface"
                aria-label={isZh ? '切换目标工具包' : 'Switch UI toolkit'}
              >
                <span>{currentToolkit.label}</span>
                <ChevronDown12Regular />
              </button>
            }
            items={ALL_TOOLKITS.map(item => ({
              label: `${item.label} (${item.badge})`,
              checked: item.id === toolkit,
              onSelect: () => setToolkit(item.id),
            }))}
          />

          <Badge
            variant="outlined"
            tint="neutral"
            size="small"
            className="ml-auto hidden sm:inline-flex"
          >
            MIT
          </Badge>
        </div>

        {/* Right actions: announcement pill, ⌘K search, GitHub, quick theme, Settings Drawer */}
        <div className="flex flex-1 items-center justify-end gap-1.5 px-3 sm:gap-2 lg:px-6">
          <a
            href={localizedPath(locale, '/themes')}
            onClick={event =>
              followLink(event, localizedPath(locale, '/themes'))
            }
            className="hidden items-center gap-1.5 rounded-pill border border-accent-hairline bg-accent-surface px-3 py-1 text-xs font-medium text-accent-text transition-colors hover:bg-accent-surface-alt xl:inline-flex"
          >
            <Icon icon={Color16Regular} size={13} />
            <span>
              {isZh
                ? `${THEMES.length} 套主题 · 当前 ${THEME_FAMILY_META[family].title}`
                : `${THEMES.length} themes · Active: ${THEME_FAMILY_META[family].title}`}
            </span>
          </a>

          <button
            type="button"
            onClick={() => setSearchOpen(true)}
            className="flex h-8 items-center gap-2 rounded-control border bg-card px-2.5 text-xs text-fg-tertiary transition-colors hover:bg-subtle hover:text-fg sm:w-44 md:w-52"
            aria-label={isZh ? '搜索文档与组件' : 'Search documentation'}
          >
            <Icon icon={Search16Regular} size={14} />
            <span className="hidden flex-1 text-left sm:inline">
              {isZh ? '搜索组件与文档…' : 'Search…'}
            </span>
            <KeyCap size="small" className="hidden sm:inline-flex">
              ⌘K
            </KeyCap>
          </button>

          <Tooltip label="GitHub">
            <a
              href={githubRepoUrl}
              target="_blank"
              rel="noopener noreferrer"
              aria-label="GitHub repository"
              className="inline-flex size-8 items-center justify-center rounded-control border bg-card text-fg-secondary transition-colors hover:bg-subtle hover:text-fg"
            >
              <GithubGlyph className="size-4" />
            </a>
          </Tooltip>

          <Tooltip label={isZh ? '切换浅色/深色' : 'Toggle light / dark'}>
            <IconButton
              size="medium"
              label={isZh ? '切换浅色/深色' : 'Toggle light / dark'}
              onClick={quickToggleAppearance}
            >
              <span className="hidden dark:contents">
                <Icon icon={WeatherSunny16Regular} />
              </span>
              <span className="contents dark:hidden">
                <Icon icon={WeatherMoon16Regular} />
              </span>
            </IconButton>
          </Tooltip>

          <SettingsDrawer
            locale={locale}
            pagePath={pagePath}
            open={settingsOpen}
            onOpenChange={setSettingsOpen}
          />
        </div>
      </header>

      {/* Command Search Modal */}
      <CommandSearch
        locale={locale}
        open={searchOpen}
        onOpenChange={setSearchOpen}
      />

      {/* 3-Column Documentation Grid */}
      <div className="flex pt-(--header-height)">
        {/* Left persistent sidebar (lg+) */}
        <aside className="docs-scroll sticky top-(--header-height) hidden h-[calc(100svh-var(--header-height))] w-(--docs-sidebar-width) shrink-0 overflow-y-auto border-r bg-window lg:block">
          <SidebarTree locale={locale} pagePath={pagePath} />
        </aside>

        {/* Center main column */}
        <main className="min-w-0 flex-1">
          <div className="mx-auto w-full max-w-[820px] px-4 py-8 sm:px-8 lg:px-10 lg:py-10">
            {children}

            {/* Prev / Next pagination */}
            {(prev || next) && (
              <nav
                aria-label={isZh ? '页面翻页' : 'Pagination'}
                className="mt-12 grid grid-cols-1 gap-3 border-t pt-6 sm:grid-cols-2"
              >
                {prev ? (
                  <a
                    href={localizedPath(locale, prev.href)}
                    onClick={event =>
                      followLink(event, localizedPath(locale, prev.href))
                    }
                    className="flex flex-col gap-1 rounded-card border bg-card px-4 py-3 text-left transition-colors hover:border-accent"
                  >
                    <span className="inline-flex items-center gap-1 text-xs text-fg-tertiary">
                      <Icon icon={ArrowLeft16Regular} size={13} />
                      {isZh ? '上一页' : 'Previous'}
                    </span>
                    <span className="text-sm font-semibold text-fg">
                      {prev.label}
                    </span>
                  </a>
                ) : (
                  <div />
                )}
                {next && (
                  <a
                    href={localizedPath(locale, next.href)}
                    onClick={event =>
                      followLink(event, localizedPath(locale, next.href))
                    }
                    className="flex flex-col items-end gap-1 rounded-card border bg-card px-4 py-3 text-right transition-colors hover:border-accent"
                  >
                    <span className="inline-flex items-center gap-1 text-xs text-fg-tertiary">
                      {isZh ? '下一页' : 'Next'}
                      <Icon icon={ArrowRight16Regular} size={13} />
                    </span>
                    <span className="text-sm font-semibold text-fg">
                      {next.label}
                    </span>
                  </a>
                )}
              </nav>
            )}

            {/* Edit on GitHub + compact MUI-style footer */}
            <footer className="mt-12 border-t pt-6 pb-8 text-xs text-fg-tertiary">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <a
                  href={
                    editPath
                      ? `${githubRepoUrl}/blob/main/${editPath}`
                      : githubRepoUrl
                  }
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1.5 font-medium text-fg-secondary transition-colors hover:text-fg"
                >
                  <Icon icon={Edit16Regular} size={14} />
                  {isZh
                    ? '在 GitHub 上查看或编辑此页'
                    : 'Edit this page on GitHub'}
                </a>
                <div className="flex flex-wrap items-center gap-3">
                  <a
                    href={specsUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="hover:text-fg"
                  >
                    Specs ↗
                  </a>
                  <span>·</span>
                  <a
                    href={locale === 'zh' ? '/zh/llms.txt' : '/llms.txt'}
                    className="hover:text-fg"
                  >
                    llms.txt
                  </a>
                  <span>·</span>
                  <span>&copy; {new Date().getFullYear()} DazzLabs · MIT</span>
                </div>
              </div>
            </footer>
          </div>
        </main>

        {/* Right sticky Contents TOC (xl+) */}
        <aside className="docs-scroll sticky top-(--header-height) hidden h-[calc(100svh-var(--header-height))] w-(--docs-toc-width) shrink-0 overflow-y-auto px-4 py-8 xl:block">
          {toc.length > 0 && (
            <nav aria-label={isZh ? '本页目录' : 'On this page'}>
              <p className="mb-3 text-[11px] font-bold tracking-wider text-fg-muted uppercase">
                {isZh ? '本页目录' : 'Contents'}
              </p>
              <ul className="flex flex-col border-l">
                {toc.map(item => (
                  <li key={item.id}>
                    <a
                      href={`#${item.id}`}
                      data-active={activeId === item.id ? 'true' : undefined}
                      className={cn(
                        'docs-toc-link -ml-px block py-1.5 text-xs text-fg-tertiary hover:text-fg',
                        item.level === 3 ? 'pl-5' : 'pl-3'
                      )}
                    >
                      {item.label}
                    </a>
                  </li>
                ))}
              </ul>
            </nav>
          )}

          {/* Clean DazzUI theme status card (replaces MUI ad/sponsor slot) */}
          <div className="mt-8 rounded-card border bg-card p-3.5">
            <div className="flex items-center justify-between gap-2">
              <span className="text-[11px] font-semibold tracking-wide text-fg-muted uppercase">
                {isZh ? '当前主题' : 'Active theme'}
              </span>
              <span
                className="size-2.5 rounded-full bg-accent"
                aria-hidden="true"
              />
            </div>
            <p className="mt-1.5 text-sm font-semibold text-fg">
              {THEME_FAMILY_META[family].title}
            </p>
            <p className="mt-0.5 font-mono text-[11px] text-fg-tertiary">
              {family}-{appearance}
            </p>
            <div className="mt-3 flex items-center gap-1.5">
              <Button
                size="small"
                variant="outlined"
                tint="neutral"
                fullWidth
                onClick={() => setSettingsOpen(true)}
              >
                <Icon icon={Color16Regular} size={13} />
                {isZh ? '切换主题' : 'Customize'}
              </Button>
            </div>
          </div>
        </aside>

        {/* Tablet right-edge TOC minimap (md .. xl) */}
        {toc.length > 1 && (
          <nav
            aria-label={isZh ? '快速章节导航' : 'Section minimap'}
            className="fixed top-1/2 right-2.5 z-10 hidden -translate-y-1/2 flex-col items-end gap-2 md:flex xl:hidden"
          >
            {toc.map(item => (
              <a
                key={item.id}
                href={`#${item.id}`}
                title={item.label}
                aria-label={item.label}
                className={cn(
                  'block h-0.5 rounded-pill transition-all',
                  item.level === 3 ? 'w-2.5' : 'w-4',
                  activeId === item.id ? 'bg-accent' : 'bg-fg/20 hover:bg-fg/50'
                )}
              />
            ))}
          </nav>
        )}
      </div>

      {/* Floating Scroll-to-Top button */}
      {showTop && (
        <div className="fixed right-5 bottom-5 z-20">
          <Tooltip label={isZh ? '返回顶部' : 'Back to top'}>
            <IconButton
              size="large"
              label={isZh ? '返回顶部' : 'Back to top'}
              onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}
              className="rounded-pill border bg-card shadow-float"
            >
              <Icon icon={ArrowUp16Regular} />
            </IconButton>
          </Tooltip>
        </div>
      )}
    </div>
  )
}

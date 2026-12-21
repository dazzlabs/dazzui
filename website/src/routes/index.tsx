import {
  Badge,
  CodeBlock,
  Icon,
  THEMES,
  THEME_FAMILY_META,
  useTheme,
} from '@dazzlabs/dazzui'
import { ArrowRight16Regular } from '@fluentui/react-icons'
import { createFileRoute, useNavigate } from '@tanstack/react-router'
import { useEffect, type MouseEvent } from 'react'
import { ButtonLink } from '@/components/button-link'
import { DocsShell, type TocItem } from '@/components/docs-shell'
import { FaqList } from '@/components/faq-list'
import { HeroDemo } from '@/components/hero-demo'
import { SectionCard } from '@/components/section-card'
import { cn } from '@/lib/cn'
import {
  defaultLocale,
  getMessages,
  homeLocaleRedirectScript,
  localizedPath,
  type Locale,
} from '@/lib/i18n'
import { homeGraphJsonLd, jsonLdScript, pageHead } from '@/lib/seo'
import { LOCALE_STORAGE_KEY } from '@/lib/site'
import { CATALOG_STORIES } from '@/lib/stories-catalog'
import { drawnFamilyDetails } from '@/lib/themes-data'

const defaultCopy = getMessages('en')

export const Route = createFileRoute('/')({
  head: () => ({
    ...pageHead({
      locale: 'en',
      path: '/',
      title: defaultCopy.metadata.title,
      description: defaultCopy.metadata.description,
      markdownPath: '/llms.txt',
    }),
    scripts: [
      { children: homeLocaleRedirectScript() },
      jsonLdScript(homeGraphJsonLd('en')),
    ],
  }),
  component: RouteComponent,
})

function RouteComponent() {
  return <HomePage locale="en" />
}

export function HomePage({ locale }: { locale: Locale }) {
  const copy = getMessages(locale)
  const isZh = locale === 'zh'
  const { family, appearance, setFamily } = useTheme()
  const navigate = useNavigate()

  useEffect(() => {
    if (locale !== defaultLocale) {
      try {
        window.localStorage.setItem(LOCALE_STORAGE_KEY, locale)
      } catch {
        // Ignore blocked storage.
      }
    }
  }, [locale])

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
    void navigate({ href: localizedPath(locale, path), resetScroll: true })
  }

  const toc: TocItem[] = [
    { id: 'overview', label: isZh ? '系统概览' : 'Overview', level: 2 },
    {
      id: 'live-preview',
      label: isZh ? '实时交互窗口' : 'Live preview',
      level: 2,
    },
    { id: 'quick-start', label: isZh ? '快速安装' : 'Quick start', level: 2 },
    { id: 'architecture', label: isZh ? '核心架构' : 'Architecture', level: 2 },
    { id: 'themes', label: isZh ? '六大自绘主题' : 'Drawn themes', level: 2 },
    { id: 'faq', label: isZh ? '常见问题' : 'FAQ', level: 2 },
  ]

  return (
    <DocsShell
      locale={locale}
      pagePath="/"
      toc={toc}
      editPath="website/src/routes/index.tsx"
      next={{
        label: isZh ? '开发指南与 Token' : 'Guides & Tokens',
        href: '/docs',
      }}
    >
      {/* Overview intro */}
      <section id="overview" className="scroll-mt-20 space-y-5">
        <div className="flex flex-wrap items-center gap-2">
          <Badge variant="tinted" size="small">
            {isZh ? '多工具包设计系统' : 'Multi-toolkit design system'}
          </Badge>
          <Badge variant="outlined" tint="neutral" size="small">
            {CATALOG_STORIES.length} {isZh ? '个组件文档' : 'components'}
          </Badge>
          <Badge variant="outlined" tint="neutral" size="small">
            {THEMES.length} {isZh ? '套主题' : 'themes'}
          </Badge>
        </div>

        <h1 className="text-3xl leading-tight font-bold tracking-tight sm:text-4xl">
          {copy.home.heroLine1}
          {isZh ? '' : ' '}
          <span className="text-accent-text">
            {copy.home.heroLine2}
            {isZh ? '' : ' '}
            {copy.home.heroHighlight}
          </span>
        </h1>

        <p className="text-base leading-7 text-fg-tertiary sm:text-lg">
          {copy.home.heroDescription}
        </p>

        <div className="flex flex-wrap items-center gap-2.5 pt-1">
          <ButtonLink
            href={localizedPath(locale, '/components')}
            onClick={event => follow(event, '/components')}
            variant="filled"
            size="medium"
          >
            {copy.home.heroPrimaryCta}
            <Icon icon={ArrowRight16Regular} size={15} />
          </ButtonLink>
          <ButtonLink
            href={localizedPath(locale, '/docs')}
            onClick={event => follow(event, '/docs')}
            variant="outlined"
            tint="neutral"
            size="medium"
          >
            {copy.home.heroSecondaryCta}
          </ButtonLink>
          <ButtonLink
            href={localizedPath(locale, '/platforms')}
            onClick={event => follow(event, '/platforms')}
            variant="plain"
            tint="neutral"
            size="medium"
          >
            {copy.home.platformsCta}
          </ButtonLink>
        </div>

        {/* Compact metrics */}
        <div className="grid grid-cols-2 gap-3 pt-2 sm:grid-cols-4">
          {copy.home.stats.map(stat => (
            <div
              key={stat.label}
              className="rounded-box border bg-card px-4 py-3 text-center"
            >
              <p className="type-numeric text-xl font-bold text-fg">
                {stat.value}
              </p>
              <p className="mt-0.5 text-xs text-fg-tertiary">{stat.label}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Live interactive DazzUI window */}
      <section id="live-preview" className="mt-10 scroll-mt-20 space-y-3">
        <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
          {isZh ? '实时交互窗口' : 'Live interactive preview'}
        </h2>
        <p className="text-sm text-fg-tertiary">{copy.home.heroLiveHint}</p>
        <div className="rounded-card border bg-linear-to-br from-accent/5 via-window to-accent/10 p-2">
          <HeroDemo locale={locale} />
        </div>
      </section>

      {/* Quick start */}
      <section
        id="quick-start"
        className="mt-12 scroll-mt-20 space-y-3 border-t pt-8"
      >
        <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
          {isZh ? '快速安装' : 'Quick start'}
        </h2>
        <p className="text-sm leading-6 text-fg-tertiary">
          {isZh
            ? '每个平台包都已提交由 Terrazzo 生成的 Token 源码，开箱即用，无需在运行时安装 ds。'
            : 'Every platform package ships committed Terrazzo token output so it builds and runs without installing ds at runtime.'}
        </p>
        <CodeBlock
          title="Install & import"
          language="tsx"
          copyable
          code={`pnpm add @dazzlabs/dazzui

// styles.css
@import '@dazzlabs/dazzui/style.css';
@import '@dazzlabs/dazzui/components.css';

// App.tsx
import { Button, ThemeProvider } from '@dazzlabs/dazzui'

export function App() {
  return (
    <ThemeProvider defaultFamily="lime" defaultMode="system">
      <Button variant="filled">Get started</Button>
    </ThemeProvider>
  )
}`}
        />
      </section>

      {/* Architecture */}
      <section
        id="architecture"
        className="mt-12 scroll-mt-20 space-y-4 border-t pt-8"
      >
        <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
          {copy.home.featuresTitle}
        </h2>
        <p className="text-sm leading-6 text-fg-tertiary">
          {copy.home.featuresDescription}
        </p>
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          {copy.home.featureItems.map(item => (
            <SectionCard
              key={item.id}
              variant="outlined"
              title={item.title}
              actions={
                <Badge variant="tinted" size="small">
                  {item.category}
                </Badge>
              }
              className="p-5"
            >
              <p className="text-sm leading-6 text-fg-tertiary">
                {item.details}
              </p>
            </SectionCard>
          ))}
        </div>
      </section>

      {/* Live Drawn Themes */}
      <section
        id="themes"
        className="mt-12 scroll-mt-20 space-y-4 border-t pt-8"
      >
        <div className="flex flex-wrap items-end justify-between gap-3">
          <div>
            <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
              {copy.home.themesTitle}
            </h2>
            <p className="mt-1 text-sm text-fg-tertiary">
              {copy.home.themesApplyHint}
            </p>
          </div>
          <ButtonLink
            href={localizedPath(locale, '/themes')}
            onClick={event => follow(event, '/themes')}
            variant="outlined"
            tint="neutral"
            size="small"
          >
            {copy.home.themesCta}
            <Icon icon={ArrowRight16Regular} size={13} />
          </ButtonLink>
        </div>

        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {drawnFamilyDetails.map(item => {
            const active = family === item.family
            const previewTheme = `${item.family}-${appearance}` as const
            return (
              <button
                key={item.family}
                type="button"
                onClick={() => setFamily(item.family)}
                aria-pressed={active}
                data-theme-preview=""
                data-theme={previewTheme}
                className={cn(
                  'flex flex-col gap-2.5 rounded-card border bg-window p-4 text-left text-fg transition-all hover:-translate-y-0.5',
                  active ? 'ring-2 ring-accent' : 'hover:shadow-lift'
                )}
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="text-sm font-semibold text-fg">
                    {THEME_FAMILY_META[item.family].title}
                  </span>
                  {active && (
                    <Badge variant="filled" size="small">
                      {isZh ? '当前' : 'Active'}
                    </Badge>
                  )}
                </div>
                <p className="text-xs leading-5 text-fg-tertiary">
                  {item.character[locale]}
                </p>
                <div className="mt-auto flex items-center gap-1.5 pt-1">
                  <span
                    className="h-2 flex-1 rounded-pill"
                    style={{ background: 'var(--color-canvas)' }}
                  />
                  <span
                    className="h-2 flex-1 rounded-pill"
                    style={{ background: 'var(--color-surface-inset)' }}
                  />
                  <span
                    className="h-2 flex-1 rounded-pill"
                    style={{ background: 'var(--accent)' }}
                  />
                </div>
              </button>
            )
          })}
        </div>
      </section>

      {/* FAQ */}
      <section id="faq" className="mt-12 scroll-mt-20 space-y-2 border-t pt-8">
        <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
          {copy.home.faqTitle}
        </h2>
        <p className="text-sm text-fg-tertiary">{copy.home.faqDescription}</p>
        <FaqList locale={locale} />
      </section>
    </DocsShell>
  )
}

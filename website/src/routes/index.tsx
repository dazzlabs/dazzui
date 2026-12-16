import { Badge, Icon, THEME_FAMILY_META, useTheme } from '@dazzlabs/dazzui'
import { ArrowRight16Regular } from '@fluentui/react-icons'
import { createFileRoute, useNavigate } from '@tanstack/react-router'
import { useEffect, type MouseEvent } from 'react'
import { ButtonLink } from '@/components/button-link'
import { CommunitySection } from '@/components/community'
import { Container } from '@/components/container'
import { FaqList } from '@/components/faq-list'
import { FeatureList } from '@/components/feature-list'
import { HeroDemo } from '@/components/hero-demo'
import { SectionCard } from '@/components/section-card'
import { SiteFooter } from '@/components/site-footer'
import { SiteHeader } from '@/components/site-header'
import { cn } from '@/lib/cn'
import {
  defaultLocale,
  getMessages,
  homeLocaleRedirectScript,
  localizedPath,
  type Locale,
} from '@/lib/i18n'
import { platformEntries } from '@/lib/platforms-data'
import { homeGraphJsonLd, jsonLdScript, pageHead } from '@/lib/seo'
import { LOCALE_STORAGE_KEY } from '@/lib/site'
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
  const heroSpace = locale === 'zh' ? '' : ' '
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

  function follow(event: MouseEvent<HTMLAnchorElement>, href: string) {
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
    <div className="relative min-h-svh overflow-x-hidden bg-window">
      <SiteHeader locale={locale} pagePath="/" />
      <div className="hero-gradient absolute inset-x-0 top-0 h-[540px]" />

      <main className="relative">
        {/* Hero */}
        <section className="pt-(--header-height)">
          <Container className="grid grid-cols-1 items-center gap-8 pt-8 pb-12 lg:min-h-[600px] lg:grid-cols-2 lg:gap-12 lg:pt-14 lg:pb-16">
            <div className="order-2 text-center lg:order-1 lg:text-left">
              <h1 className="text-4xl leading-[1.12] font-bold tracking-tight md:text-5xl">
                <span className="block">{copy.home.heroLine1}</span>
                {heroSpace}
                <span className="block">
                  {copy.home.heroLine2}
                  {heroSpace}
                  <span className="text-accent-text">
                    {copy.home.heroHighlight}
                  </span>
                </span>
              </h1>
              <p className="mx-auto mt-5 max-w-xl text-lg leading-8 text-fg-tertiary md:text-xl lg:mx-0">
                {copy.home.heroDescription}
              </p>
              <div className="mt-7 flex flex-wrap items-center justify-center gap-3 lg:justify-start">
                <ButtonLink
                  href={localizedPath(locale, '/components')}
                  onClick={event =>
                    follow(event, localizedPath(locale, '/components'))
                  }
                  variant="filled"
                  size="large"
                >
                  {copy.home.heroPrimaryCta}
                  <Icon icon={ArrowRight16Regular} size={16} />
                </ButtonLink>
                <ButtonLink
                  href={localizedPath(locale, '/docs')}
                  onClick={event =>
                    follow(event, localizedPath(locale, '/docs'))
                  }
                  variant="outlined"
                  tint="neutral"
                  size="large"
                >
                  {copy.home.heroSecondaryCta}
                </ButtonLink>
              </div>
              <p className="mt-4 text-xs text-fg-muted">
                {copy.home.heroLiveHint}
              </p>
            </div>

            <div className="order-1 lg:order-2">
              <div className="relative mx-auto w-full max-w-xl rounded-lg border bg-linear-to-br from-accent/5 via-window to-accent/10 p-2 lg:max-w-none">
                <HeroDemo locale={locale} />
              </div>
            </div>
          </Container>

          {/* Compact stats bar */}
          <Container className="pb-12 md:pb-16">
            <div className="grid grid-cols-2 gap-4 rounded-card border bg-card p-5 sm:grid-cols-4 sm:gap-6">
              {copy.home.stats.map(stat => (
                <div key={stat.label} className="text-center">
                  <p className="type-numeric text-2xl font-bold text-fg md:text-3xl">
                    {stat.value}
                  </p>
                  <p className="mt-1 text-xs text-fg-tertiary sm:text-sm">
                    {stat.label}
                  </p>
                </div>
              ))}
            </div>
          </Container>
        </section>

        {/* Architecture Features */}
        <section id="features" className="scroll-mt-20 border-t py-12 md:py-24">
          <Container>
            <div className="mx-auto mb-8 max-w-2xl text-center md:mb-14">
              <p className="text-sm font-semibold text-accent-text uppercase">
                {copy.home.featuresEyebrow}
              </p>
              <h2 className="mt-3 text-3xl font-bold md:text-4xl">
                {copy.home.featuresTitle}
              </h2>
              <p className="mt-4 text-lg text-fg-tertiary">
                {copy.home.featuresDescription}
              </p>
            </div>

            <FeatureList locale={locale} />
          </Container>
        </section>

        {/* Platform Coverage Overview */}
        <section
          id="platforms"
          className="scroll-mt-20 border-t py-12 md:py-24"
        >
          <Container>
            <div className="mx-auto mb-8 max-w-2xl text-center md:mb-12">
              <p className="text-sm font-semibold text-accent-text uppercase">
                {copy.home.platformsEyebrow}
              </p>
              <h2 className="mt-3 text-3xl font-bold md:text-4xl">
                {copy.home.platformsTitle}
              </h2>
              <p className="mt-4 text-lg text-fg-tertiary">
                {copy.home.platformsDescription}
              </p>
            </div>

            <div className="landing-reveal-group grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
              {platformEntries.slice(0, 6).map(item => (
                <SectionCard
                  key={item.id}
                  variant="outlined"
                  title={item.toolkit}
                  description={item.summary[locale]}
                  actions={
                    <Badge variant="outlined" tint="neutral" size="small">
                      {item.language}
                    </Badge>
                  }
                  className="p-5"
                >
                  <div className="mt-auto flex items-center justify-between pt-3 text-xs text-fg-tertiary">
                    <span className="font-mono">{item.packageName}</span>
                    <Badge
                      variant="tinted"
                      tint={
                        item.conformanceTier === 'reference'
                          ? 'primary'
                          : 'success'
                      }
                      size="small"
                    >
                      {item.conformanceLabel[locale]}
                    </Badge>
                  </div>
                </SectionCard>
              ))}
            </div>

            <div className="mt-8 flex justify-center md:mt-10">
              <ButtonLink
                href={localizedPath(locale, '/platforms')}
                onClick={event =>
                  follow(event, localizedPath(locale, '/platforms'))
                }
                variant="outlined"
                tint="neutral"
                size="medium"
              >
                {copy.home.platformsCta}
                <Icon icon={ArrowRight16Regular} size={15} />
              </ButtonLink>
            </div>
          </Container>
        </section>

        {/* Interactive Drawn Themes Strip */}
        <section id="themes" className="scroll-mt-20 border-t py-12 md:py-24">
          <Container>
            <div className="mx-auto mb-8 max-w-2xl text-center md:mb-12">
              <p className="text-sm font-semibold text-accent-text uppercase">
                {copy.home.themesEyebrow}
              </p>
              <h2 className="mt-3 text-3xl font-bold md:text-4xl">
                {copy.home.themesTitle}
              </h2>
              <p className="mt-4 text-lg text-fg-tertiary">
                {copy.home.themesDescription}
              </p>
            </div>

            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
              {drawnFamilyDetails.map(item => {
                const active = family === item.family
                const previewTheme = `${item.family}-${appearance}` as const
                return (
                  <button
                    key={item.family}
                    type="button"
                    onClick={() => setFamily(item.family)}
                    aria-pressed={active}
                    data-theme={previewTheme}
                    className={cn(
                      'flex flex-col gap-3 rounded-card border bg-window p-5 text-left text-fg transition-all hover:-translate-y-0.5',
                      active ? 'ring-2 ring-accent' : 'hover:shadow-lift'
                    )}
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-base font-semibold text-fg">
                        {THEME_FAMILY_META[item.family].title}
                      </span>
                      <Badge
                        variant={active ? 'filled' : 'outlined'}
                        tint={active ? 'primary' : 'neutral'}
                        size="small"
                      >
                        {item.geometry[locale]}
                      </Badge>
                    </div>
                    <p className="text-sm leading-6 text-fg-tertiary">
                      {item.character[locale]}
                    </p>
                    <div className="mt-auto flex items-center gap-1.5 pt-2">
                      <span
                        className="h-2.5 flex-1 rounded-pill"
                        style={{ background: 'var(--color-canvas)' }}
                      />
                      <span
                        className="h-2.5 flex-1 rounded-pill"
                        style={{ background: 'var(--color-surface-inset)' }}
                      />
                      <span
                        className="h-2.5 flex-1 rounded-pill"
                        style={{ background: 'var(--accent)' }}
                      />
                    </div>
                  </button>
                )
              })}
            </div>

            <div className="mt-8 flex flex-col items-center gap-3 md:mt-10">
              <p className="text-xs text-fg-muted">
                {copy.home.themesApplyHint}
              </p>
              <ButtonLink
                href={localizedPath(locale, '/themes')}
                onClick={event =>
                  follow(event, localizedPath(locale, '/themes'))
                }
                variant="outlined"
                tint="neutral"
                size="medium"
              >
                {copy.home.themesCta}
                <Icon icon={ArrowRight16Regular} size={15} />
              </ButtonLink>
            </div>
          </Container>
        </section>

        {/* FAQ */}
        <section id="faq" className="scroll-mt-20 border-t py-12 md:py-24">
          <Container className="max-w-3xl">
            <div className="mx-auto max-w-2xl text-center">
              <p className="text-sm font-semibold text-accent-text uppercase">
                {copy.home.faqEyebrow}
              </p>
              <h2 className="mt-3 text-3xl font-bold md:text-4xl">
                {copy.home.faqTitle}
              </h2>
              <p className="mt-4 text-lg text-fg-tertiary">
                {copy.home.faqDescription}
              </p>
            </div>
            <FaqList locale={locale} />
          </Container>
        </section>

        {/* Open Source / Community */}
        <section
          id="community"
          className="scroll-mt-20 border-t py-12 md:py-24"
        >
          <Container>
            <CommunitySection locale={locale} />
          </Container>
        </section>
      </main>

      <SiteFooter locale={locale} />
    </div>
  )
}

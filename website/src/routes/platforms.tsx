import { Badge, THEMES } from '@dazzlabs/dazzui'
import { createFileRoute } from '@tanstack/react-router'
import { DocsShell, type TocItem } from '@/components/docs-shell'
import { PlatformTable } from '@/components/platform-matrix'
import { SectionCard } from '@/components/section-card'
import { getMessages, type Locale } from '@/lib/i18n'
import { desktopPlatforms, mobilePlatforms } from '@/lib/platforms-data'
import { pageHead } from '@/lib/seo'

const defaultCopy = getMessages('en').platformsPage

export const Route = createFileRoute('/platforms')({
  head: () =>
    pageHead({
      locale: 'en',
      path: '/platforms',
      title: defaultCopy.metaTitle,
      description: defaultCopy.metaDescription,
    }),
  component: () => <PlatformsPage locale="en" />,
})

export function PlatformsPage({ locale }: { locale: Locale }) {
  const copy = getMessages(locale).platformsPage
  const isZh = locale === 'zh'

  const toc: TocItem[] = [
    { id: 'desktop', label: copy.desktopHeading, level: 2 },
    { id: 'mobile', label: copy.mobileHeading, level: 2 },
    { id: 'conformance', label: copy.conformanceHeading, level: 2 },
  ]

  return (
    <DocsShell
      locale={locale}
      pagePath="/platforms"
      toc={toc}
      editPath="README.md"
      prev={{
        label: isZh ? '开发指南与 Token' : 'Guides & Tokens',
        href: '/docs',
      }}
      next={{
        label: isZh
          ? `主题实验室 (${THEMES.length})`
          : `Themes Studio (${THEMES.length})`,
        href: '/themes',
      }}
    >
      <header className="mb-8 space-y-3">
        <Badge variant="tinted" size="small">
          {copy.eyebrow}
        </Badge>
        <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">
          {copy.title}
        </h1>
        <p className="text-base leading-7 text-fg-tertiary">
          {copy.description}
        </p>
      </header>

      <div className="space-y-12">
        <section id="desktop" className="scroll-mt-20 space-y-4">
          <div>
            <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
              {copy.desktopHeading}
            </h2>
            <p className="mt-1 text-sm text-fg-tertiary">
              {copy.desktopDescription}
            </p>
          </div>
          <PlatformTable
            locale={locale}
            captionId="desktop-platforms-caption"
            caption={copy.desktopHeading}
            entries={desktopPlatforms}
          />
        </section>

        <section id="mobile" className="scroll-mt-20 space-y-4 border-t pt-8">
          <div>
            <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
              {copy.mobileHeading}
            </h2>
            <p className="mt-1 text-sm text-fg-tertiary">
              {copy.mobileDescription}
            </p>
          </div>
          <PlatformTable
            locale={locale}
            captionId="mobile-platforms-caption"
            caption={copy.mobileHeading}
            entries={mobilePlatforms}
          />
        </section>

        <section
          id="conformance"
          className="scroll-mt-20 space-y-4 border-t pt-8"
        >
          <div>
            <h2 className="text-xl font-bold tracking-tight sm:text-2xl">
              {copy.conformanceHeading}
            </h2>
            <p className="mt-1 text-sm text-fg-tertiary">
              {copy.conformanceDescription}
            </p>
          </div>
          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
            {copy.conformancePoints.map(point => (
              <SectionCard
                key={point.title}
                variant="outlined"
                title={point.title}
                className="p-5"
              >
                <p className="text-sm leading-6 text-fg-tertiary">
                  {point.body}
                </p>
              </SectionCard>
            ))}
          </div>
        </section>
      </div>
    </DocsShell>
  )
}

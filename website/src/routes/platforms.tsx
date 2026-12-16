import { createFileRoute } from '@tanstack/react-router'
import { Container } from '@/components/container'
import { PlatformTable } from '@/components/platform-matrix'
import { SectionCard } from '@/components/section-card'
import { SitePage } from '@/components/site-page'
import { SubpageHeader } from '@/components/subpage-header'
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

  return (
    <SitePage locale={locale} pagePath="/platforms">
      <SubpageHeader
        eyebrow={copy.eyebrow}
        title={copy.title}
        description={copy.description}
      />

      <section className="pb-12 md:pb-20">
        <Container className="space-y-14">
          <div id="desktop" className="scroll-mt-24 space-y-5">
            <div>
              <h2 className="text-2xl font-bold md:text-3xl">
                {copy.desktopHeading}
              </h2>
              <p className="mt-2 text-base text-fg-tertiary">
                {copy.desktopDescription}
              </p>
            </div>
            <PlatformTable
              locale={locale}
              captionId="desktop-platforms-caption"
              caption={copy.desktopHeading}
              entries={desktopPlatforms}
            />
          </div>

          <div id="mobile" className="scroll-mt-24 space-y-5">
            <div>
              <h2 className="text-2xl font-bold md:text-3xl">
                {copy.mobileHeading}
              </h2>
              <p className="mt-2 text-base text-fg-tertiary">
                {copy.mobileDescription}
              </p>
            </div>
            <PlatformTable
              locale={locale}
              captionId="mobile-platforms-caption"
              caption={copy.mobileHeading}
              entries={mobilePlatforms}
            />
          </div>

          <div
            id="conformance"
            className="scroll-mt-24 space-y-6 border-t pt-12"
          >
            <div className="max-w-2xl">
              <h2 className="text-2xl font-bold md:text-3xl">
                {copy.conformanceHeading}
              </h2>
              <p className="mt-2 text-base text-fg-tertiary">
                {copy.conformanceDescription}
              </p>
            </div>
            <div className="grid grid-cols-1 gap-5 md:grid-cols-3">
              {copy.conformancePoints.map(point => (
                <SectionCard
                  key={point.title}
                  variant="outlined"
                  title={point.title}
                  className="p-6"
                >
                  <p className="text-sm leading-6 text-fg-tertiary">
                    {point.body}
                  </p>
                </SectionCard>
              ))}
            </div>
          </div>
        </Container>
      </section>
    </SitePage>
  )
}

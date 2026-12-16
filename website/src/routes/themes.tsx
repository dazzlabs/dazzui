import { createFileRoute } from '@tanstack/react-router'
import { Container } from '@/components/container'
import { SitePage } from '@/components/site-page'
import { SubpageHeader } from '@/components/subpage-header'
import { ThemeStudio } from '@/components/theme-studio'
import { getMessages, type Locale } from '@/lib/i18n'
import { pageHead } from '@/lib/seo'

const defaultCopy = getMessages('en').themesPage

export const Route = createFileRoute('/themes')({
  head: () =>
    pageHead({
      locale: 'en',
      path: '/themes',
      title: defaultCopy.metaTitle,
      description: defaultCopy.metaDescription,
    }),
  component: () => <ThemesPage locale="en" />,
})

export function ThemesPage({ locale }: { locale: Locale }) {
  const copy = getMessages(locale).themesPage

  return (
    <SitePage locale={locale} pagePath="/themes">
      <SubpageHeader
        eyebrow={copy.eyebrow}
        title={copy.title}
        description={copy.description}
      />
      <section className="pb-16 md:pb-24">
        <Container>
          <ThemeStudio locale={locale} />
        </Container>
      </section>
    </SitePage>
  )
}

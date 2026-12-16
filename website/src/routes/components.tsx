import { Icon } from '@dazzlabs/dazzui'
import { ArrowUpRight16Regular } from '@fluentui/react-icons'
import { createFileRoute } from '@tanstack/react-router'
import { ButtonLink } from '@/components/button-link'
import { ComponentGallery } from '@/components/component-gallery'
import { Container } from '@/components/container'
import { SitePage } from '@/components/site-page'
import { SubpageHeader } from '@/components/subpage-header'
import { getMessages, type Locale } from '@/lib/i18n'
import { pageHead } from '@/lib/seo'
import { githubRepoUrl } from '@/lib/site'

const defaultCopy = getMessages('en').componentsPage

export const Route = createFileRoute('/components')({
  head: () =>
    pageHead({
      locale: 'en',
      path: '/components',
      title: defaultCopy.metaTitle,
      description: defaultCopy.metaDescription,
    }),
  component: () => <ComponentsPage locale="en" />,
})

export function ComponentsPage({ locale }: { locale: Locale }) {
  const copy = getMessages(locale).componentsPage

  return (
    <SitePage locale={locale} pagePath="/components">
      <SubpageHeader
        eyebrow={copy.eyebrow}
        title={copy.title}
        description={copy.description}
      >
        <ButtonLink
          href={`${githubRepoUrl}/tree/main/packages/js/dazzui/example`}
          target="_blank"
          rel="noopener noreferrer"
          variant="outlined"
          tint="neutral"
          size="small"
        >
          {copy.openPlayground}
          <Icon icon={ArrowUpRight16Regular} size={14} />
        </ButtonLink>
      </SubpageHeader>
      <section className="pb-16 md:pb-24">
        <Container>
          <ComponentGallery locale={locale} />
        </Container>
      </section>
    </SitePage>
  )
}

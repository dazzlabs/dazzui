import { CodeBlock, Icon } from '@dazzlabs/dazzui'
import { ArrowUpRight16Regular } from '@fluentui/react-icons'
import { createFileRoute } from '@tanstack/react-router'
import { ButtonLink } from '@/components/button-link'
import { Container } from '@/components/container'
import { SectionCard } from '@/components/section-card'
import { SitePage } from '@/components/site-page'
import { SubpageHeader } from '@/components/subpage-header'
import { docSections } from '@/lib/docs-data'
import { getMessages, type Locale } from '@/lib/i18n'
import { pageHead } from '@/lib/seo'
import { specsUrl } from '@/lib/site'

const defaultCopy = getMessages('en').docsPage

export const Route = createFileRoute('/docs')({
  head: () =>
    pageHead({
      locale: 'en',
      path: '/docs',
      title: defaultCopy.metaTitle,
      description: defaultCopy.metaDescription,
    }),
  component: () => <DocsPage locale="en" />,
})

export function DocsPage({ locale }: { locale: Locale }) {
  const copy = getMessages(locale).docsPage

  return (
    <SitePage locale={locale} pagePath="/docs">
      <SubpageHeader
        eyebrow={copy.eyebrow}
        title={copy.title}
        description={copy.description}
      >
        <ButtonLink
          href={specsUrl}
          target="_blank"
          rel="noopener noreferrer"
          variant="outlined"
          tint="neutral"
          size="small"
        >
          {copy.specsCta}
          <Icon icon={ArrowUpRight16Regular} size={14} />
        </ButtonLink>
      </SubpageHeader>

      <section className="pb-16 md:pb-24">
        <Container className="grid grid-cols-1 gap-8 lg:grid-cols-[220px_1fr] lg:items-start">
          {/* Table of contents */}
          <aside className="hidden lg:sticky lg:top-24 lg:block">
            <p className="mb-3 text-xs font-bold tracking-wide text-fg uppercase">
              {copy.tocHeading}
            </p>
            <nav aria-label={copy.tocHeading} className="flex flex-col gap-2">
              {docSections.map(section => (
                <a
                  key={section.id}
                  href={`#${section.id}`}
                  className="text-sm text-fg-tertiary transition-colors hover:text-fg"
                >
                  {section.title[locale]}
                </a>
              ))}
            </nav>
          </aside>

          {/* Documentation cards */}
          <div className="space-y-6">
            {docSections.map(section => (
              <SectionCard
                key={section.id}
                id={section.id}
                variant="outlined"
                title={section.title[locale]}
                description={section.summary[locale]}
                className="scroll-mt-24 p-6"
              >
                <div className="space-y-4 pt-2">
                  {section.paragraphs[locale].map((paragraph, index) => (
                    <p
                      key={index}
                      className="text-sm leading-7 text-fg-secondary"
                    >
                      {paragraph}
                    </p>
                  ))}
                  {section.code && (
                    <CodeBlock
                      title={section.codeTitle}
                      language={section.codeLanguage}
                      code={section.code}
                      copyable
                    />
                  )}
                </div>
              </SectionCard>
            ))}
          </div>
        </Container>
      </section>
    </SitePage>
  )
}

import { Badge, CodeBlock, Icon } from '@dazzlabs/dazzui'
import { ArrowUpRight16Regular } from '@fluentui/react-icons'
import { createFileRoute } from '@tanstack/react-router'
import { ButtonLink } from '@/components/button-link'
import { DocsShell, type TocItem } from '@/components/docs-shell'
import { SectionCard } from '@/components/section-card'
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
  const isZh = locale === 'zh'

  const toc: TocItem[] = docSections.map(section => ({
    id: section.id,
    label: section.title[locale],
    level: 2,
  }))

  return (
    <DocsShell
      locale={locale}
      pagePath="/docs"
      toc={toc}
      editPath="specs/README.md"
      prev={{
        label: isZh ? '概览与快速开始' : 'Overview',
        href: '/',
      }}
      next={{
        label: isZh ? '全平台矩阵' : 'Platform Matrix',
        href: '/platforms',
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
        <div className="pt-1">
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
        </div>
      </header>

      <div className="space-y-6">
        {docSections.map(section => (
          <SectionCard
            key={section.id}
            id={section.id}
            variant="outlined"
            title={section.title[locale]}
            description={section.summary[locale]}
            className="scroll-mt-20 p-6"
          >
            <div className="space-y-4 pt-2">
              {section.paragraphs[locale].map((paragraph, index) => (
                <p key={index} className="text-sm leading-7 text-fg-secondary">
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
    </DocsShell>
  )
}

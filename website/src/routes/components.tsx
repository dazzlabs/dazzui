import { Badge, THEMES } from '@dazzlabs/dazzui'
import { createFileRoute } from '@tanstack/react-router'
import { AllComponentsGrid } from '@/components/all-components-grid'
import { DocsShell, type TocItem } from '@/components/docs-shell'
import { getMessages, type Locale } from '@/lib/i18n'
import { pageHead } from '@/lib/seo'
import { CATALOG_STORIES, COMPONENT_CATEGORIES } from '@/lib/stories-catalog'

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
  const isZh = locale === 'zh'

  const toc: TocItem[] = COMPONENT_CATEGORIES.map(category => ({
    id: category.id,
    label: category.label[locale],
    level: 2,
  }))

  return (
    <DocsShell
      locale={locale}
      pagePath="/components"
      toc={toc}
      editPath="packages/js/dazzui/example/src/stories/index.ts"
      prev={{
        label: isZh
          ? `主题实验室 (${THEMES.length})`
          : `Themes Studio (${THEMES.length})`,
        href: '/themes',
      }}
      next={
        CATALOG_STORIES[0]
          ? {
              label: CATALOG_STORIES[0].name,
              href: `/components/${CATALOG_STORIES[0].id}`,
            }
          : undefined
      }
    >
      <header className="mb-8 space-y-3">
        <div className="flex items-center gap-2">
          <Badge variant="tinted" size="small">
            {copy.eyebrow}
          </Badge>
          <Badge variant="outlined" tint="neutral" size="small">
            {CATALOG_STORIES.length} {isZh ? '个组件' : 'components'}
          </Badge>
        </div>
        <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">
          {isZh ? '全部组件' : 'All components'}
        </h1>
        <p className="text-base leading-7 text-fg-tertiary">
          {copy.description}
        </p>
      </header>

      <AllComponentsGrid locale={locale} />
    </DocsShell>
  )
}

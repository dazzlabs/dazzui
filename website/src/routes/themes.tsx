import { Badge } from '@dazzlabs/dazzui'
import { createFileRoute } from '@tanstack/react-router'
import { DocsShell, type TocItem } from '@/components/docs-shell'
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
  const isZh = locale === 'zh'

  const toc: TocItem[] = [
    {
      id: 'theme-browser',
      label: isZh ? '主题浏览器' : 'Theme browser',
      level: 2,
    },
    {
      id: 'semantic-tokens',
      label: copy.tokenRampHeading,
      level: 2,
    },
  ]

  return (
    <DocsShell
      locale={locale}
      pagePath="/themes"
      toc={toc}
      editPath="specs/themes.md"
      prev={{
        label: isZh ? '全平台矩阵' : 'Platform Matrix',
        href: '/platforms',
      }}
      next={{
        label: isZh ? '全部组件总览' : 'All components',
        href: '/components',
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

      <div id="theme-browser" className="scroll-mt-20">
        <ThemeStudio locale={locale} />
      </div>
    </DocsShell>
  )
}

import { createFileRoute, notFound } from '@tanstack/react-router'
import { notFoundHead } from '@/components/not-found-page'
import { defaultLocale, getMessages, isLocale } from '@/lib/i18n'
import { homeGraphJsonLd, jsonLdScript, pageHead } from '@/lib/seo'
import { HomePage } from './index'

export const Route = createFileRoute('/$locale')({
  beforeLoad: ({ params }) => {
    if (!isLocale(params.locale) || params.locale === defaultLocale) {
      throw notFound()
    }
  },
  head: ({ params }) => {
    if (!isLocale(params.locale) || params.locale === defaultLocale) {
      return notFoundHead()
    }
    const copy = getMessages(params.locale)
    return {
      ...pageHead({
        locale: params.locale,
        path: '/',
        title: copy.metadata.title,
        description: copy.metadata.description,
        markdownPath: `/${params.locale}/llms.txt`,
      }),
      scripts: [jsonLdScript(homeGraphJsonLd(params.locale))],
    }
  },
  component: LocaleHomeComponent,
})

function LocaleHomeComponent() {
  const { locale } = Route.useParams()
  if (!isLocale(locale) || locale === defaultLocale) return null
  return <HomePage locale={locale} />
}

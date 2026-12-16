import { createFileRoute, notFound } from '@tanstack/react-router'
import { notFoundHead } from '@/components/not-found-page'
import { defaultLocale, getMessages, isLocale } from '@/lib/i18n'
import { pageHead } from '@/lib/seo'
import { ComponentsPage } from './components'

export const Route = createFileRoute('/$locale_/components')({
  beforeLoad: ({ params }) => {
    if (!isLocale(params.locale) || params.locale === defaultLocale) {
      throw notFound()
    }
  },
  head: ({ params }) => {
    if (!isLocale(params.locale) || params.locale === defaultLocale) {
      return notFoundHead()
    }
    const copy = getMessages(params.locale).componentsPage
    return pageHead({
      locale: params.locale,
      path: '/components',
      title: copy.metaTitle,
      description: copy.metaDescription,
    })
  },
  component: () => {
    const { locale } = Route.useParams()
    if (!isLocale(locale) || locale === defaultLocale) return null
    return <ComponentsPage locale={locale} />
  },
})

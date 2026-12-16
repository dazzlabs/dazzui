import { createFileRoute, notFound } from '@tanstack/react-router'
import { notFoundHead } from '@/components/not-found-page'
import { defaultLocale, getMessages, isLocale } from '@/lib/i18n'
import { pageHead } from '@/lib/seo'
import { ThemesPage } from './themes'

export const Route = createFileRoute('/$locale_/themes')({
  beforeLoad: ({ params }) => {
    if (!isLocale(params.locale) || params.locale === defaultLocale) {
      throw notFound()
    }
  },
  head: ({ params }) => {
    if (!isLocale(params.locale) || params.locale === defaultLocale) {
      return notFoundHead()
    }
    const copy = getMessages(params.locale).themesPage
    return pageHead({
      locale: params.locale,
      path: '/themes',
      title: copy.metaTitle,
      description: copy.metaDescription,
    })
  },
  component: () => {
    const { locale } = Route.useParams()
    if (!isLocale(locale) || locale === defaultLocale) return null
    return <ThemesPage locale={locale} />
  },
})

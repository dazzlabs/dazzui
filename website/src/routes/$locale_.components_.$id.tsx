import { createFileRoute, notFound } from '@tanstack/react-router'
import { ComponentDocPage } from '@/components/component-doc-page'
import { notFoundHead } from '@/components/not-found-page'
import { defaultLocale, isLocale } from '@/lib/i18n'
import { pageHead } from '@/lib/seo'
import { getStoryById } from '@/lib/stories-catalog'

export const Route = createFileRoute('/$locale_/components_/$id')({
  beforeLoad: ({ params }) => {
    if (
      !isLocale(params.locale) ||
      params.locale === defaultLocale ||
      !getStoryById(params.id)
    ) {
      throw notFound()
    }
  },
  head: ({ params }) => {
    if (!isLocale(params.locale) || params.locale === defaultLocale) {
      return notFoundHead()
    }
    const story = getStoryById(params.id)
    if (!story) return notFoundHead(params.locale)
    return pageHead({
      locale: params.locale,
      path: `/components/${story.id}`,
      title: `${story.name} — DazzUI`,
      description: story.summary,
    })
  },
  component: LocaleComponentDetailRoute,
})

function LocaleComponentDetailRoute() {
  const { locale, id } = Route.useParams()
  if (!isLocale(locale) || locale === defaultLocale) return null
  const story = getStoryById(id)
  if (!story) return null
  return <ComponentDocPage locale={locale} story={story} />
}

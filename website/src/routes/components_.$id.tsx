import { createFileRoute, notFound } from '@tanstack/react-router'
import { ComponentDocPage } from '@/components/component-doc-page'
import { notFoundHead } from '@/components/not-found-page'
import { pageHead } from '@/lib/seo'
import { getStoryById } from '@/lib/stories-catalog'

export const Route = createFileRoute('/components_/$id')({
  beforeLoad: ({ params }) => {
    if (!getStoryById(params.id)) throw notFound()
  },
  head: ({ params }) => {
    const story = getStoryById(params.id)
    if (!story) return notFoundHead('en')
    return pageHead({
      locale: 'en',
      path: `/components/${story.id}`,
      title: `${story.name} — DazzUI`,
      description: story.summary,
    })
  },
  component: ComponentDetailRoute,
})

function ComponentDetailRoute() {
  const { id } = Route.useParams()
  const story = getStoryById(id)
  if (!story) return null
  return <ComponentDocPage locale="en" story={story} />
}

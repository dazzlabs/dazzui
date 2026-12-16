import { createFileRoute } from '@tanstack/react-router'
import { notFoundHead, NotFoundPage } from '@/components/not-found-page'

export const Route = createFileRoute('/$')({
  head: () => notFoundHead(),
  component: NotFoundPage,
})

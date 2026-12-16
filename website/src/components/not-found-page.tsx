import { useRouterState } from '@tanstack/react-router'
import {
  getMessages,
  localeFromPath,
  localePath,
  localizedPath,
  type Locale,
} from '@/lib/i18n'
import { ButtonLink } from './button-link'
import { DocsShell } from './docs-shell'

export function notFoundHead(locale: Locale = 'en') {
  const copy = getMessages(locale).notFound
  return {
    meta: [
      { title: copy.metaTitle },
      { name: 'description', content: copy.description },
      { name: 'robots', content: 'noindex' },
    ],
  }
}

export function NotFoundPage() {
  const pathname = useRouterState({ select: state => state.location.pathname })
  const locale = localeFromPath(pathname)
  const copy = getMessages(locale).notFound

  return (
    <DocsShell locale={locale} pagePath={pathname}>
      <div className="py-12">
        <p className="text-xs font-semibold tracking-wider text-accent-text uppercase">
          {copy.eyebrow}
        </p>
        <h1 className="mt-2 text-3xl font-bold tracking-tight sm:text-4xl">
          {copy.title}
        </h1>
        <p className="mt-3 max-w-xl text-base text-fg-tertiary">
          {copy.description}
        </p>
        <div className="mt-6 flex flex-wrap gap-3">
          <ButtonLink href={localePath(locale)} variant="filled" size="medium">
            {copy.home}
          </ButtonLink>
          <ButtonLink
            href={localizedPath(locale, '/components')}
            variant="outlined"
            tint="neutral"
            size="medium"
          >
            {locale === 'zh' ? '浏览组件库' : 'Browse components'}
          </ButtonLink>
        </div>
      </div>
    </DocsShell>
  )
}

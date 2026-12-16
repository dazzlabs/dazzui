import { useRouterState } from '@tanstack/react-router'
import {
  getMessages,
  localeFromPath,
  localePath,
  localizedPath,
  type Locale,
} from '@/lib/i18n'
import { ButtonLink } from './button-link'
import { Container } from './container'
import { SiteFooter } from './site-footer'
import { SiteHeader } from './site-header'
import { SubpageHeader } from './subpage-header'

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
    <div className="relative min-h-svh overflow-x-hidden bg-window">
      <SiteHeader locale={locale} />
      <div className="hero-gradient absolute inset-x-0 top-0 h-96" />
      <main className="relative pt-(--header-height)">
        <SubpageHeader
          eyebrow={copy.eyebrow}
          title={copy.title}
          description={copy.description}
        />
        <section className="pb-12 md:pb-24">
          <Container className="flex flex-wrap justify-center gap-3">
            <ButtonLink
              href={localePath(locale)}
              variant="filled"
              size="medium"
            >
              {copy.home}
            </ButtonLink>
            <ButtonLink
              href={localizedPath(locale, '/docs')}
              variant="outlined"
              tint="neutral"
              size="medium"
            >
              {copy.docs}
            </ButtonLink>
          </Container>
        </section>
      </main>
      <SiteFooter locale={locale} />
    </div>
  )
}

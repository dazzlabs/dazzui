import { Badge } from '@dazzlabs/dazzui'
import { useNavigate } from '@tanstack/react-router'
import type { MouseEvent } from 'react'
import { getMessages, localizedPath, type Locale } from '@/lib/i18n'
import { Container } from './container'
import { Logo } from './logo'

export function SiteFooter({ locale }: { locale: Locale }) {
  const copy = getMessages(locale)
  const navigate = useNavigate()

  function follow(event: MouseEvent<HTMLAnchorElement>, href: string) {
    if (
      event.defaultPrevented ||
      event.button !== 0 ||
      event.metaKey ||
      event.ctrlKey ||
      event.shiftKey ||
      event.altKey
    ) {
      return
    }
    event.preventDefault()
    void navigate({ href, resetScroll: true })
  }

  return (
    <footer className="border-t bg-window">
      <Container className="pt-12 pb-8 md:pt-16">
        <div className="mb-8 grid grid-cols-1 gap-6 text-center sm:grid-cols-3 sm:gap-8 sm:text-left md:mb-12 lg:grid-cols-[2fr_1fr_1fr_1fr] lg:gap-10">
          <div className="flex flex-col items-center gap-3 sm:col-span-3 sm:items-start lg:col-span-1">
            <div className="flex flex-wrap items-center justify-center gap-2 sm:justify-start">
              <Logo className="size-6" />
              <span className="text-lg font-semibold text-fg">
                {copy.header.brand}
              </span>
              <Badge variant="outlined" tint="neutral">
                {copy.footer.licenseBadge}
              </Badge>
            </div>
            <p className="max-w-xs text-sm text-fg-tertiary">
              {copy.footer.tagline}
            </p>
          </div>

          {copy.footer.columns.map(column => (
            <div
              key={column.title}
              className="flex flex-col items-center gap-3 sm:items-start"
            >
              <p className="text-xs font-bold text-fg uppercase">
                {column.title}
              </p>
              <div className="flex flex-wrap justify-center gap-x-5 gap-y-2 sm:flex-col sm:gap-2.5">
                {column.links.map(link => {
                  const isExternal = Boolean(link.external)
                  const isPlainAsset = link.href.endsWith('.txt')
                  const href =
                    isExternal || isPlainAsset
                      ? link.href
                      : localizedPath(locale, link.href)
                  return (
                    <a
                      key={link.label}
                      href={href}
                      target={isExternal ? '_blank' : undefined}
                      rel={isExternal ? 'noopener noreferrer' : undefined}
                      onClick={
                        isExternal || isPlainAsset
                          ? undefined
                          : event => follow(event, href)
                      }
                      className="text-sm text-fg-tertiary transition-colors hover:text-fg"
                    >
                      {link.label}
                    </a>
                  )
                })}
              </div>
            </div>
          ))}
        </div>

        <div className="flex flex-col items-center justify-between gap-4 border-t pt-6 sm:flex-row">
          <span className="text-sm text-fg-tertiary">
            &copy; {new Date().getFullYear()} {copy.footer.copyright}
          </span>
          <span className="text-xs text-fg-muted">
            Built with React, Tailwind CSS v4 &amp; @dazzlabs/dazzui
          </span>
        </div>
      </Container>
    </footer>
  )
}

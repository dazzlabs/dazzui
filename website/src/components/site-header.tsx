import { Button, Divider, Icon } from '@dazzlabs/dazzui'
import {
  ArrowUpRight16Regular,
  Dismiss16Regular,
  Navigation16Regular,
} from '@fluentui/react-icons'
import { useNavigate } from '@tanstack/react-router'
import { useState, type MouseEvent } from 'react'
import { getMessages, localePath, localizedPath, type Locale } from '@/lib/i18n'
import { githubRepoUrl } from '@/lib/site'
import { ButtonLink } from './button-link'
import { Container } from './container'
import { LocaleSwitcher } from './locale-switcher'
import { Logo } from './logo'
import { ThemeSwitcher } from './theme-switcher'

export function SiteHeader({
  locale,
  pagePath = '/',
}: {
  locale: Locale
  pagePath?: string
}) {
  const [open, setOpen] = useState(false)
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

  const navigation = [
    {
      path: '/platforms',
      href: localizedPath(locale, '/platforms'),
      label: copy.header.platforms,
    },
    {
      path: '/themes',
      href: localizedPath(locale, '/themes'),
      label: copy.header.themes,
    },
    {
      path: '/components',
      href: localizedPath(locale, '/components'),
      label: copy.header.components,
    },
    {
      path: '/docs',
      href: localizedPath(locale, '/docs'),
      label: copy.header.docs,
    },
  ] as const

  return (
    <header
      className="fixed inset-x-0 top-0 z-(--layer-window-chrome) h-(--header-height) w-full transition-all duration-300"
      style={{ backdropFilter: 'blur(8px)' }}
    >
      <Container className="flex h-full items-center justify-between gap-2">
        <Button
          variant="plain"
          tint="neutral"
          size="medium"
          className="touch-manipulation lg:hidden"
          onClick={() => setOpen(value => !value)}
          aria-label={open ? copy.header.closeMenu : copy.header.openMenu}
          aria-expanded={open}
        >
          <Icon
            icon={open ? Dismiss16Regular : Navigation16Regular}
            size={18}
          />
          {copy.header.menu}
        </Button>

        <a
          href={localePath(locale)}
          onClick={event => follow(event, localePath(locale))}
          aria-current={pagePath === '/' ? 'page' : undefined}
          className="hidden items-center gap-2.5 rounded-md transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accent-ring/40 lg:flex"
        >
          <Logo className="size-7" />
          <span className="text-lg font-bold tracking-tight text-fg">
            {copy.header.brand}
          </span>
        </a>

        <div className="flex-1" />

        <nav
          aria-label={copy.header.brand}
          className="hidden items-center gap-1 lg:flex"
        >
          {navigation.map(item => (
            <ButtonLink
              key={item.href}
              href={item.href}
              onClick={event => follow(event, item.href)}
              aria-current={pagePath === item.path ? 'page' : undefined}
              className="site-nav-link"
              variant="plain"
              tint="neutral"
              size="medium"
            >
              {item.label}
            </ButtonLink>
          ))}
        </nav>

        <Divider
          orientation="vertical"
          className="mx-2 hidden h-5 self-center lg:block"
        />

        <ThemeSwitcher locale={locale} size="medium" />
        <LocaleSwitcher locale={locale} pagePath={pagePath} />

        <ButtonLink
          href={githubRepoUrl}
          target="_blank"
          rel="noopener noreferrer"
          variant="filled"
          size="medium"
        >
          {copy.header.github}
          <Icon icon={ArrowUpRight16Regular} size={14} />
        </ButtonLink>
      </Container>

      {open && (
        <div className="h-[calc(100svh-var(--header-height))] border-t bg-window/95 px-6 py-6 backdrop-blur lg:hidden">
          <nav aria-label={copy.header.brand} className="flex flex-col gap-3">
            <a
              href={localePath(locale)}
              aria-current={pagePath === '/' ? 'page' : undefined}
              className="text-2xl font-medium text-fg"
              onClick={event => {
                setOpen(false)
                follow(event, localePath(locale))
              }}
            >
              {copy.header.home}
            </a>
            {navigation.map(item => (
              <a
                key={item.href}
                href={item.href}
                aria-current={pagePath === item.path ? 'page' : undefined}
                className="text-2xl font-medium text-fg"
                onClick={event => {
                  setOpen(false)
                  follow(event, item.href)
                }}
              >
                {item.label}
              </a>
            ))}
          </nav>
        </div>
      )}
    </header>
  )
}

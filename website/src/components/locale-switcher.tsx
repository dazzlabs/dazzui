import { Icon, IconButton, Menu } from '@dazzlabs/dazzui'
import { Translate16Regular } from '@fluentui/react-icons'
import { useNavigate } from '@tanstack/react-router'
import { useEffect, useLayoutEffect } from 'react'
import { getMessages, localizedPath, locales, type Locale } from '@/lib/i18n'
import { LOCALE_STORAGE_KEY } from '@/lib/site'

const scrollKey = 'dazzui-site-locale-scroll'

interface SavedPosition {
  anchor: string | null
  offset: number
}

const useIsomorphicLayoutEffect =
  typeof window === 'undefined' ? useEffect : useLayoutEffect

function savePosition() {
  let anchor: HTMLElement | null = null
  for (const element of document.querySelectorAll<HTMLElement>('main [id]')) {
    if (element.getBoundingClientRect().top <= 1) anchor = element
  }
  const position: SavedPosition = anchor
    ? { anchor: anchor.id, offset: -anchor.getBoundingClientRect().top }
    : { anchor: null, offset: window.scrollY }
  window.sessionStorage.setItem(scrollKey, JSON.stringify(position))
}

function restorePosition() {
  const saved = window.sessionStorage.getItem(scrollKey)
  if (!saved) return
  window.sessionStorage.removeItem(scrollKey)
  const { anchor, offset } = JSON.parse(saved) as SavedPosition
  const element = anchor ? document.getElementById(anchor) : null
  const base = element
    ? element.getBoundingClientRect().top + window.scrollY
    : 0
  window.scrollTo({ top: base + offset, behavior: 'instant' })
}

export function LocaleSwitcher({
  locale,
  pagePath = '/',
}: {
  locale: Locale
  pagePath?: string
}) {
  const copy = getMessages(locale)
  const navigate = useNavigate()

  useIsomorphicLayoutEffect(() => {
    try {
      restorePosition()
    } catch {
      // Ignore unavailable storage.
    }
  }, [])

  return (
    <Menu
      trigger={
        <IconButton
          size="medium"
          label={`${copy.header.language}: ${copy.languageName}`}
        >
          <Icon icon={Translate16Regular} />
        </IconButton>
      }
      items={locales.map(item => ({
        label: copy.languages[item],
        checked: item === locale,
        onSelect: () => {
          try {
            window.localStorage.setItem(LOCALE_STORAGE_KEY, item)
          } catch {
            // Private mode fallback.
          }
          let saved = false
          try {
            savePosition()
            saved = true
          } catch {
            // Ignore unavailable sessionStorage.
          }
          void navigate({
            href: localizedPath(item, pagePath),
            resetScroll: !saved,
          })
        },
      }))}
    />
  )
}

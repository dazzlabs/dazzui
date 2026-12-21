import {
  ThemeProvider,
  TooltipProvider,
  themeInitScript,
  useTheme,
} from '@dazzlabs/dazzui'
import {
  createRootRoute,
  HeadContent,
  Outlet,
  Scripts,
  useRouterState,
} from '@tanstack/react-router'
import { loadOmarchy } from '@dazzlabs/dazzui/omarchy'
import { useEffect, type CSSProperties, type ReactNode } from 'react'
import '../styles.css'
import { NotFoundPage } from '@/components/not-found-page'
import { languageTags, localeFromPath, type Locale } from '@/lib/i18n'
import {
  siteScale,
  THEME_FAMILY_STORAGE_KEY,
  THEME_MODE_STORAGE_KEY,
} from '@/lib/site'
import { ToolkitProvider } from '@/lib/toolkit-context'

const baseThemeBootScript = themeInitScript({
  defaultFamily: 'bright',
  defaultMode: 'system',
  familyStorageKey: THEME_FAMILY_STORAGE_KEY,
  modeStorageKey: THEME_MODE_STORAGE_KEY,
})

const syncMetaScript = `(function(){try{var m=window.localStorage.getItem(${JSON.stringify(THEME_MODE_STORAGE_KEY)});var meta=document.querySelector('meta[name="color-scheme"]');if(meta)meta.content=(m==='light'||m==='dark')?m:'light dark';}catch(e){}})()`

const bootThemeScript = `${baseThemeBootScript};${syncMetaScript}`

export const Route = createRootRoute({
  head: () => ({
    meta: [
      { charSet: 'utf-8' },
      { name: 'viewport', content: 'width=device-width, initial-scale=1' },
      { name: 'color-scheme', content: 'light dark' },
      { title: 'DazzUI — One Design System, Every Native Toolkit' },
      {
        name: 'description',
        content:
          'One Terrazzo token source and native implementations for React, Flutter, SwiftUI, WinUI 3, GPUI, Native Shell, GTK4, ArkTS, iOS, and Android.',
      },
      {
        name: 'theme-color',
        content: '#fbfaf7',
        media: '(prefers-color-scheme: light)',
      },
      {
        name: 'theme-color',
        content: '#0c141e',
        media: '(prefers-color-scheme: dark)',
      },
    ],
    links: [
      ...(import.meta.env.DEV
        ? [{ rel: 'stylesheet', href: '/src/styles.css?direct' }]
        : []),
      { rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg' },
    ],
  }),
  component: RootComponent,
  notFoundComponent: NotFoundPage,
})

function ThemeStyles() {
  const { family } = useTheme()
  useEffect(() => {
    loadOmarchy(family).catch(console.error)
  }, [family])
  return null
}

function RootComponent() {
  const pathname = useRouterState({ select: state => state.location.pathname })
  const locale = localeFromPath(pathname)
  return (
    <RootDocument locale={locale}>
      <ThemeProvider
        defaultFamily="bright"
        defaultMode="system"
        familyStorageKey={THEME_FAMILY_STORAGE_KEY}
        modeStorageKey={THEME_MODE_STORAGE_KEY}
      >
        <ThemeStyles />
        <ToolkitProvider>
          <TooltipProvider>
            <Outlet />
          </TooltipProvider>
        </ToolkitProvider>
      </ThemeProvider>
    </RootDocument>
  )
}

function RootDocument({
  children,
  locale,
}: {
  children: ReactNode
  locale: Locale
}) {
  return (
    <html
      lang={languageTags[locale]}
      className="theme-root"
      style={{ '--site-scale': siteScale } as CSSProperties}
      suppressHydrationWarning
    >
      <head>
        <HeadContent />
        <script dangerouslySetInnerHTML={{ __html: bootThemeScript }} />
      </head>
      <body>
        {children}
        <Scripts />
      </body>
    </html>
  )
}

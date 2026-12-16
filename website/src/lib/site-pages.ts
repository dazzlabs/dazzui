import { locales, localizedPath, type Locale } from './i18n'

export interface PublicPageEntry {
  path: string
  locales: readonly Locale[]
}

export const publicPageEntries: readonly PublicPageEntry[] = [
  { path: '/', locales },
  { path: '/platforms', locales },
  { path: '/themes', locales },
  { path: '/components', locales },
  { path: '/docs', locales },
]

export const prerenderPaths: readonly string[] = publicPageEntries.flatMap(
  entry => entry.locales.map(locale => localizedPath(locale, entry.path))
)

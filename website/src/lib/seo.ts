import { alternateLinks, localizedPath, type Locale } from './i18n'
import { githubRepoUrl, organizationName, siteName, siteOrigin } from './site'

const ogLocales: Record<Locale, string> = {
  en: 'en_US',
  zh: 'zh_CN',
}

export function pageHead({
  locale,
  path,
  title,
  description,
  markdownPath,
}: {
  locale: Locale
  path: string
  title: string
  description: string
  markdownPath?: string
}) {
  const canonicalUrl = `${siteOrigin}${localizedPath(locale, path)}`
  return {
    meta: [
      { title },
      { name: 'description', content: description },
      { property: 'og:type', content: 'website' },
      { property: 'og:site_name', content: siteName },
      { property: 'og:locale', content: ogLocales[locale] },
      { property: 'og:title', content: title },
      { property: 'og:description', content: description },
      { property: 'og:url', content: canonicalUrl },
      { name: 'twitter:card', content: 'summary_large_image' },
      { name: 'twitter:title', content: title },
      { name: 'twitter:description', content: description },
    ],
    links: [
      { rel: 'canonical', href: canonicalUrl },
      ...alternateLinks(path),
      ...(markdownPath
        ? [
            {
              rel: 'alternate',
              type: 'text/markdown',
              href: `${siteOrigin}${markdownPath}`,
            },
          ]
        : []),
    ],
  }
}

export function jsonLdScript(data: Record<string, unknown>) {
  return {
    type: 'application/ld+json',
    children: JSON.stringify(data),
  }
}

export function homeGraphJsonLd(locale: Locale) {
  return {
    '@context': 'https://schema.org',
    '@graph': [
      {
        '@type': 'Organization',
        '@id': `${siteOrigin}/#organization`,
        name: organizationName,
        url: siteOrigin,
        sameAs: [githubRepoUrl],
      },
      {
        '@type': 'WebSite',
        '@id': `${siteOrigin}/#website`,
        name: siteName,
        url: siteOrigin,
        inLanguage: locale === 'zh' ? 'zh-Hans' : 'en',
        publisher: { '@id': `${siteOrigin}/#organization` },
      },
      {
        '@type': 'SoftwareSourceCode',
        '@id': `${siteOrigin}/#software`,
        name: siteName,
        codeRepository: githubRepoUrl,
        license: 'https://opensource.org/licenses/MIT',
        programmingLanguage: [
          'TypeScript',
          'Dart',
          'Swift',
          'C#',
          'Rust',
          'Kotlin',
          'ArkTS',
        ],
        author: { '@id': `${siteOrigin}/#organization` },
      },
    ],
  }
}

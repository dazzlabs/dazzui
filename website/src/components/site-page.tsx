import type { ReactNode } from 'react'
import type { Locale } from '@/lib/i18n'
import { SiteFooter } from './site-footer'
import { SiteHeader } from './site-header'

export function SitePage({
  locale,
  pagePath,
  children,
}: {
  locale: Locale
  pagePath: string
  children: ReactNode
}) {
  return (
    <div className="relative min-h-svh overflow-x-hidden bg-window">
      <SiteHeader locale={locale} pagePath={pagePath} />
      <div className="hero-gradient absolute inset-x-0 top-0 h-96" />
      <main className="relative pt-(--header-height)">{children}</main>
      <SiteFooter locale={locale} />
    </div>
  )
}

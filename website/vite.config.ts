import { fileURLToPath, URL } from 'node:url'
import { cloudflare } from '@cloudflare/vite-plugin'
import tailwindcss from '@tailwindcss/vite'
import { tanstackStart } from '@tanstack/react-start/plugin/vite'
import react from '@vitejs/plugin-react'
import { defineConfig, type Plugin } from 'vite'
import { alternateLinks, localizedPath } from './src/lib/i18n'
import { buildGeoTextAssets } from './src/lib/llms'
import { siteOrigin } from './src/lib/site'
import { prerenderPaths, publicPageEntries } from './src/lib/site-pages'

function escapeXml(value: string): string {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;')
}

function sitemap(): Plugin {
  const urls = publicPageEntries.flatMap(entry => {
    const alternates = alternateLinks(entry.path)
      .map(
        link =>
          `    <xhtml:link rel="alternate" hreflang="${escapeXml(link.hrefLang)}" href="${escapeXml(link.href)}"/>`
      )
      .join('\n')
    return entry.locales.map(
      locale =>
        `  <url>\n    <loc>${escapeXml(`${siteOrigin}${localizedPath(locale, entry.path)}`)}</loc>\n${alternates}\n  </url>`
    )
  })

  const source = [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">',
    ...urls,
    '</urlset>',
    '',
  ].join('\n')

  return {
    name: 'dazzui:sitemap',
    apply: 'build',
    applyToEnvironment: environment => environment.name === 'client',
    generateBundle() {
      this.emitFile({ type: 'asset', fileName: 'sitemap.xml', source })
    },
  }
}

function llms(): Plugin {
  return {
    name: 'dazzui:llms',
    apply: 'build',
    applyToEnvironment: environment => environment.name === 'client',
    generateBundle() {
      for (const asset of buildGeoTextAssets()) {
        this.emitFile({
          type: 'asset',
          fileName: asset.fileName,
          source: asset.source,
        })
      }
    },
  }
}

export default defineConfig({
  resolve: {
    alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) },
  },
  plugins: [
    cloudflare({ viteEnvironment: { name: 'ssr' } }),
    tailwindcss(),
    tanstackStart({
      router: { routeFileIgnorePattern: '_components' },
      dev: { ssrStyles: { enabled: false } },
      server: { build: { inlineCss: true } },
      pages: prerenderPaths.map(path => ({ path })),
      prerender: {
        enabled: true,
        autoSubfolderIndex: false,
        autoStaticPathsDiscovery: false,
        crawlLinks: false,
        failOnError: true,
        retryCount: 3,
      },
    }),
    react(),
    sitemap(),
    llms(),
  ],
  build: {
    sourcemap: true,
    rollupOptions: {
      output: {
        sourcemapExcludeSources: true,
      },
    },
  },
  server: { port: 3000, strictPort: true },
  preview: { host: '127.0.0.1' },
})

import {
  Badge,
  Button,
  Code,
  PillTabs,
  Progress,
  SegmentedControl,
  Switch,
  THEME_FAMILY_META,
  THEME_GROUPS,
  useTheme,
  type Appearance,
  type ThemeFamily,
  type ThemeGroup,
} from '@dazzlabs/dazzui'
import { loadOmarchy } from '@dazzlabs/dazzui/omarchy'
import { useState, useRef, useEffect } from 'react'
import { cn } from '@/lib/cn'
import { getMessages, type Locale } from '@/lib/i18n'
import {
  drawnFamilyDetails,
  semanticRoleSwatches,
  semanticSurfaceSwatches,
} from '@/lib/themes-data'

function ThemePreviewCard({
  family,
  previewAppearance,
  locale,
  subtitle,
  geometry,
}: {
  family: ThemeFamily
  previewAppearance: Appearance
  locale: Locale
  subtitle?: string
  geometry?: string
}) {
  const copy = getMessages(locale).themesPage
  const { family: activeFamily, appearance, setFamily, setMode } = useTheme()
  const meta = THEME_FAMILY_META[family]
  const preview = useRef<HTMLDivElement>(null)
  useEffect(() => {
    if (meta.group !== 'omarchy' || !preview.current) return
    const observer = new IntersectionObserver(
      entries => {
        if (!entries.some(entry => entry.isIntersecting)) return
        observer.disconnect()
        loadOmarchy(family).catch(console.error)
      },
      { rootMargin: '200px' }
    )
    observer.observe(preview.current)
    return () => observer.disconnect()
  }, [family, meta.group])
  const themeName = `${family}-${previewAppearance}` as const
  const isCurrent = activeFamily === family && appearance === previewAppearance

  function applyThisTheme() {
    setFamily(family)
    setMode(previewAppearance)
  }

  return (
    <div
      ref={preview}
      data-theme-preview=""
      data-theme={themeName}
      className={cn(
        'flex flex-col justify-between gap-4 rounded-card border bg-window p-4 text-fg transition-shadow',
        isCurrent ? 'ring-2 ring-accent' : 'hover:shadow-lift'
      )}
    >
      <div className="flex items-start justify-between gap-2">
        <div>
          <div className="flex items-center gap-2">
            <h3 className="text-base font-semibold text-fg">{meta.title}</h3>
            <Badge
              variant={isCurrent ? 'filled' : 'outlined'}
              tint={isCurrent ? 'primary' : 'neutral'}
              size="small"
            >
              {previewAppearance === 'light'
                ? copy.previewLight
                : copy.previewDark}
            </Badge>
          </div>
          {geometry && (
            <p className="mt-1 text-xs text-fg-tertiary">{geometry}</p>
          )}
        </div>
        <Button
          size="small"
          variant={isCurrent ? 'tinted' : 'outlined'}
          tint={isCurrent ? 'primary' : 'neutral'}
          onClick={applyThisTheme}
        >
          {isCurrent ? copy.activeOnSite : copy.applyToSite}
        </Button>
      </div>

      {subtitle && (
        <p className="text-xs leading-5 text-fg-secondary">{subtitle}</p>
      )}

      {/* Mini surface + controls specimen rendered inside the theme scope */}
      <div className="flex flex-col gap-2.5 rounded-box border bg-card p-3">
        <div className="flex items-center justify-between gap-2">
          <div className="flex items-center gap-1.5">
            <Button variant="filled" size="small" onClick={applyThisTheme}>
              {locale === 'zh' ? '主要' : 'Primary'}
            </Button>
            <Button variant="tinted" size="small" onClick={applyThisTheme}>
              {locale === 'zh' ? '次要' : 'Tinted'}
            </Button>
          </div>
          <Switch
            size="small"
            defaultChecked
            aria-label={`${meta.title} sample toggle`}
          />
        </div>
        <Progress size="small" value={68} />
        <div className="flex items-center gap-1.5 pt-0.5">
          <span
            className="h-3 flex-1 rounded-chip border"
            style={{ background: 'var(--color-canvas)' }}
            title="--color-canvas"
          />
          <span
            className="h-3 flex-1 rounded-chip border"
            style={{ background: 'var(--color-surface-column)' }}
            title="--color-surface-column"
          />
          <span
            className="h-3 flex-1 rounded-chip border"
            style={{ background: 'var(--color-surface-inset)' }}
            title="--color-surface-inset"
          />
          <span
            className="h-3 flex-1 rounded-chip border"
            style={{ background: 'var(--accent)' }}
            title="--accent"
          />
        </div>
      </div>

      <div className="flex items-center justify-between text-[11px] text-fg-tertiary">
        <Code>{themeName}</Code>
        <span>{meta.group}</span>
      </div>
    </div>
  )
}

export function ThemeStudio({ locale }: { locale: Locale }) {
  const copy = getMessages(locale).themesPage
  const { family, appearance } = useTheme()
  const [group, setGroup] = useState<ThemeGroup>('drawn')
  const [previewAppearance, setPreviewAppearance] = useState<Appearance | null>(
    null
  )

  const effectiveAppearance = previewAppearance ?? appearance
  const drawnMap = new Map(drawnFamilyDetails.map(d => [d.family, d]))
  const activeGroupInfo =
    THEME_GROUPS.find(g => g.id === group) ?? THEME_GROUPS[0]

  return (
    <div className="space-y-14">
      {/* Filter & appearance controls */}
      <div className="flex flex-col items-start justify-between gap-4 border-b pb-5 sm:flex-row sm:items-center">
        <PillTabs<ThemeGroup>
          value={group}
          onValueChange={setGroup}
          items={[
            { value: 'drawn', label: copy.groups.drawn },
            { value: 'omarchy', label: copy.groups.omarchy },
          ]}
        />
        <SegmentedControl<Appearance>
          size="small"
          value={effectiveAppearance}
          onValueChange={setPreviewAppearance}
          items={[
            { value: 'light', label: copy.previewLight },
            { value: 'dark', label: copy.previewDark },
          ]}
        />
      </div>

      {/* Theme cards grid */}
      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        {activeGroupInfo.families.map(itemFamily => {
          const detail = drawnMap.get(itemFamily as never)
          return (
            <ThemePreviewCard
              key={`${itemFamily}-${effectiveAppearance}`}
              family={itemFamily}
              previewAppearance={effectiveAppearance}
              locale={locale}
              subtitle={detail?.character[locale]}
              geometry={detail?.geometry[locale]}
            />
          )
        })}
      </div>

      {/* Live semantic tokens inspector for the active site theme */}
      <div id="semantic-tokens" className="scroll-mt-20 border-t pt-10">
        <div className="mb-8 flex flex-wrap items-end justify-between gap-4">
          <div>
            <h2 className="text-2xl font-bold md:text-3xl">
              {copy.tokenRampHeading}
            </h2>
            <p className="mt-2 text-base text-fg-tertiary">
              {copy.tokenRampDescription}
            </p>
          </div>
          <Badge variant="tinted" size="large">
            {THEME_FAMILY_META[family].title} ·{' '}
            {appearance === 'light' ? copy.previewLight : copy.previewDark}
          </Badge>
        </div>

        <div className="space-y-6">
          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-6">
            {semanticSurfaceSwatches.map(swatch => (
              <div
                key={swatch.name}
                className="overflow-hidden rounded-box border bg-card"
              >
                <div
                  className="h-14 w-full border-b"
                  style={{ background: `var(${swatch.cssVar})` }}
                />
                <div className="p-2.5">
                  <p className="text-xs font-semibold text-fg">
                    {swatch.label[locale]}
                  </p>
                  <p className="mt-0.5 truncate font-mono text-[11px] text-fg-tertiary">
                    {swatch.cssVar}
                  </p>
                </div>
              </div>
            ))}
          </div>

          <div className="grid grid-cols-2 gap-3 sm:grid-cols-4 lg:grid-cols-7">
            {semanticRoleSwatches.map(swatch => (
              <div
                key={swatch.name}
                className="overflow-hidden rounded-box border bg-card"
              >
                <div
                  className="h-12 w-full border-b"
                  style={{ background: `var(${swatch.cssVar})` }}
                />
                <div className="p-2.5">
                  <p className="text-xs font-semibold text-fg">
                    {swatch.label[locale]}
                  </p>
                  <p className="mt-0.5 truncate font-mono text-[11px] text-fg-tertiary">
                    {swatch.cssVar}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}

import {
  Icon,
  IconButton,
  Popover,
  SegmentedControl,
  THEME_FAMILY_META,
  useTheme,
  type AppearanceMode,
  type ButtonSize,
} from '@dazzlabs/dazzui'
import {
  Checkmark12Filled,
  Color16Regular,
  WeatherMoon16Regular,
  WeatherSunny16Regular,
} from '@fluentui/react-icons'
import { useEffect } from 'react'
import { cn } from '@/lib/cn'
import { getMessages, type Locale } from '@/lib/i18n'
import { drawnFamilyDetails } from '@/lib/themes-data'

function syncColorSchemeMeta(mode: AppearanceMode) {
  if (typeof document === 'undefined') return
  const meta = document.querySelector<HTMLMetaElement>(
    'meta[name="color-scheme"]'
  )
  if (!meta) return
  meta.content = mode === 'system' ? 'light dark' : mode
}

/**
 * Header theme controls: a Popover palette picker for the six drawn DazzUI
 * theme families + System/Light/Dark appearance, paired with a one-click
 * light/dark quick toggle.
 */
export function ThemeSwitcher({
  locale,
  size = 'medium',
}: {
  locale: Locale
  size?: ButtonSize
}) {
  const copy = getMessages(locale)
  const { family, mode, appearance, setFamily, setMode } = useTheme()

  useEffect(() => {
    syncColorSchemeMeta(mode)
  }, [mode])

  function quickToggleAppearance() {
    const target = appearance === 'dark' ? 'light' : 'dark'
    const systemDark =
      typeof window !== 'undefined' &&
      window.matchMedia('(prefers-color-scheme: dark)').matches
    const systemAppearance = systemDark ? 'dark' : 'light'
    const nextMode: AppearanceMode =
      target === systemAppearance ? 'system' : target
    setMode(nextMode)
  }

  return (
    <div className="flex items-center gap-0.5">
      <Popover
        align="end"
        width={268}
        title={copy.header.themeFamily}
        trigger={
          <IconButton
            size={size}
            label={`${copy.header.themeFamily}: ${THEME_FAMILY_META[family].title}`}
          >
            <Icon icon={Color16Regular} />
          </IconButton>
        }
      >
        <div className="flex flex-col gap-3 pt-1">
          <div className="grid grid-cols-2 gap-1.5">
            {drawnFamilyDetails.map(item => {
              const active = family === item.family
              const swatchAccent =
                appearance === 'dark' ? item.darkAccent : item.lightAccent
              const swatchSurface =
                appearance === 'dark' ? item.darkSurface : item.lightSurface
              return (
                <button
                  key={item.family}
                  type="button"
                  onClick={() => setFamily(item.family)}
                  aria-pressed={active}
                  className={cn(
                    'flex items-center gap-2 rounded-control border px-2.5 py-1.5 text-left text-xs font-medium transition-colors',
                    active
                      ? 'border-accent bg-accent-surface text-fg'
                      : 'border-hairline bg-window text-fg-secondary hover:bg-subtle hover:text-fg'
                  )}
                >
                  <span
                    className="relative flex size-4 shrink-0 items-center justify-center rounded-full border border-hairline-strong"
                    style={{ background: swatchSurface }}
                    aria-hidden="true"
                  >
                    <span
                      className="size-2 rounded-full"
                      style={{ background: swatchAccent }}
                    />
                  </span>
                  <span className="truncate">
                    {THEME_FAMILY_META[item.family].title}
                  </span>
                  {active && (
                    <span className="ml-auto text-accent-text" aria-hidden>
                      <Checkmark12Filled />
                    </span>
                  )}
                </button>
              )
            })}
          </div>

          <div className="border-t pt-2.5">
            <p className="mb-1.5 text-xs font-medium text-fg-tertiary">
              {copy.header.appearance}
            </p>
            <SegmentedControl<AppearanceMode>
              size="small"
              stretch
              value={mode}
              onValueChange={setMode}
              items={[
                { value: 'system', label: copy.header.appearanceSystem },
                { value: 'light', label: copy.header.appearanceLight },
                { value: 'dark', label: copy.header.appearanceDark },
              ]}
            />
          </div>
        </div>
      </Popover>

      <IconButton
        label={copy.header.theme}
        size={size}
        onClick={quickToggleAppearance}
      >
        <span className="hidden dark:contents">
          <Icon icon={WeatherSunny16Regular} />
        </span>
        <span className="contents dark:hidden">
          <Icon icon={WeatherMoon16Regular} />
        </span>
      </IconButton>
    </div>
  )
}

import {
  Badge,
  Drawer,
  Icon,
  IconButton,
  PillTabs,
  SegmentedControl,
  THEME_FAMILY_META,
  THEME_GROUPS,
  useTheme,
  type AppearanceMode,
  type ThemeFamily,
  type ThemeGroup,
} from '@dazzlabs/dazzui'
import { Checkmark12Filled, Settings16Regular } from '@fluentui/react-icons'
import { useNavigate } from '@tanstack/react-router'
import { useEffect, useState } from 'react'
import { cn } from '@/lib/cn'
import { languageNames, locales, localizedPath, type Locale } from '@/lib/i18n'
import { LOCALE_STORAGE_KEY } from '@/lib/site'
import { drawnFamilyDetails } from '@/lib/themes-data'
import {
  CODE_TOOLKITS,
  useToolkit,
  type CodeToolkit,
} from '@/lib/toolkit-context'

function syncColorSchemeMeta(mode: AppearanceMode) {
  if (typeof document === 'undefined') return
  const meta = document.querySelector<HTMLMetaElement>(
    'meta[name="color-scheme"]'
  )
  if (!meta) return
  meta.content = mode === 'system' ? 'light dark' : mode
}

/**
 * MUI-style right-side Settings Drawer: controls Appearance (System / Light /
 * Dark), all 72 DazzUI themes across the 4 theme groups, active code language,
 * and site locale.
 */
export function SettingsDrawer({
  locale,
  pagePath,
  open,
  onOpenChange,
}: {
  locale: Locale
  pagePath: string
  open: boolean
  onOpenChange: (open: boolean) => void
}) {
  const isZh = locale === 'zh'
  const { family, mode, appearance, setFamily, setMode } = useTheme()
  const { codeToolkit, setCodeToolkit } = useToolkit()
  const navigate = useNavigate()
  const [group, setGroup] = useState<ThemeGroup>('drawn')

  useEffect(() => {
    syncColorSchemeMeta(mode)
  }, [mode])

  const drawnMap = new Map(drawnFamilyDetails.map(d => [d.family, d]))
  const activeGroup =
    THEME_GROUPS.find(item => item.id === group) ?? THEME_GROUPS[0]

  function switchLocale(next: Locale) {
    if (next === locale) return
    try {
      window.localStorage.setItem(LOCALE_STORAGE_KEY, next)
    } catch {
      // Ignore blocked storage.
    }
    onOpenChange(false)
    void navigate({
      href: localizedPath(next, pagePath),
      resetScroll: false,
    })
  }

  return (
    <Drawer
      side="right"
      size={340}
      open={open}
      onOpenChange={onOpenChange}
      title={isZh ? '外观与文档设置' : 'Settings'}
      description={
        isZh
          ? '实时切换 DazzUI 72 套主题、明暗外观与默认代码语言'
          : 'Switch any of the 72 DazzUI themes, appearance mode, and code toolkit'
      }
      trigger={
        <IconButton
          size="medium"
          label={isZh ? '打开外观与设置抽屉' : 'Open settings drawer'}
        >
          <Icon icon={Settings16Regular} />
        </IconButton>
      }
    >
      <div className="flex flex-col gap-6 pb-4">
        {/* Mode */}
        <section className="space-y-2">
          <p className="text-xs font-semibold tracking-wide text-fg-tertiary uppercase">
            {isZh ? '外观模式' : 'Mode'}
          </p>
          <SegmentedControl<AppearanceMode>
            size="small"
            stretch
            value={mode}
            onValueChange={setMode}
            items={[
              { value: 'light', label: isZh ? '浅色' : 'Light' },
              { value: 'system', label: isZh ? '跟随系统' : 'System' },
              { value: 'dark', label: isZh ? '深色' : 'Dark' },
            ]}
          />
        </section>

        {/* Language */}
        <section className="space-y-2 border-t pt-5">
          <p className="text-xs font-semibold tracking-wide text-fg-tertiary uppercase">
            {isZh ? '界面语言' : 'Language'}
          </p>
          <SegmentedControl<Locale>
            size="small"
            stretch
            value={locale}
            onValueChange={switchLocale}
            items={locales.map(item => ({
              value: item,
              label: languageNames[item],
            }))}
          />
        </section>

        {/* Default code language */}
        <section className="space-y-2 border-t pt-5">
          <p className="text-xs font-semibold tracking-wide text-fg-tertiary uppercase">
            {isZh ? '默认示例语言' : 'Default code tab'}
          </p>
          <SegmentedControl<CodeToolkit>
            size="small"
            stretch
            value={codeToolkit}
            onValueChange={setCodeToolkit}
            items={CODE_TOOLKITS.map(id => ({
              value: id,
              label:
                id === 'react'
                  ? 'React'
                  : id === 'flutter'
                    ? 'Flutter'
                    : id === 'swiftui'
                      ? 'SwiftUI'
                      : 'GPUI',
            }))}
          />
        </section>

        {/* Theme families (all 36 families x light/dark = 72 themes) */}
        <section className="space-y-3 border-t pt-5">
          <div className="flex items-center justify-between gap-2">
            <p className="text-xs font-semibold tracking-wide text-fg-tertiary uppercase">
              {isZh ? '主题家族' : 'Theme family'}
            </p>
            <Badge variant="tinted" size="small">
              {THEME_FAMILY_META[family].title}
            </Badge>
          </div>

          <PillTabs<ThemeGroup>
            value={group}
            onValueChange={setGroup}
            items={[
              { value: 'drawn', label: isZh ? '自绘' : 'Drawn' },
              { value: 'desktops', label: isZh ? '桌面' : 'OS' },
              { value: 'applications', label: isZh ? '应用' : 'App' },
              { value: 'omarchy', label: 'Omarchy' },
            ]}
          />

          <div className="grid grid-cols-2 gap-1.5">
            {activeGroup.families.map((itemFamily: ThemeFamily) => {
              const active = family === itemFamily
              const detail = drawnMap.get(itemFamily as never)
              const swatchTheme = `${itemFamily}-${appearance}` as const
              return (
                <button
                  key={itemFamily}
                  type="button"
                  onClick={() => setFamily(itemFamily)}
                  aria-pressed={active}
                  className={cn(
                    'flex items-center gap-2 rounded-control border px-2.5 py-2 text-left text-xs font-medium transition-colors',
                    active
                      ? 'border-accent bg-accent-surface text-fg'
                      : 'border-hairline bg-window text-fg-secondary hover:bg-subtle hover:text-fg'
                  )}
                >
                  <span
                    data-theme={swatchTheme}
                    className="flex size-4 shrink-0 items-center justify-center rounded-full border border-hairline-strong bg-window"
                    aria-hidden="true"
                  >
                    <span
                      className="size-2 rounded-full"
                      style={{
                        background: detail
                          ? appearance === 'dark'
                            ? detail.darkAccent
                            : detail.lightAccent
                          : 'var(--accent)',
                      }}
                    />
                  </span>
                  <span className="truncate">
                    {THEME_FAMILY_META[itemFamily].title}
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
        </section>
      </div>
    </Drawer>
  )
}

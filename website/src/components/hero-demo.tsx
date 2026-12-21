import {
  Badge,
  Button,
  Progress,
  SegmentedControl,
  Slider,
  Switch,
  THEME_FAMILY_META,
  WindowFrame,
  useTheme,
  type DrawnThemeFamily,
  type WindowFramePlatform,
} from '@dazzlabs/dazzui'
import { useState } from 'react'
import { cn } from '@/lib/cn'
import { getMessages, type Locale } from '@/lib/i18n'
import { drawnFamilyDetails } from '@/lib/themes-data'

/**
 * Interactive desktop window inside the Hero frame. Renders real DazzUI
 * controls and lets visitors switch theme families and window chrome live.
 */
export function HeroDemo({ locale }: { locale: Locale }) {
  const copy = getMessages(locale)
  const { family, appearance, setFamily } = useTheme()
  const [platform, setPlatform] = useState<WindowFramePlatform>('macos')
  const [contrastGuard, setContrastGuard] = useState(true)
  const [density, setDensity] = useState(76)
  const [selectedFamily, setSelectedFamily] = useState<DrawnThemeFamily | null>(
    null
  )

  const activeFamily =
    selectedFamily ??
    (drawnFamilyDetails.some(item => item.family === family)
      ? (family as DrawnThemeFamily)
      : 'lime')
  const previewTheme = `${activeFamily}-${appearance}` as const
  const isSynced = activeFamily === family

  function pickFamily(next: DrawnThemeFamily) {
    setSelectedFamily(next)
    setFamily(next)
  }

  return (
    <div
      data-theme-preview=""
      data-theme={previewTheme}
      className="flex h-full w-full flex-col justify-between rounded-md bg-canvas/70 p-2.5 text-fg sm:p-3.5"
    >
      <WindowFrame
        platform={platform}
        title={copy.home.heroDemoWindowTitle}
        subtitle={THEME_FAMILY_META[activeFamily].title}
        width="100%"
        className="w-full overflow-hidden border bg-window shadow-window"
      >
        <div className="flex flex-col gap-3.5 p-3.5 sm:p-4">
          {/* Theme family selector strip */}
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap items-center gap-1.5">
              {drawnFamilyDetails.map(item => {
                const active = item.family === activeFamily
                return (
                  <button
                    key={item.family}
                    type="button"
                    onClick={() => pickFamily(item.family)}
                    aria-pressed={active}
                    className={cn(
                      'inline-flex items-center gap-1.5 rounded-pill border px-2.5 py-1 text-xs font-medium transition-colors',
                      active
                        ? 'border-accent bg-accent text-on-accent'
                        : 'border-hairline bg-card text-fg-secondary hover:bg-subtle hover:text-fg'
                    )}
                  >
                    <span
                      className="size-2 rounded-full border border-black/15"
                      data-theme-preview=""
                      data-theme={
                        active ? undefined : `${item.family}-${appearance}`
                      }
                      style={{
                        background: active
                          ? 'var(--on-accent)'
                          : 'var(--accent)',
                      }}
                      aria-hidden="true"
                    />
                    {THEME_FAMILY_META[item.family].title}
                  </button>
                )
              })}
            </div>
            <Badge variant="tinted" tint="success" size="small">
              {isSynced
                ? copy.home.heroDemoLocalOnly
                : copy.home.heroDemoSyncSite}
            </Badge>
          </div>

          {/* Platform chrome switcher */}
          <div className="flex flex-wrap items-center justify-between gap-2 rounded-box border bg-card px-3 py-2">
            <span className="text-xs font-medium text-fg-secondary">
              {locale === 'zh' ? '窗口外观' : 'Window chrome'}
            </span>
            <SegmentedControl<WindowFramePlatform>
              size="small"
              value={platform}
              onValueChange={setPlatform}
              items={[
                { value: 'macos', label: 'macOS' },
                { value: 'windows', label: 'Win 11' },
                { value: 'gnome', label: 'GNOME' },
              ]}
            />
          </div>

          {/* Interactive controls preview */}
          <div className="grid grid-cols-1 gap-3 rounded-box border bg-card p-3 sm:grid-cols-2">
            <div className="flex flex-col justify-between gap-2.5">
              <div className="flex items-center justify-between gap-2">
                <span className="text-xs font-medium text-fg">
                  {locale === 'zh' ? 'WCAG 对比度守卫' : 'WCAG contrast guard'}
                </span>
                <Switch
                  size="small"
                  checked={contrastGuard}
                  onCheckedChange={setContrastGuard}
                  aria-label="WCAG contrast guard"
                />
              </div>
              <div className="space-y-1.5">
                <div className="flex items-center justify-between text-xs text-fg-tertiary">
                  <span>
                    {locale === 'zh' ? '平台一致性覆盖' : 'Conformance pass'}
                  </span>
                  <span className="type-numeric text-fg">{density}%</span>
                </div>
                <Slider
                  size="small"
                  value={density}
                  min={20}
                  max={100}
                  onValueChange={value =>
                    setDensity(Array.isArray(value) ? value[0] : value)
                  }
                  aria-label="Conformance percentage"
                />
              </div>
            </div>

            <div className="flex flex-col justify-between gap-2.5 border-t pt-2.5 sm:border-t-0 sm:border-l sm:pt-0 sm:pl-3">
              <div className="space-y-1.5">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium text-fg">
                    {locale === 'zh' ? 'Token 构建' : 'Token build'}
                  </span>
                  <span className="font-mono text-[11px] text-fg-tertiary">
                    12 targets
                  </span>
                </div>
                <Progress
                  size="small"
                  value={contrastGuard ? density : 42}
                  tint={contrastGuard ? 'primary' : 'warning'}
                />
              </div>

              <div className="flex items-center gap-1.5">
                <Button variant="filled" size="small">
                  {locale === 'zh' ? '生成 Token' : 'Build'}
                </Button>
                <Button variant="outlined" tint="neutral" size="small">
                  {locale === 'zh' ? '校验' : 'Check'}
                </Button>
              </div>
            </div>
          </div>
        </div>
      </WindowFrame>
    </div>
  )
}

import { DazzTokens, THEME_NAMES } from './Tokens'
import { isDarkTheme, isThemeFamily, resolveThemeForMode } from './ThemeAppearance'

export interface DazzPreferenceThemeOption {
  value: string
  label: string
  theme?: string
}

export interface DazzSwatchPalette {
  themeName: string
  surface: string
  column: string
  border: string
  ink: string
  accent: string
  swatchWidth: number
  swatchHeight: number
  radius: number
  hairline: number
  paperPadding: number
  inkHeight: number
  accentHeight: number
  barRadius: number
  ringGap: number
  ringGapColor: string
  ringStroke: number
  ringColor: string
}

/**
 * Resolve the palette name a swatch draws in.
 * Matches React/Flutter: uses `option.theme` when provided (with `""` denoting
 * the `:root` baseline `'lime-light'`), falling back to `option.value`, then
 * `fallback` or `'lime-light'`.
 */
export function resolveSwatchThemeName(
  option: DazzPreferenceThemeOption,
  fallback: string = 'lime-light'
): string {
  const candidate = option.theme !== undefined ? option.theme : option.value
  if (candidate === '') return 'lime-light'
  if (THEME_NAMES.indexOf(candidate) >= 0) return candidate
  if (isThemeFamily(candidate)) {
    return resolveThemeForMode(candidate, isDarkTheme(fallback) ? 'dark' : 'light')
  }
  if (THEME_NAMES.indexOf(fallback) >= 0) return fallback
  return 'lime-light'
}

export function resolveSwatchPalette(
  option: DazzPreferenceThemeOption,
  outerTokens: DazzTokens
): DazzSwatchPalette {
  const themeName = resolveSwatchThemeName(option, outerTokens.name)
  const swatchTokens =
    themeName === outerTokens.name
      ? outerTokens
      : new DazzTokens(themeName, outerTokens.systemStyle)
  const swatchHeight = outerTokens.size('small')
  const radius = Math.min(outerTokens.metric('control.small.radius'), swatchHeight / 2)
  return {
    themeName,
    surface: swatchTokens.color('surface'),
    column: swatchTokens.color('surface-column'),
    border: swatchTokens.color('border-strong'),
    ink: swatchTokens.color('content'),
    accent: swatchTokens.color('primary.500'),
    swatchWidth: swatchHeight * 1.5,
    swatchHeight,
    radius,
    hairline: swatchTokens.metric('stroke.hairline'),
    paperPadding: swatchTokens.metric('spacing.1'),
    inkHeight: swatchTokens.metric('spacing.0.5'),
    accentHeight: swatchTokens.metric('spacing.1.5'),
    barRadius: swatchTokens.metric('spacing.px'),
    ringGap: outerTokens.metric('stroke.hairline'),
    ringGapColor: outerTokens.color('surface'),
    ringStroke: outerTokens.metric('stroke.control'),
    ringColor: outerTokens.paint('outlined', 'border', 'normal', 'primary'),
  }
}

// Fit the fewest lines first, then avoid a short final line for equal previews.
export function swatchRunWidth(widths: number[], gap: number, available: number): number {
  if (widths.length === 0) return 0
  const width = widths[0]
  if (!widths.every((item: number): boolean => item === width)) return available
  const capacity = Math.max(1, Math.floor((available + gap) / (width + gap)))
  const lines = Math.max(1, Math.ceil(widths.length / capacity))
  return Math.min(available, Math.ceil(widths.length / lines) * (width + gap) - gap)
}

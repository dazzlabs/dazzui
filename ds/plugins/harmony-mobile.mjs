import { paintBytes } from '../scripts/tints.mjs'
import { contrastBytes, luminance } from './color-math.mjs'
import { resolveThemes } from './resolve.mjs'
import { color } from './harmony.mjs'

export const defaultMobileFamily = 'cobalt'

const DARK_STEPS = [700, 800, 900, 950]
const LIGHT_STEPS = [400, 300, 200, 100, 50]

/**
 * Pick a filled status color on `tint`'s ramp that clears WCAG AA 4.5:1
 * against `onPrimary` (ArkUI `CustomColors` shares `fontOnPrimary` across
 * `brand`, `warning`, `alert`, and `confirm` fills).
 */
function legibleStatusFill(values, tint, onPrimary, minContrast = 4.5) {
  const id = 'control.color.filled.surface.normal'
  const base = paintBytes(values, id, tint)
  const alpha = values[`${id}.alpha`] ?? 1
  if (!onPrimary || contrastBytes(onPrimary, base) >= minContrast) {
    return color(base, alpha)
  }
  const fgLum = luminance(onPrimary.slice(1).map(v => v / 255))
  const bgLum = luminance(base.slice(1).map(v => v / 255))
  const steps = fgLum >= bgLum ? DARK_STEPS : LIGHT_STEPS
  let best = base
  let bestRatio = contrastBytes(onPrimary, base)
  for (const step of steps) {
    const candidate = values[`color.${tint}.${step}`]
    if (!candidate) continue
    const ratio = contrastBytes(onPrimary, candidate)
    if (ratio >= minContrast) return color(candidate, alpha)
    if (ratio > bestRatio) {
      best = candidate
      bestRatio = ratio
    }
  }
  return color(best, alpha)
}

/** ArkUI owns geometry, type, motion and interaction; ds supplies colors. */
export function mobileColors(values) {
  const role = name => color(values[`color.${name}`])
  const recipe = (variant, part, tint = 'primary', state = 'normal') => {
    const id = `control.color.${variant}.${part}.${state}`
    return color(paintBytes(values, id, tint), values[`${id}.alpha`] ?? 1)
  }
  // Only drawn families have tint profiles. Imported inks are calibrated
  // against paper, and their muted grade can fade on a lifted dark card.
  const drawn = !!values['control.color.tints']
  const accent = recipe('filled', 'surface')
  const emphasis = recipe('plain', 'content')
  const onPrimary = values['color.on-accent']
  return {
    brand: accent,
    warning: legibleStatusFill(values, 'warning', onPrimary),
    alert: legibleStatusFill(values, 'danger', onPrimary),
    confirm: legibleStatusFill(values, 'success', onPrimary),
    fontPrimary: role('content'),
    fontSecondary: role('content-secondary'),
    fontTertiary: role(drawn ? 'content-muted' : 'content-secondary'),
    fontFourth: role('content-faint'),
    fontEmphasize: emphasis,
    fontOnPrimary: role('on-accent'),
    fontOnSecondary: role('on-accent'),
    fontOnTertiary: role('on-accent'),
    fontOnFourth: role('on-accent'),
    iconPrimary: role('content'),
    iconSecondary: role('content-secondary'),
    iconTertiary: role('content-muted'),
    iconFourth: role('border-muted'),
    iconEmphasize: emphasis,
    iconSubEmphasize: recipe('tinted', 'content'),
    iconOnPrimary: role('on-accent'),
    iconOnSecondary: role('on-accent'),
    iconOnTertiary: role('on-accent'),
    iconOnFourth: role('on-accent'),
    backgroundPrimary: role(drawn ? 'canvas' : 'surface'),
    backgroundSecondary: role('surface-column'),
    backgroundTertiary: role('surface-muted'),
    backgroundFourth: role('surface-overlay'),
    backgroundEmphasize: accent,
    compForegroundPrimary: role('content'),
    compBackgroundPrimary: role('surface-raised'),
    compBackgroundPrimaryTran: color(values['color.surface-raised'], 0),
    compBackgroundPrimaryContrary: role('on-accent'),
    compBackgroundGray: role('surface-sunken'),
    compBackgroundSecondary: role('surface-inset'),
    compBackgroundTertiary: role('surface-grouped'),
    compBackgroundEmphasize: accent,
    compBackgroundNeutral: role('content'),
    compEmphasizeSecondary: recipe('tinted', 'surface'),
    compEmphasizeTertiary: recipe('plain', 'surface', 'primary', 'hovered'),
    compDivider: role('border'),
    compCommonContrary: role('on-accent'),
    compBackgroundFocus: accent,
    compFocusedPrimary: role('on-accent'),
    compFocusedSecondary: role('on-accent'),
    compFocusedTertiary: role('on-accent'),
    // State opacity, disabled treatment and transitions remain ArkUI's.
  }
}

export function mobileFamilies(themes) {
  return Object.keys(themes)
    .filter(name => name.endsWith('-light'))
    .map(name => name.slice(0, -6))
    .filter(family => themes[`${family}-dark`])
}

export function generateMobile(themes) {
  const families = mobileFamilies(themes)
  const pascal = family =>
    family
      .split('-')
      .map(word => word[0].toUpperCase() + word.slice(1))
      .join('')
  const cases = families.map(family => {
    const theme = {
      colors: mobileColors(themes[`${family}-light`]),
      darkColors: mobileColors(themes[`${family}-dark`]),
    }
    return `    case DazzThemeFamily.${pascal(family)}:\n      return ${JSON.stringify(theme, null, 2).replace(/\n/g, '\n      ')}`
  })
  return `// Generated by ds/plugins/harmony-mobile.mjs. Do not edit. Run pnpm tokens.
import { CustomTheme } from '@kit.ArkUI'

export enum DazzThemeFamily {
${families.map(family => `  ${pascal(family)} = '${family}'`).join(',\n')}
}

export const DAZZ_DEFAULT_FAMILY: DazzThemeFamily = DazzThemeFamily.${pascal(defaultMobileFamily)}

export const DAZZ_THEME_FAMILIES: DazzThemeFamily[] = [
${families.map(family => `  DazzThemeFamily.${pascal(family)}`).join(',\n')}
]

/** Fresh scopes never share mutable color objects. ArkUI chooses the appearance. */
export function dazzTheme(family: DazzThemeFamily = DAZZ_DEFAULT_FAMILY): CustomTheme {
  switch (family) {
${cases.join('\n')}
    default:
      throw new Error('Unknown DazzUI mobile family: ' + family)
  }
}
`
}

export default function harmonyMobilePlugin({ modeSelectors = [] } = {}) {
  return {
    name: '@dazzlabs/dazzui-ds-plugin-harmony-mobile',
    build({ tokens, outputFile }) {
      outputFile(
        'harmony-mobile/DazzThemes.ets',
        generateMobile(resolveThemes(tokens, modeSelectors))
      )
    },
  }
}

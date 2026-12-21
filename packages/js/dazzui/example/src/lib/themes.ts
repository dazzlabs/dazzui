import { loadOmarchy } from '@dazzlabs/dazzui/omarchy'
import { THEME_FAMILY_META, THEME_GROUPS } from '@dazzlabs/dazzui'

/**
 * List the six drawn families first, then Omarchy in the order of
 * `ds/themes/omarchy.yaml`. Bright Light is the default on `:root`,
 * so selecting it removes the `data-theme` attribute.
 */
export interface Family {
  value: string
  title: string
  sourceAppearance?: Mode
}

export interface FamilyGroup {
  title: string
  families: readonly Family[]
}

export const FAMILY_GROUPS: readonly FamilyGroup[] = THEME_GROUPS.map(
  group => ({
    title: group.title,
    families: group.families.map(value => ({
      value,
      title: THEME_FAMILY_META[value].title,
      sourceAppearance: THEME_FAMILY_META[value].sourceAppearance,
    })),
  })
)

export const FAMILIES = FAMILY_GROUPS.flatMap(group => group.families)

export const MODES = [
  { value: 'light', label: 'Light' },
  { value: 'dark', label: 'Dark' },
] as const

export type Mode = (typeof MODES)[number]['value']

export interface Theme {
  family: string
  mode: Mode
}

export const DEFAULT_THEME: Theme = { family: 'bright', mode: 'light' }

export const themeId = ({ family, mode }: Theme) => `${family}-${mode}`

/** A family's name contains hyphens of its own, so the mode is the last part. */
export function parseTheme(id: string | null): Theme {
  const cut = (id ?? '').lastIndexOf('-')
  const family = (id ?? '').slice(0, cut)
  const mode = (id ?? '').slice(cut + 1)
  if (!FAMILIES.some(story => story.value === family)) return DEFAULT_THEME
  if (mode !== 'light' && mode !== 'dark') return DEFAULT_THEME
  return { family, mode }
}

export function applyTheme(root: HTMLElement, theme: Theme) {
  const id = themeId(theme)
  if (id === themeId(DEFAULT_THEME)) root.removeAttribute('data-theme')
  else root.setAttribute('data-theme', id)
  return loadOmarchy(theme.family)
}

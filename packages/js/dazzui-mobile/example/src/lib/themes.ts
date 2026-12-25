import { loadOmarchy } from '@dazzlabs/dazzui/omarchy'
import { loadOmarchy as loadMobileOmarchy } from '@dazzlabs/dazzui-mobile/omarchy'
import { THEME_FAMILY_META, THEME_GROUPS } from '@dazzlabs/dazzui'
import type { Family, ThemeVariant } from '@dazzlabs/dazzui-mobile'
import { useSyncExternalStore } from 'react'

/**
 * Every family the mobile sheet carries, grouped as the desktop example
 * groups them. A family is a pair; which half shows is the mode, and
 * `system` leaves that to the OS, as the native packages do.
 */
export interface FamilyEntry {
  value: Family
  title: string
}

export interface FamilyGroup {
  title: string
  families: readonly FamilyEntry[]
}

export const FAMILY_GROUPS: readonly FamilyGroup[] = THEME_GROUPS.map(
  group => ({
    title: group.title,
    families: group.families.map(value => ({
      value,
      title: THEME_FAMILY_META[value].title,
    })),
  })
)

export const FAMILIES = FAMILY_GROUPS.flatMap(group => group.families)

export const MODES = [
  { value: 'system', label: 'System' },
  { value: 'light', label: 'Light' },
  { value: 'dark', label: 'Dark' },
] as const

export type Mode = (typeof MODES)[number]['value']

export const VARIANTS = [
  { value: 'tinted', label: 'Tinted' },
  { value: 'minimal', label: 'Minimal' },
] as const

export interface Theme {
  family: Family
  mode: Mode
  variant: ThemeVariant
}

export const DEFAULT_THEME: Theme = {
  family: 'lime',
  mode: 'system',
  variant: 'tinted',
}

export const PLATFORMS = [
  { value: 'both', label: 'Both' },
  { value: 'ios', label: 'iOS' },
  { value: 'android', label: 'Android' },
] as const

export type Platforms = (typeof PLATFORMS)[number]['value']

export function parseFamily(value: string | null): Family {
  return FAMILIES.find(family => family.value === value)?.value ?? 'lime'
}

export function parseMode(value: string | null): Mode {
  return MODES.find(mode => mode.value === value)?.value ?? 'system'
}

export function parseVariant(value: string | null): ThemeVariant {
  return VARIANTS.find(variant => variant.value === value)?.value ?? 'tinted'
}

export function parsePlatforms(value: string | null): Platforms {
  return PLATFORMS.find(p => p.value === value)?.value ?? 'both'
}

const query = () => window.matchMedia('(prefers-color-scheme: dark)')

/** Whether the OS is dark right now, re-read when it changes. */
export function useSystemDark() {
  return useSyncExternalStore(
    notify => {
      const media = query()
      media.addEventListener('change', notify)
      return () => media.removeEventListener('change', notify)
    },
    () => query().matches
  )
}

/**
 * The window around the phones is drawn with the desktop kit, whose
 * themes are chosen whole; `system` resolves to the half the OS is
 * showing. Lime Light is what the desktop sheet's `:root` holds, so it
 * is applied by removing `data-theme` rather than writing it.
 */
export function applyTheme(
  root: HTMLElement,
  theme: Theme,
  systemDark: boolean
) {
  const mode =
    theme.mode === 'system' ? (systemDark ? 'dark' : 'light') : theme.mode
  const id = `${theme.family}-${mode}`
  if (id === 'lime-light') root.removeAttribute('data-theme')
  else root.setAttribute('data-theme', id)
  if (theme.variant === 'minimal')
    root.setAttribute('data-theme-variant', 'minimal')
  else root.removeAttribute('data-theme-variant')
  return Promise.all([
    loadOmarchy(theme.family),
    loadMobileOmarchy(theme.family),
  ])
}

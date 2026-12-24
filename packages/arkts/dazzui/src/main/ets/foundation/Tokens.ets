import {
  BASE,
  DEFAULT_THEME_VARIANT,
  DazzThemeVariant,
  MINIMAL_VARIANTS,
  THEMES,
  THEME_NAMES,
} from '../generated/ThemeData'
import {
  DazzTint,
  DazzVariant,
  DazzPart,
  DazzState,
  DazzSize,
  DazzTypography,
  DazzShadow,
  DazzPaint,
} from './TokenTypes'
import { DazzSystemStyle } from './SystemStyleData'

export { THEME_NAMES }

interface ResolvedThemeBundle {
  colors: Record<string, string>
  metrics: Record<string, number>
  typography: Record<string, DazzTypography>
  recipes: Record<string, DazzPaint>
  shadows: Record<string, DazzShadow[]>
}

const THEME_BUNDLE_CACHE: Map<string, ResolvedThemeBundle> = new Map()

// Copy each map once per theme: nested theme scopes share the immutable base
// bundle without deep-copying all 5 maps on every DazzTokens instantiation.
function merge<T>(
  base: Record<string, T>,
  overrides: Record<string, T>
): Record<string, T> {
  const result: Record<string, T> = {}
  for (const key of Object.keys(base)) result[key] = base[key]
  for (const key of Object.keys(overrides)) result[key] = overrides[key]
  return result
}

function resolveBundle(
  name: string,
  variant: DazzThemeVariant = DEFAULT_THEME_VARIANT
): ResolvedThemeBundle {
  const cacheKey = name + ':' + variant
  const cached = THEME_BUNDLE_CACHE.get(cacheKey)
  if (cached) return cached
  const data = THEMES[name]
  let colors = merge(BASE.colors, data.colors)
  let recipes = merge(BASE.recipes, data.recipes)
  if (variant === 'minimal') {
    const half = name.endsWith('-dark') ? 'dark' : 'light'
    const patch = MINIMAL_VARIANTS[half]
    if (patch) {
      colors = merge(colors, patch.colors)
      for (const key of Object.keys(patch.recipes)) {
        const override = patch.recipes[key]
        const existing = recipes[key]
        if (
          existing &&
          Object.keys(override.tints).length > 0 &&
          Object.keys(existing.tints).length > 0
        ) {
          recipes[key] = {
            tints: merge(existing.tints, override.tints),
            shade: existing.shade,
            color: existing.color,
            alpha: existing.alpha,
          }
        } else if (override.color !== '' || override.shade !== 0) {
          recipes[key] = override
        }
      }
    }
  }
  const bundle: ResolvedThemeBundle = {
    colors,
    metrics: merge(BASE.metrics, data.metrics),
    typography: merge(BASE.typography, data.typography),
    recipes,
    shadows: merge(BASE.shadows, data.shadows),
  }
  THEME_BUNDLE_CACHE.set(cacheKey, bundle)
  return bundle
}

export function withAlpha(color: string, alpha: number): string {
  const byte: number = Math.round(
    parseInt(color.slice(1, 3), 16) * Math.max(0, Math.min(1, alpha))
  )
  return '#' + byte.toString(16).padStart(2, '0').toUpperCase() + color.slice(3)
}

export class DazzTokens {
  readonly name: string
  readonly variant: DazzThemeVariant
  private colors: Record<string, string>
  private metrics: Record<string, number>
  private typography: Record<string, DazzTypography>
  private recipes: Record<string, DazzPaint>
  private shadows: Record<string, DazzShadow[]>
  private system?: DazzSystemStyle

  get systemStyle(): DazzSystemStyle | undefined {
    return this.system?.copy()
  }

  constructor(
    name: string = 'lime-light',
    systemStyle?: DazzSystemStyle,
    variant: DazzThemeVariant = DEFAULT_THEME_VARIANT
  ) {
    if (THEME_NAMES.indexOf(name) < 0)
      throw new Error('Unknown DazzUI theme: ' + name)
    this.name = name
    this.variant = variant
    const bundle = resolveBundle(name, variant)
    this.colors = bundle.colors
    this.recipes = bundle.recipes
    this.shadows = bundle.shadows
    this.system = systemStyle?.copy()
    const style = this.system
    if (style) {
      this.typography = merge(bundle.typography, style.typography)
      for (const size of ['small', 'medium', 'large']) {
        this.typography['control.' + size + '.content'] = {
          size:
            size === 'small'
              ? style.smallButtonFontSize
              : style.buttonFontSize,
          leading:
            size === 'small'
              ? style.smallButtonFontSize
              : style.buttonFontSize,
          weight: style.buttonFontWeight,
        }
      }
      const adaptedMetrics: Record<string, number> = {}
      for (const id of Object.keys(bundle.metrics))
        adaptedMetrics[id] = style.metric(id, bundle.metrics[id])
      this.metrics = adaptedMetrics
    } else {
      this.metrics = bundle.metrics
      this.typography = bundle.typography
    }
  }

  color(role: string): string {
    const key = this.colors[role] !== undefined ? role : 'color.' + role
    if (this.colors[key] === undefined)
      throw new Error('Unknown DazzUI color: ' + role)
    return this.colors[key]
  }
  metric(id: string): number {
    if (this.metrics[id] === undefined)
      throw new Error('Unknown DazzUI metric: ' + id)
    return this.metrics[id]
  }
  type(id: string): DazzTypography {
    if (this.typography[id] === undefined)
      throw new Error('Unknown DazzUI type: ' + id)
    const type = this.typography[id]
    return { size: type.size, weight: type.weight, leading: type.leading }
  }
  paint(
    variant: DazzVariant,
    part: DazzPart,
    state: DazzState = 'normal',
    tint: DazzTint = 'primary'
  ): string {
    const recipe = this.recipes[variant + '.' + part + '.' + state]
    if (recipe === undefined) throw new Error('Unknown DazzUI recipe')
    return withAlpha(
      recipe.tints[tint] ?? (recipe.shade === 0 ? recipe.color : this.color(tint + '.' + recipe.shade)),
      recipe.alpha
    )
  }
  focus(): string {
    return this.colors['focus.ring']
  }
  focusGlow(tint: DazzTint = 'primary'): string {
    return this.colors['focus.glow.' + tint]
  }
  scrim(): string {
    return this.colors['dialog.scrim']
  }
  shadow(id: string): DazzShadow[] {
    if (this.shadows[id] === undefined)
      throw new Error('Unknown DazzUI shadow: ' + id)
    return this.shadows[id].map((shadow: DazzShadow): DazzShadow => {
      return {
        x: shadow.x,
        y: shadow.y,
        radius: shadow.radius,
        color: shadow.color,
      }
    })
  }
  /** Stable readonly shadow layer reference for internal renderers (avoids per-hover array cloning). */
  shadowRef(id: string): DazzShadow[] {
    const layers = this.shadows[id]
    if (layers === undefined)
      throw new Error('Unknown DazzUI shadow: ' + id)
    return layers
  }
  size(size: DazzSize, field: string = 'size'): number {
    return this.metric('control.' + size + '.' + field)
  }
  label(size: DazzSize): DazzTypography {
    return this.type('control.' + size + '.content')
  }
  /** Sizes are already resolved to vp. Never let ArkUI scale them a second time. */
  fontSize(value: number): string {
    return value + 'vp'
  }
  fieldSize(size: DazzSize): number {
    return this.system?.fieldHeight ?? this.size(size)
  }
  fieldLabel(size: DazzSize): DazzTypography {
    const style = this.system
    return style
      ? {
          size: style.fieldFontSize,
          leading: style.fieldLineHeight,
          weight: style.fieldFontWeight,
        }
      : this.label(size)
  }
  fieldLineHeight(): number {
    return this.system?.fieldLineHeight ?? this.type('bodySmall').leading
  }
  fieldWeight(): number {
    return this.system?.fieldFontWeight ?? this.type('bodySmall').weight
  }
  fieldPadding(size?: DazzSize): number {
    return this.system?.fieldPadding ?? (size ? this.size(size, 'padding.inline') : this.metric('spacing.3'))
  }
}

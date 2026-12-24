/**
 * Shared sRGB / OKLCH / WCAG 2.1 color math and theme-mode helpers for `ds/`.
 *
 * Centralizes conversions and contrast rules so every platform plugin and
 * build script uses identical math (including WCAG 2.1's 0.04045 threshold).
 */

export const clamp01 = v => Math.min(1, Math.max(0, v))

/** WCAG 2.1 sRGB channel transfer -> linear light. */
export function srgbToLinear(v) {
  return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4
}

/** Linear sRGB -> gamma-encoded sRGB (sign-preserving for gamut tests). */
export function linearToSrgb(v) {
  return v <= 0.0031308
    ? 12.92 * v
    : 1.055 * Math.sign(v) * Math.abs(v) ** (1 / 2.4) - 0.055
}

/**
 * Convert OKLCH `[L, C, h]` to sRGB `[r, g, b]` in `0..1`.
 * Set `radians: true` when `h` is already in radians, and `clamp: false`
 * when callers need out-of-gamut detection.
 */
export function oklchToSrgb([L, C, h], { radians = false, clamp = true } = {}) {
  const rad = radians ? h : (h * Math.PI) / 180
  const a = C * Math.cos(rad)
  const b = C * Math.sin(rad)
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3
  const rgb = [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
  ].map(linearToSrgb)
  return clamp ? rgb.map(clamp01) : rgb
}

/** Convert sRGB `[r, g, b]` in `0..1` to OKLCH `[L, C, hRad]`. */
export function srgbToOklch(rgb) {
  const [r, g, b] = rgb.map(srgbToLinear)
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
  const L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s
  const A = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s
  const B = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s
  return [L, Math.hypot(A, B), Math.atan2(B, A)]
}

/** Parse `#rgb`, `#rrggbb`, `#rrggbbaa` or a Terrazzo color object -> `[r, g, b, a]` in `0..1`. */
export function tokenColorToRgba(value) {
  if (typeof value === 'string' && value.startsWith('#')) {
    const hex = value.slice(1)
    if (hex.length === 3) {
      return [
        parseInt(hex[0] + hex[0], 16) / 255,
        parseInt(hex[1] + hex[1], 16) / 255,
        parseInt(hex[2] + hex[2], 16) / 255,
        1,
      ]
    }
    if (hex.length === 6 || hex.length === 8) {
      return [
        parseInt(hex.slice(0, 2), 16) / 255,
        parseInt(hex.slice(2, 4), 16) / 255,
        parseInt(hex.slice(4, 6), 16) / 255,
        hex.length === 8 ? parseInt(hex.slice(6, 8), 16) / 255 : 1,
      ]
    }
  }
  if (value && typeof value === 'object' && value.colorSpace) {
    if (value.colorSpace === 'srgb') {
      return [
        clamp01(value.components[0]),
        clamp01(value.components[1]),
        clamp01(value.components[2]),
        clamp01(value.alpha ?? 1),
      ]
    }
    if (value.colorSpace === 'oklch') {
      const rgb = oklchToSrgb(value.components)
      return [...rgb, clamp01(value.alpha ?? 1)]
    }
    throw new Error(`Unsupported color space: ${value.colorSpace}`)
  }
  throw new Error(`Unsupported color value: ${JSON.stringify(value)}`)
}

/** Convert a Terrazzo color value to `[a, r, g, b]` integer bytes `0..255`. */
export function tokenColorToArgbBytes(value) {
  const [r, g, b, a] = tokenColorToRgba(value)
  return [a, r, g, b].map(v => Math.round(clamp01(v) * 255))
}

/** Alpha-composite `[r, g, b, a]` over opaque `[r, g, b, ...]` -> `[r, g, b, 1]`. */
export function alphaOver(fg, bg) {
  const a = fg[3] ?? 1
  return [
    fg[0] * a + bg[0] * (1 - a),
    fg[1] * a + bg[1] * (1 - a),
    fg[2] * a + bg[2] * (1 - a),
    1,
  ]
}

/** Composite `[a, r, g, b]` bytes (with optional extra opacity) over `0..1` RGB ground. */
export function compositeBytes([a, r, g, b], groundRgb, opacity = 1) {
  const alpha = (a / 255) * opacity
  return [
    (r / 255) * alpha + groundRgb[0] * (1 - alpha),
    (g / 255) * alpha + groundRgb[1] * (1 - alpha),
    (b / 255) * alpha + groundRgb[2] * (1 - alpha),
  ]
}

/** WCAG 2.1 relative luminance of an opaque sRGB `[r, g, b]` color in `0..1`. */
export function luminance(rgb) {
  const r = srgbToLinear(rgb[0])
  const g = srgbToLinear(rgb[1])
  const b = srgbToLinear(rgb[2])
  return 0.2126 * r + 0.7152 * g + 0.0722 * b
}

/** CIE L* of an opaque sRGB `[r, g, b]` color in `0..1`. */
export function lightness(rgb) {
  const y = luminance(rgb)
  return y > 0.008856 ? 116 * Math.cbrt(y) - 16 : 903.3 * y
}

/** WCAG 2.1 contrast ratio. Composites `fg` over `bg` when `fg` carries alpha. */
export function contrastRatio(fg, bg) {
  const over = fg.length >= 4 && fg[3] < 1 ? alphaOver(fg, bg) : fg
  const l1 = luminance(over)
  const l2 = luminance(bg)
  return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05)
}

/** Contrast ratio between two `[a, r, g, b]` byte colors (with `fg` composited over `bg`). */
export function contrastBytes(fgBytes, bgBytes) {
  const bg = [bgBytes[1] / 255, bgBytes[2] / 255, bgBytes[3] / 255]
  const fg = compositeBytes(fgBytes, bg)
  return contrastRatio(fg, bg)
}

/**
 * Each theme's mode chain in config cascade order, extracted from `modeSelectors`.
 * When `includeDefault` is true, `'lime-light': []` is prepended.
 */
export function collectThemeModes(
  modeSelectors,
  { includeDefault = true, defaultName = 'lime-light' } = {}
) {
  const themes = includeDefault ? new Map([[defaultName, []]]) : new Map()
  for (const { mode, selectors = [] } of modeSelectors) {
    for (const selector of selectors) {
      const name = /\[data-theme='([^']+)'\]/.exec(selector)?.[1]
      if (!name) continue
      if (!themes.has(name)) themes.set(name, [])
      themes.get(name).push(mode)
    }
  }
  return themes
}

/** The mode entry a token takes under `modes`, or `undefined` if no mode matches. */
export function valueForTheme(token, modes) {
  let picked
  for (const mode of modes) {
    if (token.mode?.[mode]) picked = token.mode[mode]
  }
  return picked
}

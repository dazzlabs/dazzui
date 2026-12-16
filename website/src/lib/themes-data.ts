import type { DrawnThemeFamily } from '@dazzlabs/dazzui'
import type { Locale } from './i18n'

export interface DrawnFamilyDescription {
  family: DrawnThemeFamily
  lightAccent: string
  darkAccent: string
  lightSurface: string
  darkSurface: string
  geometry: Record<Locale, string>
  character: Record<Locale, string>
}

export const drawnFamilyDetails: readonly DrawnFamilyDescription[] = [
  {
    family: 'bright',
    lightAccent: '#111c2e',
    darkAccent: '#d6ff3f',
    lightSurface: '#fbfaf7',
    darkSurface: '#0c141e',
    geometry: {
      en: 'Pill controls · warm paper',
      zh: '胶囊控件 · 暖纸底色',
    },
    character: {
      en: 'Warm paper, ink navy, and acid-green highlights. The default :root theme of DazzUI.',
      zh: '暖纸底色、深墨蓝与荧光酸绿高亮，DazzUI 的默认 :root 主题。',
    },
  },
  {
    family: 'studio',
    lightAccent: '#6b4dff',
    darkAccent: '#7c5cff',
    lightSurface: '#ffffff',
    darkSurface: '#18181b',
    geometry: {
      en: 'AppKit baseline · brand violet',
      zh: 'AppKit 基准圆角 · 品牌紫',
    },
    character: {
      en: 'The structural baseline the design was drawn at first, anchored in crisp violet.',
      zh: '整个设计系统的基准骨架，中性灰阶搭配克制锐利的品牌紫。',
    },
  },
  {
    family: 'frost',
    lightAccent: '#0f7a92',
    darkAccent: '#1690a9',
    lightSurface: '#ffffff',
    darkSurface: '#18181b',
    geometry: {
      en: 'Studio geometry · cool teal',
      zh: 'Studio 几何 · 清透青蓝',
    },
    character: {
      en: 'Cool teal that stays legible on both light paper and dark surfaces without a dark corner override.',
      zh: '冷冽清透的青蓝色阶，在浅色与深色画布上天然保持高对比度。',
    },
  },
  {
    family: 'graphite',
    lightAccent: '#3f3f46',
    darkAccent: '#ededf0',
    lightSurface: '#ffffff',
    darkSurface: '#18181b',
    geometry: {
      en: 'Tighter corners · monochrome',
      zh: '紧凑锐利圆角 · 纯粹单色',
    },
    character: {
      en: 'High-contrast neutral ink with one rung tighter radii for focused editorial and coding tools.',
      zh: '低干扰单色阶配合收紧一档的几何圆角，专为专注阅读与开发工具打造。',
    },
  },
  {
    family: 'ember',
    lightAccent: '#ad5717',
    darkAccent: '#d9832e',
    lightSurface: '#ffffff',
    darkSurface: '#18181b',
    geometry: {
      en: 'Studio geometry · warm amber',
      zh: 'Studio 几何 · 暖琥珀铜',
    },
    character: {
      en: 'Earthy amber accents tuned with an explicit dark ramp for low-glare warmth at night.',
      zh: '温润的琥珀铜色阶，并配以专属深色色阶，夜间柔和不刺眼。',
    },
  },
  {
    family: 'nocturne',
    lightAccent: '#5865f2',
    darkAccent: '#7280ff',
    lightSurface: '#ffffff',
    darkSurface: '#161826',
    geometry: {
      en: 'Tighter corners · deep indigo',
      zh: '紧凑圆角 · 深邃靛蓝',
    },
    character: {
      en: 'Tinted midnight surfaces (#161826) with blurple accents and crisp 7–8px corners.',
      zh: '微染靛蓝的午夜暗面（#161826），搭配蓝紫主色与精致的 7–8px 圆角。',
    },
  },
]

export interface TokenSwatchItem {
  name: string
  cssVar: string
  label: Record<Locale, string>
}

export const semanticSurfaceSwatches: readonly TokenSwatchItem[] = [
  {
    name: 'canvas',
    cssVar: '--color-canvas',
    label: { en: 'Canvas', zh: '画布底色' },
  },
  {
    name: 'surface',
    cssVar: '--color-surface',
    label: { en: 'Surface', zh: '窗口表面' },
  },
  {
    name: 'surface-column',
    cssVar: '--color-surface-column',
    label: { en: 'Column / Sidebar', zh: '侧栏表面' },
  },
  {
    name: 'surface-raised',
    cssVar: '--color-surface-raised',
    label: { en: 'Raised', zh: '抬升表面' },
  },
  {
    name: 'surface-inset',
    cssVar: '--color-surface-inset',
    label: { en: 'Inset / Control', zh: '内凹控件面' },
  },
  {
    name: 'surface-sunken',
    cssVar: '--color-surface-sunken',
    label: { en: 'Sunken / Track', zh: '沉降轨道面' },
  },
]

export const semanticRoleSwatches: readonly TokenSwatchItem[] = [
  {
    name: 'accent',
    cssVar: '--accent',
    label: { en: 'Accent', zh: '主强调色' },
  },
  {
    name: 'on-accent',
    cssVar: '--on-accent',
    label: { en: 'On Accent', zh: '强调色文字' },
  },
  {
    name: 'content',
    cssVar: '--color-content',
    label: { en: 'Primary Ink', zh: '主文字' },
  },
  {
    name: 'content-muted',
    cssVar: '--color-content-muted',
    label: { en: 'Muted Ink', zh: '次要文字' },
  },
  {
    name: 'success',
    cssVar: '--success',
    label: { en: 'Success', zh: '成功语义' },
  },
  {
    name: 'warn',
    cssVar: '--warn',
    label: { en: 'Warning', zh: '警告语义' },
  },
  {
    name: 'danger',
    cssVar: '--danger',
    label: { en: 'Danger', zh: '危险语义' },
  },
]

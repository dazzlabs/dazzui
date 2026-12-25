import type { Locale } from './i18n'

export type ConformanceTier =
  | 'reference'
  | 'verified'
  | 'native-color'
  | 'initial'

export interface PlatformEntry {
  id: string
  category: 'desktop' | 'mobile'
  toolkit: string
  packageName: string
  language: string
  path: string
  generatedPath: string
  conformanceTier: ConformanceTier
  summary: Record<Locale, string>
  strategy: Record<Locale, string>
  conformanceLabel: Record<Locale, string>
  runCommand: string
}

export const platformEntries: readonly PlatformEntry[] = [
  {
    id: 'react',
    category: 'desktop',
    toolkit: 'React (Web)',
    packageName: '@dazzlabs/dazzui',
    language: 'TypeScript',
    path: 'packages/js/dazzui',
    generatedPath: 'src/generated/',
    conformanceTier: 'reference',
    summary: {
      en: 'The reference desktop implementation over Base UI headless primitives and plain CSS.',
      zh: '桌面端基准实现，基于 Base UI 无头原语与原生 CSS 自定义属性。',
    },
    strategy: {
      en: 'Base UI behaviour + DazzUI CSS recipes',
      zh: 'Base UI 行为原语 + DazzUI CSS 配方',
    },
    conformanceLabel: {
      en: 'Reference',
      zh: '一致性基准',
    },
    runCommand: 'pnpm example',
  },
  {
    id: 'flutter',
    category: 'desktop',
    toolkit: 'Flutter',
    packageName: 'dazzui',
    language: 'Dart',
    path: 'packages/dart/dazzui',
    generatedPath: 'lib/src/generated/',
    conformanceTier: 'verified',
    summary: {
      en: 'Zero-Material Flutter desktop kit built directly on WidgetsApp with Fluent icons.',
      zh: '零 Material 依赖的 Flutter 桌面组件库，直接构建在 WidgetsApp 之上。',
    },
    strategy: {
      en: 'Custom widgets on WidgetsApp (no Material)',
      zh: '基于 WidgetsApp 自绘控件（无 Material）',
    },
    conformanceLabel: {
      en: 'In default suite',
      zh: '默认一致性套件',
    },
    runCommand: 'cd packages/dart/dazzui/example && flutter run',
  },
  {
    id: 'swiftui',
    category: 'desktop',
    toolkit: 'SwiftUI (macOS)',
    packageName: 'DazzUI',
    language: 'Swift',
    path: 'packages/swift/DazzUI',
    generatedPath: 'Sources/DazzUI/Generated/',
    conformanceTier: 'verified',
    summary: {
      en: 'Native macOS SwiftUI controls drawn to React geometry with native menus and windows.',
      zh: '原生 macOS SwiftUI 实现，精准对齐桌面几何尺度与系统菜单体验。',
    },
    strategy: {
      en: 'SwiftUI views + generated ds tokens',
      zh: 'SwiftUI 视图 + ds 生成常量',
    },
    conformanceLabel: {
      en: 'In default suite',
      zh: '默认一致性套件',
    },
    runCommand: 'open packages/swift/DazzUI/Example',
  },
  {
    id: 'winui3',
    category: 'desktop',
    toolkit: 'WinUI 3',
    packageName: 'DazzUI',
    language: 'C#',
    path: 'packages/csharp/DazzUI',
    generatedPath: 'src/DazzUI/Generated/tokens.json',
    conformanceTier: 'verified',
    summary: {
      en: 'Native WinUI 3 behaviours with shared DazzUI recipes styled through Generic.xaml.',
      zh: '委托 WinUI 3 原生控件行为，通过 Generic.xaml 渲染共享 DazzUI 配方。',
    },
    strategy: {
      en: 'Native WinUI controls + Generic.xaml templates',
      zh: '原生 WinUI 行为 + Generic.xaml 样式模板',
    },
    conformanceLabel: {
      en: 'In default suite',
      zh: '默认一致性套件',
    },
    runCommand: 'pnpm winui3',
  },
  {
    id: 'gpui',
    category: 'desktop',
    toolkit: 'GPUI',
    packageName: 'dazzui',
    language: 'Rust',
    path: 'packages/rust/dazzui',
    generatedPath: 'src/generated/theme_tokens.rs',
    conformanceTier: 'verified',
    summary: {
      en: 'GPU-accelerated Rust desktop UI using const theme structs and optional native OS menus.',
      zh: '基于 GPUI 的 Rust 桌面实现，以 const 结构体承载全量主题，支持原生系统菜单。',
    },
    strategy: {
      en: 'GPUI elements + const theme tokens',
      zh: 'GPUI 元素渲染 + const 主题常量',
    },
    conformanceLabel: {
      en: 'In default suite',
      zh: '默认一致性套件',
    },
    runCommand:
      'cargo run --manifest-path packages/rust/dazzui/Cargo.toml -p dazzui-example',
  },
  {
    id: 'nsh',
    category: 'desktop',
    toolkit: 'Native Shell (NSH)',
    packageName: 'dazzui-nsh',
    language: 'Rust',
    path: 'packages/rust/dazzui-nsh',
    generatedPath: 'src/generated/theme_tokens.rs',
    conformanceTier: 'verified',
    summary: {
      en: 'Native Shell 0.4 views with nsh-base behaviour across macOS, Windows, Linux, and Wasm web.',
      zh: '基于 Native Shell 与 nsh-base，同时覆盖 macOS、Windows、Linux 与 Wasm Web。',
    },
    strategy: {
      en: 'NSH native views + Wasm web target',
      zh: 'NSH 原生视图 + Wasm 浏览器目标',
    },
    conformanceLabel: {
      en: 'In default suite',
      zh: '默认一致性套件',
    },
    runCommand: 'pnpm nsh',
  },
  {
    id: 'gtk4',
    category: 'desktop',
    toolkit: 'GTK4',
    packageName: 'dazzui-gtk4',
    language: 'Rust',
    path: 'packages/rust/dazzui-gtk4',
    generatedPath: 'src/generated/tokens.css',
    conformanceTier: 'initial',
    summary: {
      en: 'gtk4-rs native Linux widgets styled through generated CSS nodes (GTK >= 4.16).',
      zh: '基于 gtk4-rs 的原生 GTK4 控件，通过 ds 生成的 CSS 节点驱动主题外观。',
    },
    strategy: {
      en: 'Native GTK4 widgets + CSS theme tokens',
      zh: '原生 GTK4 控件 + CSS 主题变量',
    },
    conformanceLabel: {
      en: 'Collector ready',
      zh: '已接入采集器',
    },
    runCommand: 'pnpm gtk4',
  },
  {
    id: 'arkts-desktop',
    category: 'desktop',
    toolkit: 'HarmonyOS ArkUI (PC)',
    packageName: '@dazzlabs/dazzui',
    language: 'ArkTS',
    path: 'packages/arkts/dazzui',
    generatedPath: 'src/main/ets/generated/ThemeData.ets',
    conformanceTier: 'initial',
    summary: {
      en: 'Stage-model HarmonyOS PC/2in1 HAR with design & system sizing modes (API 20+).',
      zh: '面向鸿蒙 PC/2in1 的 ArkTS HAR 库，原生支持 design 与 system 双缩放模式。',
    },
    strategy: {
      en: 'Native ArkUI controls + ThemeData.ets',
      zh: '原生 ArkUI 行为 + ThemeData.ets 主题数据',
    },
    conformanceLabel: {
      en: 'Collector ready',
      zh: '已接入采集器',
    },
    runCommand: 'pnpm harmony',
  },
  {
    id: 'swiftui-mobile',
    category: 'mobile',
    toolkit: 'SwiftUI (iOS)',
    packageName: 'DazzUIMobile',
    language: 'Swift',
    path: 'packages/swift/DazzUIMobile',
    generatedPath: 'Sources/DazzUIMobile/Generated/',
    conformanceTier: 'native-color',
    summary: {
      en: 'Pure system iOS SwiftUI controls and SF Symbols styled with DazzUI colour families.',
      zh: '纯粹的 iOS 原生 SwiftUI 控件与 SF Symbols，仅注入 DazzUI 语义色彩。',
    },
    strategy: {
      en: 'System SwiftUI controls + ds colour roles',
      zh: '系统原生 SwiftUI 控件 + ds 色彩角色',
    },
    conformanceLabel: {
      en: 'Native colour-only',
      zh: '原生色彩映射',
    },
    runCommand: 'cd packages/swift/DazzUIMobile && swift test',
  },
  {
    id: 'compose-mobile',
    category: 'mobile',
    toolkit: 'Jetpack Compose (Android)',
    packageName: 'dazzui-mobile',
    language: 'Kotlin',
    path: 'packages/kotlin/dazzui-mobile',
    generatedPath: 'src/main/kotlin/dev/dazzlabs/dazzui/mobile/generated/',
    conformanceTier: 'native-color',
    summary: {
      en: 'Stock AndroidX Compose Material 3 with DazzTheme supplying generated ColorSchemes.',
      zh: '标准 AndroidX Compose Material 3，由 DazzTheme 注入全套 ds 主题色板。',
    },
    strategy: {
      en: 'MaterialTheme.colorScheme + stock M3',
      zh: 'MaterialTheme.colorScheme + 原生 M3 控件',
    },
    conformanceLabel: {
      en: 'Native colour-only',
      zh: '原生色彩映射',
    },
    runCommand: 'cd packages/kotlin/dazzui-mobile && ./gradlew assembleDebug',
  },
  {
    id: 'arkts-mobile',
    category: 'mobile',
    toolkit: 'HarmonyOS ArkUI (Mobile)',
    packageName: '@dazzlabs/dazzui-mobile',
    language: 'ArkTS',
    path: 'packages/arkts/dazzui-mobile',
    generatedPath: 'src/main/ets/generated/DazzThemes.ets',
    conformanceTier: 'native-color',
    summary: {
      en: 'Stock ArkUI mobile controls scoped with DazzMobileTheme and WithTheme (API 20+).',
      zh: '鸿蒙手机与平板原生 ArkUI 控件，通过 DazzMobileTheme / WithTheme 注入色彩。',
    },
    strategy: {
      en: 'ArkUI WithTheme + paired ds families',
      zh: 'ArkUI WithTheme + 成对浅深色家族',
    },
    conformanceLabel: {
      en: 'Native colour-only',
      zh: '原生色彩映射',
    },
    runCommand: 'pnpm harmony:mobile',
  },
  {
    id: 'react-mobile',
    category: 'mobile',
    toolkit: 'React (Mobile Web)',
    packageName: '@dazzlabs/dazzui-mobile',
    language: 'TypeScript',
    path: 'packages/js/dazzui-mobile',
    generatedPath: 'src/generated/mobile.css',
    conformanceTier: 'native-color',
    summary: {
      en: 'Web counterpart rendering iOS Liquid Glass and Android Material 3 Expressive with ds colours.',
      zh: '移动端 Web 实现，在浏览器中呈现 iOS Liquid Glass 与 Android Material 3 Expressive 视觉。',
    },
    strategy: {
      en: 'Base UI + iOS/Android stylesheets + ds colours',
      zh: 'Base UI + iOS/Android 平台样式 + ds 色彩',
    },
    conformanceLabel: {
      en: 'Mobile web parity',
      zh: '移动 Web 对齐',
    },
    runCommand: 'pnpm mobile',
  },
]

export const desktopPlatforms = platformEntries.filter(
  p => p.category === 'desktop'
)
export const mobilePlatforms = platformEntries.filter(
  p => p.category === 'mobile'
)

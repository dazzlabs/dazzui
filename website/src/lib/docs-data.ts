import type { Locale } from './i18n'

export interface DocSection {
  id: string
  title: Record<Locale, string>
  summary: Record<Locale, string>
  paragraphs: Record<Locale, readonly string[]>
  codeTitle?: string
  codeLanguage?: string
  code?: string
}

export const docSections: readonly DocSection[] = [
  {
    id: 'getting-started',
    title: {
      en: 'Quick start in React',
      zh: 'React 快速开始',
    },
    summary: {
      en: 'Install @dazzlabs/dazzui, import the token and component stylesheets, and render accessible controls immediately.',
      zh: '安装 @dazzlabs/dazzui，引入样式表并渲染由 Base UI 驱动的无障碍桌面控件。',
    },
    paragraphs: {
      en: [
        'Each platform package carries its own generated tokens already committed in source, so you never install @dazzlabs/dazzui-ds at runtime. In React, import style.css for tokens and components.css for control recipes.',
        'When pairing with Tailwind CSS v4, place components.css inside layer(components) so Tailwind utilities can refine layout and spacing cleanly.',
      ],
      zh: [
        '每个平台包都已经提交了由 ds 生成的 Token 代码，因此业务项目无需在运行时安装 @dazzlabs/dazzui-ds。在 React 中只需引入 style.css 与 components.css。',
        '配合 Tailwind CSS v4 使用时，将 components.css 放入 layer(components)，即可与工具类自然协作而不会发生层叠冲突。',
      ],
    },
    codeTitle: 'styles.css & App.tsx',
    codeLanguage: 'tsx',
    code: `/* styles.css */
@import 'tailwindcss';
@import '@dazzlabs/dazzui/style.css';
@import '@dazzlabs/dazzui/components.css' layer(components);

/* App.tsx */
import { Button, Card, CardHeader, ThemeProvider } from '@dazzlabs/dazzui'

export function App() {
  return (
    <ThemeProvider defaultFamily="bright" defaultMode="system">
      <Card size="large">
        <CardHeader title="Workspace" description="Powered by DazzUI" />
        <Button variant="filled">Publish tokens</Button>
      </Card>
    </ThemeProvider>
  )
}`,
  },
  {
    id: 'fouc-free-theming',
    title: {
      en: 'FOUC-free SSR theming',
      zh: '无闪烁 SSR 主题初始化',
    },
    summary: {
      en: 'Use themeInitScript() in <head> so server-rendered pages paint the saved family and appearance on the first frame.',
      zh: '在 <head> 中注入 themeInitScript()，让 SSR 页面在首帧绘制前即锁定用户偏好的主题与明暗外观。',
    },
    paragraphs: {
      en: [
        '@dazzlabs/dazzui ships themeInitScript() to generate a zero-dependency inline script. It safely reads localStorage (falling back cleanly in private browsing), tracks prefers-color-scheme when set to system, and sets data-theme on <html> before hydration.',
        'If your site only ships a single brand family (such as Bright Light and Bright Dark), use the included pruneUnusedThemes PostCSS plugin from @dazzlabs/dazzui/postcss to strip all other palettes at build time.',
      ],
      zh: [
        '@dazzlabs/dazzui 内置 themeInitScript()，生成零依赖的内联脚本，在首屏渲染前安全读取 localStorage、监听系统 prefers-color-scheme，并在 <html> 上应用 data-theme。',
        '如果站点只需固定单一主题家族（例如仅使用 Bright 浅/深色），可配合 @dazzlabs/dazzui/postcss 中的 pruneUnusedThemes 插件在构建期裁剪其余主题 CSS。',
      ],
    },
    codeTitle: 'routes/__root.tsx',
    codeLanguage: 'tsx',
    code: `import { themeInitScript } from '@dazzlabs/dazzui'

const bootScript = themeInitScript({
  defaultFamily: 'bright',
  defaultMode: 'system',
  familyStorageKey: 'dazzui-site-family',
  modeStorageKey: 'dazzui-site-mode',
})

// Place inside <head> before stylesheets/body render:
// <script dangerouslySetInnerHTML={{ __html: bootScript }} />`,
  },
  {
    id: 'token-architecture',
    title: {
      en: 'Three-layer token pipeline (ds)',
      zh: '三层 Token 架构与生成管线（ds）',
    },
    summary: {
      en: 'Base primitives, semantic globals, and minimal component tokens built by Terrazzo and verified by an automated WCAG contrast guard.',
      zh: '基础色阶、语义全局与精简组件 Token 三层结构，经 Terrazzo 编译并通过自动化 WCAG 对比度守卫校验。',
    },
    paragraphs: {
      en: [
        '1. Base primitives (ds/tokens/global/_base.yaml): hand-authored colour ramps, font weights, and AppKit-calibrated metrics. Raw palette values exist only here.',
        '2. Semantic globals: surface ladders, ink ramps, radii, spacing, typography, shadows, and interactive state recipes expanded at build time by scripts/recipes.mjs.',
        '3. Component tokens: reserved strictly for component-owned measurements (such as checkbox box size or dialog width) that no shared role already describes.',
        'Running `pnpm tokens` compiles every theme through plugins/contrast.mjs — failing the build if any role drops below WCAG contrast floors — and distributes formatted files straight into every platform package.',
      ],
      zh: [
        '1. 基础原语层（ds/tokens/global/_base.yaml）：手工维护的色阶、字重与对标 AppKit 的基础尺度，原始色值只允许存在于这一层。',
        '2. 语义全局层：表面阶梯、文字色阶、圆角、间距、字体、阴影以及在构建期由 scripts/recipes.mjs 自动展开的交互态配方。',
        '3. 组件专属层：仅存放无法由共享语义替代的尺寸（如复选框边长、弹窗宽度），多数组件甚至无需独立 Token 文件。',
        '执行 `pnpm tokens` 时，plugins/contrast.mjs 会对所有主题的对比度执行强校验，随后把格式化后的代码直接分发到各语言包目录中。',
      ],
    },
    codeTitle: 'Workspace commands',
    codeLanguage: 'bash',
    code: `# Rebuild tokens and distribute into all platform packages
pnpm tokens

# Build @dazzlabs/dazzui and @dazzlabs/dazzui-mobile
pnpm components

# Compile React stories into Flutter, SwiftUI, WinUI 3, GPUI, NSH, GTK4, ArkTS
pnpm codegen

# Run cross-platform conformance collection and verification
pnpm conformance
pnpm conformance:check`,
  },
  {
    id: 'multi-platform-usage',
    title: {
      en: 'Using native platform packages',
      zh: '在各原生平台中接入 DazzUI',
    },
    summary: {
      en: 'Idiomatic setup across Flutter, SwiftUI, WinUI 3, Rust (GPUI / NSH / GTK4), Kotlin Compose, and HarmonyOS ArkTS.',
      zh: '在 Flutter、SwiftUI、WinUI 3、Rust（GPUI / NSH / GTK4）、Android Compose 与鸿蒙 ArkTS 中的地道接入方式。',
    },
    paragraphs: {
      en: [
        'Each language directory is an autonomous workspace invisible to pnpm: Dart uses pub/Flutter, Swift uses SwiftPM/Xcode, C# uses .NET 8/WinUI 3, Rust uses Cargo workspaces, Kotlin uses Gradle, and ArkTS uses hvigor/DevEco Studio.',
        'Every desktop package exposes the exact same semantic vocabulary — `tint` (`primary`, `neutral`, `success`, `warning`, `danger`, `info`), `size` (`small`, `medium`, `large`), and `variant` (`filled`, `tinted`, `outlined`, `recessed`, `plain`).',
      ],
      zh: [
        '每个语言目录都是独立自治的工程：Dart 使用 Flutter/pub，Swift 使用 SwiftPM/Xcode，C# 使用 .NET 8/WinUI 3，Rust 使用 Cargo，Kotlin 使用 Gradle，ArkTS 使用 hvigor/DevEco Studio。',
        '所有桌面端包均遵循同一套语义 API 词汇：`tint`（primary / neutral / success / warning / danger / info）、`size`（small / medium / large）与 `variant`（filled / tinted / outlined / recessed / plain）。',
      ],
    },
    codeTitle: 'Flutter · SwiftUI · GPUI',
    codeLanguage: 'text',
    code: `// Flutter (packages/dart/dazzui — zero Material dependency)
DazzButton(
  variant: ButtonVariant.filled,
  tint: WidgetTint.primary,
  onPressed: () {},
  child: const Text('Save changes'),
)

// SwiftUI macOS (packages/swift/DazzUI)
DazzButton("Save changes", variant: .filled, tint: .primary) { }

// GPUI Rust (packages/rust/dazzui)
Button::new("save", "Save changes")
    .variant(ButtonVariant::Filled)
    .tint(Tint::Primary)`,
  },
  {
    id: 'conformance-and-playgrounds',
    title: {
      en: 'Playgrounds & conformance verification',
      zh: '示例画廊与跨平台一致性验证',
    },
    summary: {
      en: 'Write component stories once in React, generate every platform gallery automatically, and inspect visual/geometry diffs.',
      zh: '在 React 中编写一次 Story，自动编译全平台画廊，并通过 Conformance Viewer 审查几何与渲染差异。',
    },
    paragraphs: {
      en: [
        'The React example (`pnpm example` on :6006) is both the live playground and the source of truth for `@dazzlabs/dazzui-codegen`. Mobile web runs separately on :6007 (`pnpm mobile`) showing side-by-side iPhone and Pixel frames.',
        'Launch `pnpm conformance:view` (:5183) to compare specimen crops, measured bounding boxes, and colour readings across React, Flutter, SwiftUI, GPUI, Native Shell, and WinUI 3.',
      ],
      zh: [
        'React 示例画廊（`pnpm example`，端口 6006）既是实时预览窗口，也是 `@dazzlabs/dazzui-codegen` 的唯一数据源；移动端 Web 画廊运行在 6007 端口（`pnpm mobile`），同步展示 iPhone 与 Pixel 双机模型。',
        '运行 `pnpm conformance:view`（端口 5183）即可在可视化对比器中逐项审阅 React、Flutter、SwiftUI、GPUI、Native Shell 与 WinUI 3 的盒模型与渲染截图。',
      ],
    },
    codeTitle: 'Playgrounds & Conformance Viewer',
    codeLanguage: 'bash',
    code: `pnpm example          # React desktop gallery on :6006
pnpm mobile           # Mobile web (iOS + Android) gallery on :6007
pnpm conformance:view # Visual conformance viewer on :5183`,
  },
]

import { THEMES, THEME_FAMILIES, DRAWN_THEME_FAMILIES } from '@dazzlabs/dazzui'
import { LOCALE_STORAGE_KEY, siteOrigin } from './site'

const omarchyCount = THEME_FAMILIES.length - DRAWN_THEME_FAMILIES.length

export const locales = ['en', 'zh'] as const
export type Locale = (typeof locales)[number]
export const defaultLocale: Locale = 'en'

export const languageTags: Record<Locale, string> = {
  en: 'en',
  zh: 'zh-Hans',
}

export const languageNames: Record<Locale, string> = {
  en: 'English',
  zh: '简体中文',
}

export function isLocale(value: string): value is Locale {
  return (locales as readonly string[]).includes(value)
}

export function localePath(locale: Locale): string {
  return localizedPath(locale, '/')
}

export function localizedPath(locale: Locale, pathname: string): string {
  const normalizedPath = pathname.startsWith('/') ? pathname : `/${pathname}`
  if (locale === defaultLocale) return normalizedPath
  return normalizedPath === '/' ? `/${locale}` : `/${locale}${normalizedPath}`
}

export function alternateLinks(pathname: string) {
  const url = (locale: Locale) =>
    `${siteOrigin}${localizedPath(locale, pathname)}`
  return [
    ...locales.map(locale => ({
      rel: 'alternate',
      hrefLang: languageTags[locale],
      href: url(locale),
    })),
    { rel: 'alternate', hrefLang: 'x-default', href: url(defaultLocale) },
  ]
}

export function localeFromPath(pathname: string): Locale {
  const segment = pathname.split('/')[1]
  return isLocale(segment) ? segment : defaultLocale
}

/**
 * Tiny inline script run on `/` to redirect Chinese-preferring first-time
 * visitors to `/zh`, while respecting any explicit choice stored in
 * `localStorage`.
 */
export function homeLocaleRedirectScript(): string {
  return `(function(){try{var saved=window.localStorage.getItem(${JSON.stringify(LOCALE_STORAGE_KEY)});if(saved==='en')return;if(saved==='zh'){window.location.replace('/zh'+window.location.search+window.location.hash);return}var langs=navigator.languages||[navigator.language||''];for(var i=0;i<langs.length;i++){var l=String(langs[i]).toLowerCase();if(l.indexOf('zh')===0){window.location.replace('/zh'+window.location.search+window.location.hash);return}if(l.indexOf('en')===0)return}}catch(e){}})()`
}

export interface SiteMessages {
  languageName: string
  languages: Record<Locale, string>
  metadata: {
    title: string
    description: string
  }
  header: {
    brand: string
    home: string
    platforms: string
    themes: string
    components: string
    docs: string
    github: string
    theme: string
    themeFamily: string
    appearance: string
    appearanceSystem: string
    appearanceLight: string
    appearanceDark: string
    language: string
    menu: string
    openMenu: string
    closeMenu: string
  }
  home: {
    heroLine1: string
    heroLine2: string
    heroHighlight: string
    heroDescription: string
    heroPrimaryCta: string
    heroSecondaryCta: string
    heroLiveHint: string
    heroDemoWindowTitle: string
    heroDemoWindowSubtitle: string
    heroDemoSyncSite: string
    heroDemoLocalOnly: string
    stats: readonly { value: string; label: string }[]
    featuresEyebrow: string
    featuresTitle: string
    featuresDescription: string
    featureItems: readonly {
      id: string
      category: string
      title: string
      details: string
    }[]
    platformsEyebrow: string
    platformsTitle: string
    platformsDescription: string
    platformsCta: string
    themesEyebrow: string
    themesTitle: string
    themesDescription: string
    themesCta: string
    themesApplyHint: string
    faqEyebrow: string
    faqTitle: string
    faqDescription: string
    faqs: readonly { question: string; answer: string }[]
    communityEyebrow: string
    communityTitle: string
    communityDescription: string
  }
  platformsPage: {
    metaTitle: string
    metaDescription: string
    eyebrow: string
    title: string
    description: string
    desktopHeading: string
    desktopDescription: string
    mobileHeading: string
    mobileDescription: string
    conformanceHeading: string
    conformanceDescription: string
    conformancePoints: readonly { title: string; body: string }[]
    tableHeaders: {
      platform: string
      packageName: string
      language: string
      strategy: string
      conformance: string
      path: string
    }
  }
  themesPage: {
    metaTitle: string
    metaDescription: string
    eyebrow: string
    title: string
    description: string
    drawnHeading: string
    drawnDescription: string
    importedHeading: string
    importedDescription: string
    applyToSite: string
    activeOnSite: string
    previewLight: string
    previewDark: string
    tokenRampHeading: string
    tokenRampDescription: string
    groups: {
      drawn: string
      omarchy: string
    }
  }
  componentsPage: {
    metaTitle: string
    metaDescription: string
    eyebrow: string
    title: string
    description: string
    filterAll: string
    openPlayground: string
    categories: {
      actions: string
      inputs: string
      selection: string
      navigation: string
      feedback: string
      data: string
    }
  }
  docsPage: {
    metaTitle: string
    metaDescription: string
    eyebrow: string
    title: string
    description: string
    tocHeading: string
    specsCta: string
  }
  footer: {
    tagline: string
    licenseBadge: string
    columns: readonly {
      title: string
      links: readonly { label: string; href: string; external?: boolean }[]
    }[]
    copyright: string
  }
  notFound: {
    metaTitle: string
    eyebrow: string
    title: string
    description: string
    home: string
    docs: string
  }
}

const enMessages: SiteMessages = {
  languageName: 'English',
  languages: languageNames,
  metadata: {
    title: 'DazzUI — One Design System, Every Native Toolkit',
    description:
      'One Terrazzo token source and native implementations for React, Flutter, SwiftUI, WinUI 3, GPUI, Native Shell, GTK4, ArkTS, iOS, and Android — held to machine-verified conformance.',
  },
  header: {
    brand: 'DazzUI',
    home: 'Home',
    platforms: 'Platforms',
    themes: 'Themes',
    components: 'Components',
    docs: 'Docs',
    github: 'GitHub',
    theme: 'Theme',
    themeFamily: 'Theme family',
    appearance: 'Appearance',
    appearanceSystem: 'System',
    appearanceLight: 'Light',
    appearanceDark: 'Dark',
    language: 'Language',
    menu: 'Menu',
    openMenu: 'Open navigation menu',
    closeMenu: 'Close navigation menu',
  },
  home: {
    heroLine1: 'One token source,',
    heroLine2: 'every',
    heroHighlight: 'native toolkit.',
    heroDescription:
      'DazzUI defines design decisions once in Terrazzo and emits committed token sources for React, Flutter, SwiftUI, WinUI 3, GPUI, Native Shell, GTK4, and HarmonyOS — held to one shared geometry and contrast standard.',
    heroPrimaryCta: 'Explore components',
    heroSecondaryCta: 'Read documentation',
    heroLiveHint:
      'Switch any theme family in this live DazzUI window — or sync it to the whole website.',
    heroDemoWindowTitle: 'DazzUI Studio',
    heroDemoWindowSubtitle: 'Live token preview',
    heroDemoSyncSite: 'Apply to site',
    heroDemoLocalOnly: 'Synced with site',
    stats: [
      { value: '12', label: 'Platform packages' },
      { value: String(THEMES.length), label: 'Built-in themes' },
      { value: '85+', label: 'Desktop components' },
      { value: '1', label: 'Token source (ds)' },
    ],
    featuresEyebrow: 'Architecture',
    featuresTitle: 'One design system, not four lookalikes',
    featuresDescription:
      'Every value is decided once in ds, generated straight into each language package, and verified against the React reference.',
    featureItems: [
      {
        id: 'single-token-source',
        category: 'Token pipeline',
        title: 'Decided once in Terrazzo, committed everywhere',
        details:
          'ds is a generator rather than a runtime dependency. A single build expands interactive state recipes, checks WCAG contrast floors across every theme, and writes idiomatic CSS, Dart, Swift, Rust, C#, Kotlin, and ArkTS sources directly into each package.',
      },
      {
        id: 'native-toolkits',
        category: 'Multi-toolkit',
        title: 'Native controls on desktop and OS idioms on mobile',
        details:
          'Desktop toolkits — React, Flutter, SwiftUI, WinUI 3, GPUI, Native Shell, GTK4, and ArkUI — share the same AppKit-calibrated geometry and state recipes. Mobile packages hand system controls DazzUI colour roles so iOS, Android, and HarmonyOS stay unmistakably native.',
      },
      {
        id: 'machine-conformance',
        category: 'Conformance',
        title: 'Stories compiled once, geometry measured per platform',
        details:
          'Every component story is authored once in React and compiled by codegen into the other toolkits’ playgrounds. The conformance collector measures real rendered boxes, colours, and crops against React so drift surfaces immediately.',
      },
      {
        id: 'living-themes',
        category: 'Theme engine',
        title: `Six DazzUI families and ${omarchyCount} Omarchy palettes`,
        details: `Six hand-drawn families (Bright, Cobalt, Frost, Graphite, Ember, Nocturne) and ${omarchyCount} Omarchy palettes each include light and dark appearances. All ${THEMES.length} themes pass the same contrast checks.`,
      },
    ],
    platformsEyebrow: 'Platform coverage',
    platformsTitle: 'Built for every language in your workspace',
    platformsDescription:
      'Each package lives under packages/<language>/<name> with its own idiomatic build tool, formatter, and runnable gallery.',
    platformsCta: 'View full platform matrix',
    themesEyebrow: 'Live themes',
    themesTitle: 'Click any theme to re-skin the entire site',
    themesDescription:
      'Because every utility maps through CSS custom properties emitted by ds, switching themes updates surfaces, ink ramps, corner geometry, and shadows instantaneously.',
    themesCta: 'Open theme studio',
    themesApplyHint: 'Click a card to switch the live website theme',
    faqEyebrow: 'FAQ',
    faqTitle: 'Frequently asked questions',
    faqDescription:
      'How the token generator, platform packages, mobile philosophy, and conformance checks fit together.',
    faqs: [
      {
        question: 'Is ds a runtime dependency my app has to install?',
        answer:
          'No. ds (@dazzlabs/dazzui-ds) is strictly a generator. Running `pnpm tokens` compiles tokens and writes generated files directly into each platform package (`src/generated/`, `lib/src/generated/`, `Sources/DazzUI/Generated/`, etc.). Every package ships and builds on its own.',
      },
      {
        question:
          'Why do mobile packages only take colour instead of desktop geometry?',
        answer:
          'On mobile, users expect Liquid Glass on iOS, Material 3 Expressive on Android, and native ArkUI idioms on HarmonyOS. DazzMobileUI (SwiftUI), dazzui-mobile (Jetpack Compose), and @dazzlabs/dazzui-mobile (ArkUI) inject DazzUI semantic colours directly into stock OS controls without replacing native behaviour.',
      },
      {
        question:
          'How does @dazzlabs/dazzui handle accessibility and behaviour?',
        answer:
          'The React package builds on Base UI headless primitives for focus traps, roving arrow keys, type-ahead, collision-aware positioning, and hidden form inputs — leaving DazzUI free to own the tokens, geometry, and visual recipes cleanly.',
      },
      {
        question:
          'How do you keep Flutter, SwiftUI, WinUI 3, GPUI, and NSH in sync?',
        answer:
          'Two mechanisms work together: `pnpm codegen` compiles every story authored in React into the other platforms’ example galleries, and `pnpm conformance` captures actual rendered boxes and screenshots across the twelve drawn themes to compare them against React.',
      },
      {
        question: 'Can I use DazzUI with Tailwind CSS v4?',
        answer:
          'Yes. Import `@dazzlabs/dazzui/style.css` and `@dazzlabs/dazzui/components.css` (layered into `layer(components)`), then map DazzUI’s semantic variables inside `@theme inline`. This website itself is built with React, Tailwind v4, and `@dazzlabs/dazzui`.',
      },
    ],
    communityEyebrow: 'Open source',
    communityTitle: 'Explore the repository and live specs',
    communityDescription:
      'Read the architecture specifications, browse the monorepo, or open an issue to discuss a new platform or component.',
  },
  platformsPage: {
    metaTitle: 'Platforms — DazzUI',
    metaDescription:
      'All 12 desktop and mobile implementations of DazzUI across React, Flutter, SwiftUI, WinUI 3, GPUI, Native Shell, GTK4, ArkTS, iOS, and Android.',
    eyebrow: 'Platforms',
    title: 'One design system across twelve packages',
    description:
      'Grouped by language toolchain under packages/<language>/<name>, each package ships committed generated tokens and its own runnable example gallery.',
    desktopHeading: 'Desktop toolkits',
    desktopDescription:
      'Shared AppKit-calibrated geometry, control recipes, and Fluent system icons held to the React reference.',
    mobileHeading: 'Mobile toolkits',
    mobileDescription:
      'Native OS controls styled with DazzUI colour families — or drawn in CSS on the mobile web.',
    conformanceHeading: 'Codegen & conformance pipeline',
    conformanceDescription:
      'How DazzUI proves every desktop implementation draws what React draws instead of drifting apart.',
    conformancePoints: [
      {
        title: 'Single story source',
        body: 'Stories are written once in packages/js/dazzui/example/src/stories/ and compiled by @dazzlabs/dazzui-codegen into Flutter, SwiftUI, WinUI 3, GPUI, Native Shell, GTK4, and HarmonyOS galleries.',
      },
      {
        title: 'Real rendered measurements',
        body: 'Collectors render the same scenes across all 12 drawn themes and record bounding boxes, typography, and specimen crops into tools/conformance/data/.',
      },
      {
        title: 'Ratcheting expectations',
        body: 'Known platform deltas are checked into tools/conformance/expectations/ and verified in CI (`pnpm conformance:check`) so discrepancies only shrink over time.',
      },
    ],
    tableHeaders: {
      platform: 'Toolkit',
      packageName: 'Package',
      language: 'Language',
      strategy: 'Rendering & Behaviour',
      conformance: 'Conformance',
      path: 'Workspace Path',
    },
  },
  themesPage: {
    metaTitle: 'Themes & Tokens — DazzUI',
    metaDescription: `Preview all 12 DazzUI themes and ${omarchyCount * 2} Omarchy themes live with semantic token inspection.`,
    eyebrow: 'Themes & Tokens',
    title: `${THEME_FAMILIES.length} families, ${THEMES.length} themes`,
    description:
      'Every theme composes modes over a single token graph and passes automated WCAG contrast checks before a single file is emitted.',
    drawnHeading: 'The twelve drawn themes',
    drawnDescription:
      'Six hand-tuned families — Bright, Cobalt, Frost, Graphite, Ember, and Nocturne — each crafted in Light and Dark.',
    importedHeading: 'Omarchy themes',
    importedDescription:
      'Derived from three colours plus platform metrics (control heights, radii, and type scales) through scripts/themes.mjs and guarded by the same contrast floors.',
    applyToSite: 'Apply to site',
    activeOnSite: 'Active on site',
    previewLight: 'Light',
    previewDark: 'Dark',
    tokenRampHeading: 'Live semantic tokens',
    tokenRampDescription:
      'These swatches read the active CSS custom properties directly from the current theme on <html>.',
    groups: {
      drawn: 'Drawn (6)',
      omarchy: `Omarchy (${omarchyCount})`,
    },
  },
  componentsPage: {
    metaTitle: 'Components — DazzUI',
    metaDescription:
      'Interactive showcase of @dazzlabs/dazzui React components powered by Base UI primitives and live DazzUI themes.',
    eyebrow: 'Components',
    title: 'Interactive desktop controls, live in your browser',
    description:
      'Every control below is rendered directly by @dazzlabs/dazzui. Switch themes in the header to watch geometry, ink ramps, and focus rings respond immediately.',
    filterAll: 'All',
    openPlayground: 'Open full gallery',
    categories: {
      actions: 'Actions & Toggles',
      inputs: 'Inputs & Fields',
      selection: 'Selection & Choices',
      navigation: 'Navigation & Chrome',
      feedback: 'Feedback & Status',
      data: 'Data & Display',
    },
  },
  docsPage: {
    metaTitle: 'Documentation — DazzUI',
    metaDescription:
      'Getting started with DazzUI: token pipeline, React/Flutter/SwiftUI/WinUI 3/Rust/HarmonyOS setup, theming, and conformance.',
    eyebrow: 'Documentation',
    title: 'Build with DazzUI',
    description:
      'Everything you need to install a platform package, wire up FOUC-free theming, understand the three-layer token architecture, and contribute.',
    tocHeading: 'On this page',
    specsCta: 'Browse full specs on GitHub',
  },
  footer: {
    tagline:
      'One Terrazzo token source and idiomatic implementations for every desktop and mobile UI toolkit.',
    licenseBadge: 'MIT',
    columns: [
      {
        title: 'Explore',
        links: [
          { label: 'Platforms', href: '/platforms' },
          { label: 'Themes', href: '/themes' },
          { label: 'Components', href: '/components' },
          { label: 'Documentation', href: '/docs' },
        ],
      },
      {
        title: 'Specs',
        links: [
          {
            label: 'Tokens',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/tokens.md',
            external: true,
          },
          {
            label: 'Themes',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/themes.md',
            external: true,
          },
          {
            label: 'Components',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/components.md',
            external: true,
          },
          {
            label: 'Conformance',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/conformance.md',
            external: true,
          },
        ],
      },
      {
        title: 'Resources',
        links: [
          {
            label: 'GitHub Repository',
            href: 'https://github.com/dazzlabs/dazzui',
            external: true,
          },
          {
            label: 'Issues',
            href: 'https://github.com/dazzlabs/dazzui/issues',
            external: true,
          },
          {
            label: 'DazzLabs',
            href: 'https://github.com/dazzlabs',
            external: true,
          },
          { label: 'llms.txt', href: '/llms.txt' },
        ],
      },
    ],
    copyright: 'DazzLabs. Released under the MIT License.',
  },
  notFound: {
    metaTitle: 'Page not found — DazzUI',
    eyebrow: '404',
    title: 'Page not found',
    description:
      'The page you are looking for does not exist or has been moved.',
    home: 'Back to home',
    docs: 'Read docs',
  },
}

const zhMessages: SiteMessages = {
  languageName: '简体中文',
  languages: languageNames,
  metadata: {
    title: 'DazzUI — 一套设计系统，覆盖全平台原生工具包',
    description:
      '单一 Terrazzo Token 源，为 React、Flutter、SwiftUI、WinUI 3、GPUI、Native Shell、GTK4、ArkTS、iOS 与 Android 生成原生实现，并以自动化一致性校验保障体验统一。',
  },
  header: {
    brand: 'DazzUI',
    home: '首页',
    platforms: '平台矩阵',
    themes: '主题与 Token',
    components: '组件预览',
    docs: '文档',
    github: 'GitHub',
    theme: '主题',
    themeFamily: '主题家族',
    appearance: '外观模式',
    appearanceSystem: '跟随系统',
    appearanceLight: '浅色',
    appearanceDark: '深色',
    language: '语言',
    menu: '菜单',
    openMenu: '打开导航菜单',
    closeMenu: '关闭导航菜单',
  },
  home: {
    heroLine1: '一套 Token 源，',
    heroLine2: '驱动所有',
    heroHighlight: '原生工具包。',
    heroDescription:
      'DazzUI 在 Terrazzo 中统一定义设计决策，自动生成并提交至 React、Flutter、SwiftUI、WinUI 3、GPUI、Native Shell、GTK4 与鸿蒙 ArkUI 等平台包，保持一致的几何尺度与对比度标准。',
    heroPrimaryCta: '体验交互组件',
    heroSecondaryCta: '阅读开发文档',
    heroLiveHint:
      '在右侧实时窗口中切换任意 DazzUI 主题家族，或一键同步到整个官网。',
    heroDemoWindowTitle: 'DazzUI Studio',
    heroDemoWindowSubtitle: '实时 Token 预览',
    heroDemoSyncSite: '应用到全站',
    heroDemoLocalOnly: '已与全站同步',
    stats: [
      { value: '12', label: '全平台包' },
      { value: String(THEMES.length), label: '内置主题' },
      { value: '85+', label: '桌面端组件' },
      { value: '1', label: '单一 Token 源 (ds)' },
    ],
    featuresEyebrow: '系统架构',
    featuresTitle: '真正统一的设计系统，而非形似神离的复刻',
    featuresDescription:
      '所有设计值只在 ds 中决策一次，直接生成到各语言包中，并以 React 实现为基准进行自动化校验。',
    featureItems: [
      {
        id: 'single-token-source',
        category: 'Token 管线',
        title: 'Terrazzo 单点决策，生成即提交',
        details:
          'ds 是代码生成器而非运行时依赖。一次构建即可展开交互态配方、在所有主题中校验 WCAG 对比度下限，并输出地道的 CSS、Dart、Swift、Rust、C#、Kotlin 与 ArkTS 代码到各平台包内。',
      },
      {
        id: 'native-toolkits',
        category: '跨工具包',
        title: '桌面端统一几何，移动端拥抱系统原生',
        details:
          'React、Flutter、SwiftUI、WinUI 3、GPUI、Native Shell、GTK4 与鸿蒙桌面端共享同一套对标 AppKit 的几何尺度与状态配方；iOS、Android 与鸿蒙移动端则将 DazzUI 色彩角色注入原生系统控件，保持地道手感。',
      },
      {
        id: 'machine-conformance',
        category: '一致性校验',
        title: 'Story 编写一次，全平台实测几何与视觉',
        details:
          '所有组件 Story 只在 React 中编写一次，由 codegen 编译到其余平台画廊；一致性采集器在 12 套自绘主题下实测真实渲染盒模型与局部截图，让任何细微偏差无所遁形。',
      },
      {
        id: 'living-themes',
        category: '主题引擎',
        title: `6 个 DazzUI 主题家族与 ${omarchyCount} 个 Omarchy 主题家族`,
        details: `涵盖 Bright、Cobalt、Frost、Graphite、Ember、Nocturne 六大自绘家族，以及 ${omarchyCount} 个 Omarchy 主题家族。每个家族均提供明暗两种外观，全部通过同一套对比度检查。`,
      },
    ],
    platformsEyebrow: '平台覆盖',
    platformsTitle: '面向工作区中的每一种语言与工具链',
    platformsDescription:
      '每个实现按语言归档在 packages/<language>/<name> 下，保持独立构建工具、格式化规范与可运行的示例画廊。',
    platformsCta: '查看完整平台矩阵',
    themesEyebrow: '实时主题',
    themesTitle: '点击任意主题，即刻重绘整个官网',
    themesDescription:
      '所有 Tailwind 工具类与组件样式均绑定至 ds 生成的 CSS 自定义属性，切换主题时表面层级、文字色阶、圆角几何与阴影即时响应。',
    themesCta: '进入主题实验室',
    themesApplyHint: '点击卡片即可切换当前官网的实时主题',
    faqEyebrow: '常见问题',
    faqTitle: '常见问题解答',
    faqDescription:
      '了解 Token 生成器、平台包边界、移动端设计理念与一致性验证机制。',
    faqs: [
      {
        question: '业务项目需要在运行时安装 ds 吗？',
        answer:
          '不需要。ds（@dazzlabs/dazzui-ds）是纯粹的构建期生成器。运行 `pnpm tokens` 会将生成的样式与常量直接写入各平台包的 generated 目录并提交入库，每个平台包都可以完全独立地构建和发布。',
      },
      {
        question: '为什么移动端包只接管色彩，而不强行复刻桌面几何？',
        answer:
          '移动端用户对系统原生质感有强烈预期——iOS 的 Liquid Glass、Android 的 Material 3 Expressive、鸿蒙的 ArkUI。因此 DazzMobileUI、Kotlin Compose 与 ArkTS 移动包仅向系统控件注入 DazzUI 语义色彩，不破坏原生交互。',
      },
      {
        question: 'React 包的无障碍与复杂交互是如何实现的？',
        answer:
          '@dazzlabs/dazzui 的行为层依托 Base UI 无头原语，处理焦点陷阱、方向键漫游、输入联想、防碰撞浮层定位与表单隐藏域等细节；DazzUI 专注于视觉 Token、几何规范与状态配方。',
      },
      {
        question:
          '如何保证 Flutter、SwiftUI、WinUI 3、GPUI 与 NSH 长期不漂移？',
        answer:
          '依靠双轨保障：`pnpm codegen` 将 React 编写的 Story 编译到各平台示例应用；`pnpm conformance` 在 12 套自绘主题下采集真实渲染尺寸与截图，并与 React 基准及期望文件比对。',
      },
      {
        question: 'DazzUI 可以和 Tailwind CSS v4 一起使用吗？',
        answer:
          '可以。引入 `@dazzlabs/dazzui/style.css` 与放入 `layer(components)` 的 `@dazzlabs/dazzui/components.css`，再通过 `@theme inline` 映射语义变量即可。你正在浏览的官网本身就是 React + Tailwind v4 + `@dazzlabs/dazzui` 的实践。',
      },
    ],
    communityEyebrow: '开源共建',
    communityTitle: '探索仓库与设计规范',
    communityDescription:
      '查阅完整的架构规范文档、浏览多语言 Monorepo，或在 GitHub 提交 Issue 与讨论。',
  },
  platformsPage: {
    metaTitle: '平台矩阵 — DazzUI',
    metaDescription:
      '完整展示 DazzUI 覆盖桌面与移动端的 12 个原生工具包：React、Flutter、SwiftUI、WinUI 3、GPUI、Native Shell、GTK4、ArkTS、iOS 与 Android。',
    eyebrow: '平台矩阵',
    title: '一套设计系统，十二个平台包',
    description:
      '按语言工具链组织于 packages/<language>/<name> 下，每个包均内置已提交的生成 Token 与独立可运行的示例画廊。',
    desktopHeading: '桌面端实现',
    desktopDescription:
      '共享对标 AppKit 的几何规范、控件配方与 Fluent 图标体系，以 React 实现为一致基准。',
    mobileHeading: '移动端实现',
    mobileDescription:
      '原生移动端向系统组件注入 DazzUI 色彩家族；移动 Web 端则忠实绘制 iOS 与 Android 视觉质感。',
    conformanceHeading: 'Codegen 与一致性验证管线',
    conformanceDescription:
      '用工程自动化证明各个桌面实现真正与 React 基准一致，而非口头对齐。',
    conformancePoints: [
      {
        title: '单一 Story 数据源',
        body: '所有示例在 packages/js/dazzui/example/src/stories/ 编写一次，经 @dazzlabs/dazzui-codegen 编译到 Flutter、SwiftUI、WinUI 3、GPUI、Native Shell、GTK4 与鸿蒙画廊。',
      },
      {
        title: '真实渲染测量',
        body: '各平台采集器在 12 套自绘主题下渲染相同场景，将真实控件尺寸、排版指标与局部截图写入 tools/conformance/data/。',
      },
      {
        title: '只减不增的差异基线',
        body: '尚存的平台差异记录于 tools/conformance/expectations/，由 `pnpm conformance:check` 严格把关，确保差异只能收敛不能扩大。',
      },
    ],
    tableHeaders: {
      platform: 'UI 工具包',
      packageName: '发布包名',
      language: '语言',
      strategy: '渲染与行为策略',
      conformance: '一致性状态',
      path: '仓库路径',
    },
  },
  themesPage: {
    metaTitle: '主题与 Token — DazzUI',
    metaDescription: `实时预览并切换 12 套 DazzUI 自绘主题与 ${omarchyCount * 2} 套 Omarchy 主题，检视语义 Token 色阶。`,
    eyebrow: '主题与 Token',
    title: `${THEME_FAMILIES.length} 个家族，${THEMES.length} 套主题`,
    description:
      '所有主题均基于同一份 Token 图通过模式组合生成，并在构建期通过自动化 WCAG 对比度守卫校验。',
    drawnHeading: '十二套自绘主题',
    drawnDescription:
      'Bright、Cobalt、Frost、Graphite、Ember 与 Nocturne 六个手工打磨的家族，均提供浅色与深色双外观。',
    importedHeading: 'Omarchy 主题',
    importedDescription:
      '仅由三基色与平台几何参数（控件高度、圆角、字阶）经 scripts/themes.mjs 推导生成，同样受对比度下限约束。',
    applyToSite: '应用到全站',
    activeOnSite: '当前全站主题',
    previewLight: '浅色',
    previewDark: '深色',
    tokenRampHeading: '实时语义 Token',
    tokenRampDescription:
      '以下色卡直接读取当前 <html> 上的活跃 CSS 变量，随主题切换实时变化。',
    groups: {
      drawn: '自绘家族 (6)',
      omarchy: `Omarchy (${omarchyCount})`,
    },
  },
  componentsPage: {
    metaTitle: '组件预览 — DazzUI',
    metaDescription:
      '在浏览器中实时交互体验 @dazzlabs/dazzui 核心 React 组件，支持全站多主题即时切换。',
    eyebrow: '组件预览',
    title: '原生桌面级交互控件，即点即试',
    description:
      '下方所有组件均由 @dazzlabs/dazzui 真实渲染。切换顶栏主题家族或明暗外观，即可即时观察圆角、层级与焦点环的变化。',
    filterAll: '全部',
    openPlayground: '打开完整画廊',
    categories: {
      actions: '操作与开关',
      inputs: '输入与表单',
      selection: '选择与分段',
      navigation: '导航与窗体',
      feedback: '反馈与状态',
      data: '数据与展示',
    },
  },
  docsPage: {
    metaTitle: '开发文档 — DazzUI',
    metaDescription:
      'DazzUI 快速上手、三层 Token 架构、各平台安装指南、无闪烁主题接入与一致性校验工作流。',
    eyebrow: '开发文档',
    title: '使用 DazzUI 构建应用',
    description:
      '涵盖工作区快速开始、三层 Token 设计架构、全平台包接入方式与无闪烁主题配置。',
    tocHeading: '本页目录',
    specsCta: '在 GitHub 阅读完整 Specs',
  },
  footer: {
    tagline:
      '单一 Terrazzo Token 源，为每一个桌面与移动端 UI 工具包提供地道原生实现。',
    licenseBadge: 'MIT',
    columns: [
      {
        title: '探索',
        links: [
          { label: '平台矩阵', href: '/platforms' },
          { label: '主题与 Token', href: '/themes' },
          { label: '组件预览', href: '/components' },
          { label: '开发文档', href: '/docs' },
        ],
      },
      {
        title: '设计规范',
        links: [
          {
            label: 'Token 规范',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/tokens.md',
            external: true,
          },
          {
            label: '主题规范',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/themes.md',
            external: true,
          },
          {
            label: '组件规范',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/components.md',
            external: true,
          },
          {
            label: '一致性规范',
            href: 'https://github.com/dazzlabs/dazzui/blob/main/specs/conformance.md',
            external: true,
          },
        ],
      },
      {
        title: '资源',
        links: [
          {
            label: 'GitHub 仓库',
            href: 'https://github.com/dazzlabs/dazzui',
            external: true,
          },
          {
            label: '问题反馈',
            href: 'https://github.com/dazzlabs/dazzui/issues',
            external: true,
          },
          {
            label: 'DazzLabs',
            href: 'https://github.com/dazzlabs',
            external: true,
          },
          { label: 'llms.txt', href: '/zh/llms.txt' },
        ],
      },
    ],
    copyright: 'DazzLabs. 基于 MIT 协议开源。',
  },
  notFound: {
    metaTitle: '页面未找到 — DazzUI',
    eyebrow: '404',
    title: '页面未找到',
    description: '你访问的页面不存在或已被移动。',
    home: '返回首页',
    docs: '阅读文档',
  },
}

const messagesByLocale: Record<Locale, SiteMessages> = {
  en: enMessages,
  zh: zhMessages,
}

export function getMessages(locale: Locale): SiteMessages {
  return messagesByLocale[locale]
}

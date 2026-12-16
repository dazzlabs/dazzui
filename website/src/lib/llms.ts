import { githubRepoUrl, siteOrigin } from './site'

export interface GeoAsset {
  fileName: string
  source: string
}

export function buildGeoTextAssets(): GeoAsset[] {
  const en = `# DazzUI

> One Terrazzo design token source and native implementations for every UI toolkit — React, Flutter, SwiftUI, WinUI 3, GPUI, Native Shell, GTK4, ArkTS, iOS, and Android.

- Website: ${siteOrigin}
- Repository: ${githubRepoUrl}
- License: MIT

## Pages
- [Home](${siteOrigin}/)
- [Platforms](${siteOrigin}/platforms)
- [Themes & Tokens](${siteOrigin}/themes)
- [Components](${siteOrigin}/components)
- [Documentation](${siteOrigin}/docs)

## Packages
- \`ds\` (@dazzlabs/dazzui-ds): Terrazzo token generator (not a runtime dependency)
- \`packages/js/dazzui\` (@dazzlabs/dazzui): React desktop reference over Base UI
- \`packages/js/dazzui-mobile\` (@dazzlabs/dazzui-mobile): React mobile web (iOS Liquid Glass + Android M3 Expressive)
- \`packages/dart/dazzui\` (dazzui): Flutter desktop without Material
- \`packages/swift/DazzUI\` (DazzUI): macOS SwiftUI
- \`packages/swift/DazzMobileUI\` (DazzMobileUI): iOS SwiftUI system controls with ds colours
- \`packages/csharp/DazzUI\` (DazzUI): WinUI 3 (.NET / C#)
- \`packages/kotlin/dazzui-mobile\` (dazzui-mobile): Android Jetpack Compose Material 3 with ds colours
- \`packages/rust/dazzui\` (dazzui): GPUI (Rust)
- \`packages/rust/dazzui-nsh\` (dazzui-nsh): Native Shell desktop + Wasm web (Rust)
- \`packages/rust/dazzui-gtk4\` (dazzui-gtk4): GTK4 (Rust / gtk4-rs)
- \`packages/arkts/dazzui\` (@dazzlabs/dazzui): HarmonyOS desktop ArkUI HAR
- \`packages/arkts/dazzui-mobile\` (@dazzlabs/dazzui-mobile): HarmonyOS mobile ArkUI with ds colours
`

  const zh = `# DazzUI

> 单一 Terrazzo Token 源，覆盖 React、Flutter、SwiftUI、WinUI 3、GPUI、Native Shell、GTK4、ArkTS、iOS 与 Android 的全平台原生设计系统。

- 官网: ${siteOrigin}/zh
- 仓库: ${githubRepoUrl}
- 协议: MIT

## 页面
- [首页](${siteOrigin}/zh)
- [平台矩阵](${siteOrigin}/zh/platforms)
- [主题与 Token](${siteOrigin}/zh/themes)
- [组件预览](${siteOrigin}/zh/components)
- [开发文档](${siteOrigin}/zh/docs)
`

  return [
    { fileName: 'llms.txt', source: en },
    { fileName: 'zh/llms.txt', source: zh },
  ]
}

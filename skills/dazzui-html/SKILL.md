---
name: dazzui-html
description: 用 @dazzlabs/dazzui-html 生成或检查 DazzUI 风格的纯 HTML + CSS 桌面应用原型、静态报告、技术文档、原生表单与可嵌入片段。零 JavaScript 依赖，内置 DazzUI 六套手绘主题（共 12 个明暗主题），适用于 coding agent 输出离线单文件 HTML、原型演示或审计/评测报告。
---

# DazzUI HTML

先确认交付形态是**单文件离线 HTML**、**多文件页面**还是**宿主内的局部片段**。生成内容使用标准 HTML 与 CSS，**不依赖 JavaScript、React/Flutter 运行时、构建工具或外部图标字体**。样式全部限定在 `[data-dazzui]` 作用域内，不会污染 `:root`。

## 取用样式、清单与示例

- 本 Skill 目录自带：
  - `assets/dazzui-html.min.css`（推荐用于单文件内联）与 `assets/dazzui-html.css`（可读版）
  - `references/manifest.json`（完整槽位清单：标签、隐式匹配、属性枚举、部件、`capability` 与 `behavior`）
  - `references/components.json`（按槽位速查的 HTML 片段）
  - 6 份场景示例：`assets/desktop-app.html`、`assets/report.html`、`assets/article.html`、`assets/preferences.html`、`assets/overlays.html`、`assets/embedded.html`
- 在 DazzUI 源码仓库内，运行 `pnpm tokens && pnpm html:build` 会从 `ds` 重新生成并同步 `packages/js/dazzui-html/dist/` 与本 Skill 目录。不要手写近似配色代替样式表。

## 主题选择（仅六套手绘主题）

在根节点 `[data-dazzui]` 上通过 `data-theme` 指定主题（省略时默认为 `lime-light`）：

| 主题族 | 浅色 (`-light`) | 深色 (`-dark`) | 风格特征 |
| --- | --- | --- | --- |
| Lime | `lime-light`（默认） | `lime-dark` | 暖纸底 + 高对比高亮 |
| Cobalt | `cobalt-light` | `cobalt-dark` | 蓝调桌面工作台，通用原型首选 |
| Frost | `frost-light` | `frost-dark` | 清冷青蓝，技术文档/工具首选 |
| Graphite | `graphite-light` | `graphite-dark` | 单色克制 + 紧凑圆角，设置/数据页首选 |
| Ember | `ember-light` | `ember-dark` | 暖红铜强调 |
| Nocturne | `nocturne-light` | `nocturne-dark` | 深紫蓝夜色 + 紧凑圆角，深色原型首选 |

不要引用 `omarchy-*` 导入主题——本样式表仅打包上述六套 DazzUI 手绘主题以控制单文件体积。

## 选择输出方式

- **单文件离线 HTML**：将 `assets/dazzui-html.min.css` 完整内联进 `<head><style>...</style></head>`，去掉外链样式；图标与图表使用内联 SVG。保留 `lang`、`charset="utf-8"`、`viewport` 与 `title`，整页根标记写在 `<body data-dazzui data-theme="...">`。
- **多文件页面**：复制 `dazzui-html.css` 到交付目录并通过相对路径 `<link>` 引入。
- **局部嵌入**：仅返回片段并包裹在 `<div data-dazzui data-theme="...">` 中；多个不同主题的根节点可并列存在，避免嵌套。宿主子树如需完全跳过样式，包裹 `[data-dazzui-ignore]`。

## 编写规则与 DazzUI 词汇

```html
<div data-dazzui data-theme="cobalt-light">
  <article data-slot="prose" data-width="reading">
    <h1>版本视觉审计</h1>
    <p>六套手绘主题已全部通过对比度校验。</p>
  </article>
  <div data-slot="row">
    <button type="button" data-variant="outlined">导出</button>
    <button type="button" data-variant="filled" data-tint="primary">发布</button>
  </div>
</div>
```

- **属性词汇遵循 DazzUI 规范**：
  - 色彩轴使用 `data-tint="neutral | primary | info | success | warning | danger"`（不要写 `kind` 或 `color`）。
  - 按钮形态使用 `data-variant="outlined | filled | tinted | plain | surface"`。
  - 控件尺寸使用 `data-size="small | medium | large"`。
- **隐式匹配与显式 `data-slot`**：`button`、`a[href]`、常见文本/日期 `input`、`textarea`、`select`、`checkbox`、`range`、`progress`、`meter`、`table`、`hr`、`kbd`、`details` 会自动匹配；显式 `data-slot` 优先（如 `<a href="#run" data-slot="button" data-variant="filled" data-tint="primary">`）。根标记 `[data-dazzui]` 与 `data-slot` 分放在父子节点。

## 桌面应用原型

- 参考 `assets/desktop-app.html`。用 `window-frame` + `titlebar`（含 `traffic-lights`）+ `app-shell` 搭出桌面窗口壳。
- 左侧按需组合 `activity-bar`（图标条）与 `sidebar`（内含 `nav-group`、`nav-item`、`tree`，当前项用 `aria-current="page"`）。
- 工作区顶部用 `toolbar`（配合 `search-field`、`segmented-control`），底部用 `status-bar`（配合 `status-dot`）。
- 页签用零 JS 的 `tabs`：依次写多对 `<label><input type="radio" name="唯一组名" checked>标签</label><section>内容</section>`，每组 `name` 唯一且仅一项 `checked`。

## 静态报告与技术文档

- **报告与审计**参考 `assets/report.html`：用 `cover`（`cover-content` + `cover-art`）、`toc`、`section` / `section-header` 组织章节；指标区用 `stat-group` + `stat` + `trend`（改善类下降可配 `data-direction="down" data-tint="success"`）+ `sparkline`。
- **静态图表**使用 `bar-chart`、`line-chart`、`donut-chart` 或通用 `chart` 包裹 `<figcaption>`、内联 `<svg viewBox="..." role="img" aria-label="...">` 与 `legend`。环形图使用 `pathLength="100"`，`stroke-dasharray` 为份额与补数，`stroke-dashoffset` 为前置累计份额的负数。核对数值与总计，缺失数据用 `empty-state`，不编造数据。
- **对比、排行与清单**：用 `comparison`、`ranking`、`check-list`、`key-value`、`callout`、`footnotes`（带返回锚点）。宽表务必用 `<div data-slot="table" data-striped="true">` 与可聚焦的 `table-scroll-container` 包裹原生 `<table>`，数值列加 `data-align="end"`。
- **技术文档**参考 `assets/article.html`：长文在 `prose` 本身加 `data-width="reading"`，按正文语言设置或继承 `lang`（中文约 40 字，其他语言 65ch）。中文段落自动混排留白，路径用 `code` 标记。宽表、图示与代码块放在阅读栏外，多行代码用 `code-block`（`data-lines="true"` 时每行用 `<span>` 包裹），里程碑用 `timeline`，流程用 `steps`（当前步标 `aria-current="step"`）。打印分页在 `prose` 直接子项加 `data-break="before | after | avoid"`。

## 表单、设置页与零 JS 浮层

- **桌面设置页**参考 `assets/preferences.html`：用 `preferences` > `preference-group` > `preference-row` 组织分组设置项，右侧放原生 `switch`（`<input type="checkbox" data-slot="switch" role="switch">`）、`segmented-control`、`select` 或 `slider`。
- **通用表单**用 `form`、`fieldset`、`field`（含 `label`、控件、`description`、`field-error`）。`field-error` 在控件 `:user-invalid` 或 `aria-invalid="true"` 时自动显示。
- **零 JS 浮层**参考 `assets/overlays.html`：
  - `modal`、`alert-dialog`（加 `role="alertdialog" closedby="none"`）、`drawer`（`data-placement="right|left|top|bottom"`）、`sheet` 均基于原生 `<dialog>`，开关按钮写 `type="button" commandfor="<id>" command="show-modal | close"`。
  - `popover` 与 `dropdown` 基于原生 `popover` 属性与 `popovertarget`；`toast` 用 `popover="manual"` 并附带 `close-button`；互斥折叠用 `accordion` 内同名 `details[name]`。

## 交付自查

1. 核对所用槽位与属性均在 `references/manifest.json` 范围内，无手写覆盖配色。
2. 单文件交付时确认 CSS 已完整内联、无外链依赖、禁用 JS 与断网下排版与原生交互正常。
3. 检查窄屏下 `split-view`、`app-shell`、表格横滚与打印分页无溢出或截断。

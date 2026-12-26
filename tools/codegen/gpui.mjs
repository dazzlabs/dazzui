import fs from 'node:fs'
import { createRequire } from 'node:module'
import path from 'node:path'
import {
  BASE_SUPPORT,
  CHILDREN as C,
  collectGlyphNames,
  extendSupport,
  gaps,
  hasOnlyKeys,
  rustRawString,
  validateWindowChrome,
  validTabsItems,
  walkScene,
  WINDOW_SUPPORT,
} from './support.mjs'
import { HarmonyReactCompiler } from './harmony-react.mjs'
import { scenesJson } from './scenes.mjs'

/*
 * The GPUI example's generated sources: the stories as data, the glyphs
 * they name, and the themes the window offers — and one file in the kit
 * itself, the glyphs its components draw.
 */
const SIDEBAR_GROUP_ACTION = [
  'label',
  'size',
  'variant',
  'tint',
  'disabled',
  'onClick',
  C,
]
const GPUI_TEXT_FIELD = [
  ...BASE_SUPPORT.TextField,
  'leading',
  'trailing',
  'fullWidth',
]

export const SUPPORT = extendSupport(BASE_SUPPORT, {
  replace: {
    PreferenceGroup: ['title', 'description', C],
    PreferenceRow: ['title', 'subtitle', 'icon', 'align', 'href', 'onOpen', C],
    PreferenceSection: ['label', 'footer', 'variant', C],
  },
  add: {
    ...WINDOW_SUPPORT,
    Toggle: ['pressed', 'onPressedChange'],
    SearchField: ['size', 'shortcut'],
    NumberField: [
      'value',
      'onValueChange',
      'onValueCommitted',
      'smallStep',
      'largeStep',
      'snapOnStep',
      'allowWheelScrub',
      'allowOutOfRange',
      'size',
      'state',
      'tint',
      'disabled',
      'readOnly',
      'placeholder',
    ],
    FieldValue: ['size', 'mono', C],
    SidebarMenuSub: [C],
    SidebarInput: [...GPUI_TEXT_FIELD, 'tint', 'value', 'onValueChange'],
    SidebarRail: ['label', 'disabled', 'onClick'],
    SidebarMenuSubItem: [C],
    SidebarGroupAction: SIDEBAR_GROUP_ACTION,
    SidebarMenuAction: [...SIDEBAR_GROUP_ACTION, 'showOnHover'],
    SidebarMenuSubButton: [
      'icon',
      'active',
      'size',
      'variant',
      'tint',
      'disabled',
      'onClick',
      C,
    ],
    SidebarMenuButton: ['size', 'variant', 'tint', 'disabled'],
    Checkbox: [
      'value',
      'parent',
      'readOnly',
      'checked',
      'onCheckedChange',
      'color',
    ],
    CheckboxGroup: [
      'value',
      'defaultValue',
      'allValues',
      'disabled',
      'onValueChange',
      C,
    ],
    PreferenceDivider: ['orientation', 'tone'],
    PreferenceBackButton: ['onClick', C],
    Sidebar: [
      'density',
      'resizable',
      'defaultWidth',
      'minWidth',
      'maxWidth',
      'onWidthChange',
      'onCollapse',
      'collapseThreshold',
      'resizeLabel',
    ],
    Tree: ['variant'],
    Card: ['padding', 'interactive'],
    CardHeader: ['title', 'description', 'actions', C],
    AccordionItem: ['truncate'],
    Collapsible: ['truncate'],
    Dialog: ['contained'],
    DialogHeader: ['leading', 'trailing', 'monoSubtitle'],
    EmptyState: ['icon', 'description'],
    Table: ['bordered'],
    TextField: ['leading', 'trailing', 'fullWidth'],
  },
})

/** Addresses for opted-in examples, without widening shared conformance. */
export function extensionScenes(stories, shared) {
  const contract = JSON.parse(
    scenesJson(stories, { stage: ['ChromeBar', 'WindowPane'] })
  )
  const sharedIds = new Set(
    JSON.parse(shared).stories.flatMap(story =>
      story.scenes.map(scene => scene.id)
    )
  )
  contract.stories = contract.stories
    .map(story => ({
      ...story,
      scenes: story.scenes.filter(scene => !sharedIds.has(scene.id)),
    }))
    .filter(story => story.scenes.length)
  return JSON.stringify(contract, null, 2) + '\n'
}

/** Every component and prop a story sets that GPUI does not draw. */
export function unsupported(stories) {
  const found = gaps(stories, SUPPORT, 'GPUI')
  const checkScene = (scene, where) =>
    walkScene(scene, value => {
      const props = value.props ?? {}
      if (value.$el === 'PreferenceThemeSwatches') {
        const prop = props.options
        const options = prop?.$state ? scene.state?.[prop.$state] : prop
        if (
          !Array.isArray(options) ||
          !options.every(
            option =>
              option &&
              typeof option.value === 'string' &&
              typeof option.label === 'string' &&
              (option.theme === undefined ||
                typeof option.theme === 'string') &&
              hasOnlyKeys(option, ['value', 'label', 'theme'])
          )
        )
          found.push(`${where}: unmapped PreferenceThemeSwatches options`)
      }
      if (['WindowFrame', 'WindowTitlebar'].includes(value.$el))
        validateWindowChrome(props, where, found, {
          platformPrefix: 'unmapped',
          otherPrefix: 'unmapped',
        })
      if (value.$el === 'Tabs') {
        const items = props.items?.$state
          ? scene.state?.[props.items.$state]
          : props.items
        if (!validTabsItems(items)) found.push(`${where}: unmapped Tabs items`)
      }
      if (
        value.$el === 'ChromeBar' &&
        (props.background !== 'surface-chrome' ||
          props.borderColor !== 'border' ||
          props.borderWidth !== 'stroke.hairline')
      )
        found.push(`${where}: unmapped ChromeBar tokens`)
    })
  for (const story of stories) {
    checkScene(story.preview, `${story.id} preview`)
    for (const example of story.examples)
      checkScene(example.scene, `${story.id} / ${example.title}`)
  }
  return found
}

/** React-only pages, each read by the sealed native grammar. */
export function readReactStories(root) {
  return ['tabs', 'window-frame'].map(id => {
    const sourceFile = `react/${id}.tsx`
    const source = fs.readFileSync(
      path.join(root, 'packages/js/dazzui/example/src/stories', sourceFile),
      'utf8'
    )
    const story = new HarmonyReactCompiler(`stories/${sourceFile}`, source, {
      kitValues: {},
    }).story()
    if (story.id !== id)
      throw new Error(`The GPUI React-only reader expects ${id}`)
    return { ...story, sourceFile }
  })
}

const header =
  '// Generated by tools/codegen from the React example. Do not edit.\n'

const RUST_KEYWORDS = new Set(
  'as async await break const continue crate dyn else enum extern false fn for if impl in let loop match mod move mut pub ref return self static struct super trait true type unsafe use where while'.split(
    ' '
  )
)

const snake = id => id.replace(/-/g, '_')
/** A story's module: the React file's name, in Rust's casing. */
const module = id =>
  RUST_KEYWORDS.has(snake(id)) ? `r#${snake(id)}` : snake(id)

/** A story's file name on GPUI. */
export const storyFile = id => `${snake(id)}.rs`

/**
 * A story as JSON inside a raw string, parsed once at launch — the SwiftUI
 * example's arrangement, for the same reason: a literal tree of Rust values
 * this size would cost the compiler more than the data is worth.
 */
export function storyRs(story) {
  const json = JSON.stringify(
    {
      id: story.id,
      name: story.name,
      summary: story.summary,
      preview: story.preview,
      examples: story.examples.map(({ title, note, scene }) => ({
        title,
        ...(note ? { note } : {}),
        demo: scene,
      })),
    },
    null,
    2
  )
  return `// Generated by tools/codegen from
// packages/js/dazzui/example/src/stories/${story.sourceFile ?? `${story.id}.tsx`}. Do not edit.

pub const STORY: &str = ${rustRawString(`\n${json}\n`)};
`
}

/** Every story, in the order the React example lists them. */
export function storiesIndexRs(stories) {
  return `${header}
${stories.map(story => `mod ${module(story.id)};`).join('\n')}

/// Every story's JSON, in the order the React example lists them.
pub static SOURCES: &[&str] = &[
${stories.map(story => `    ${module(story.id)}::STORY,`).join('\n')}
];
`
}

/* Glyphs ----------------------------------------------------------------- */

const exampleRequire = root =>
  createRequire(path.join(root, 'packages/js/dazzui/example/package.json'))

let renderer
const svgCache = new Map()
/**
 * A Fluent glyph's SVG, exactly as React renders it: the icon component is
 * rendered to markup and its paths kept, so GPUI draws the same outline the
 * web does rather than a second source's idea of it.
 */
export function glyphSvg(root, name) {
  if (svgCache.has(name)) return svgCache.get(name)
  renderer ??= (() => {
    const require = exampleRequire(root)
    const React = require('react')
    const { renderToStaticMarkup } = require('react-dom/server')
    const icons = require('@fluentui/react-icons')
    return glyph => {
      if (!icons[glyph]) throw new Error(`No Fluent glyph named ${glyph}`)
      return renderToStaticMarkup(React.createElement(icons[glyph]))
    }
  })()
  const markup = renderer(name)
  const grid = Number(/viewBox="0 0 (\d+) \1"/.exec(markup)?.[1])
  const paths = [...markup.matchAll(/ d="([^"]+)"/g)].map(match => match[1])
  if (!grid || !paths.length) throw new Error(`Unreadable glyph ${name}`)
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${grid} ${grid}">${paths
    .map(d => `<path fill="#000" d="${d}"/>`)
    .join('')}</svg>`
  svgCache.set(name, svg)
  return svg
}

/** `ChevronDown12Regular` → `CHEVRON_DOWN_12_REGULAR`. */
const constant = name =>
  name
    .replace(/([a-z])([A-Z0-9])/g, '$1_$2')
    .replace(/([0-9])([A-Z])/g, '$1_$2')
    .toUpperCase()

/** The Fluent glyphs the `.tsx` files in a directory import. */
function importedGlyphs(dir) {
  const names = new Set()
  for (const file of fs.readdirSync(dir).filter(f => f.endsWith('.tsx'))) {
    const source = fs.readFileSync(path.join(dir, file), 'utf8')
    for (const match of source.matchAll(
      /import\s*\{([^}]+)\}\s*from\s*'@fluentui\/react-icons'/g
    ))
      for (const item of match[1].split(','))
        if (item.trim()) names.add(item.trim().split(/\s+as\s+/)[0])
  }
  return [...names].sort()
}

// Native kits reference these Fluent assets directly. React's IconProvider
// can change its defaults without changing those native resource names.
export const kitGlyphNames = [
  'ArrowUpRight12Regular',
  'CalendarLtr16Regular',
  'Checkmark12Filled',
  'Checkmark16Regular',
  'ChevronDown12Regular',
  'ChevronLeft12Regular',
  'ChevronLeft16Regular',
  'ChevronRight12Regular',
  'ChevronUp12Regular',
  'ChevronUpDown16Regular',
  'Copy16Regular',
  'Dismiss12Regular',
  'DismissCircle12Filled',
  'DismissRegular',
  'MoreHorizontalRegular',
  'PanelLeft20Regular',
  'Search16Regular',
  'Subtract12Filled',
]

/**
 * The kit's glyphs, embedded: a path constant per glyph for a component to
 * draw, and the table `dazzui::Assets` serves them from.
 */
export function kitGlyphsRs(root, names = kitGlyphNames) {
  return `${header}//! The Fluent glyphs used by the native components.

${names.map(name => `pub const ${constant(name)}: &str = "dazzui/${name}.svg";`).join('\n')}

/// Every glyph above, by its asset path, as SVG.
pub(crate) static SVGS: &[(&str, &str)] = &[
${names.map(name => `    (${constant(name)}, ${rustRawString(glyphSvg(root, name))}),`).join('\n')}
];
`
}

/**
 * The Fluent glyphs the example draws, by their React name: those the
 * stories name, and those the React window imports, since the GPUI window
 * is drawn to the same glyphs.
 */
export function glyphsRs(root, stories) {
  const svgs = glyphSvgs(root, stories)
  return `${header}
/// The Fluent glyphs the example draws, by their React name, as SVG.
pub static GLYPHS: &[(&str, &str)] = &[
${[...svgs].map(([name, svg]) => `    (${JSON.stringify(name)}, ${rustRawString(svg)}),`).join('\n')}
];
`
}

export function glyphSvgs(root, stories) {
  const window = path.join(root, 'packages/js/dazzui/example/src/components')
  const names = collectGlyphNames(stories, importedGlyphs(window))
  return new Map([...names].sort().map(name => [name, glyphSvg(root, name)]))
}

/* Themes ----------------------------------------------------------------- */

/** The themes, as the React window groups them. */
export function themesRs(groups, generated) {
  for (const group of groups)
    for (const family of group.families)
      for (const half of ['light', 'dark'])
        if (!generated.includes(`name: "${family.value}-${half}"`))
          throw new Error(
            `The GPUI package has no theme named ${family.value}-${half}`
          )
  return `${header}
/// A theme family: one name, in light and in dark.
pub struct ThemeFamily {
    pub value: &'static str,
    pub title: &'static str,
}

pub struct ThemeFamilyGroup {
    pub title: &'static str,
    pub families: &'static [ThemeFamily],
}

pub static THEME_FAMILY_GROUPS: &[ThemeFamilyGroup] = &[
${groups
  .map(
    group => `    ThemeFamilyGroup {
        title: ${JSON.stringify(group.title)},
        families: &[
${group.families.map(family => `            ThemeFamily { value: ${JSON.stringify(family.value)}, title: ${JSON.stringify(family.title)} },`).join('\n')}
        ],
    },`
  )
  .join('\n')}
];
`
}

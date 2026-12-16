import type {
  Story,
  StoryExtension,
} from '../../../packages/js/dazzui/example/src/lib/story'
import componentApiData from '../generated/component-api.json'
import type { Locale } from './i18n'
import type { CodeToolkit } from './toolkit-context'

export interface ComponentPropDoc {
  name: string
  type: string
  required: boolean
  defaultValue: string | null
  description: string
}

export interface ComponentApiTable {
  component: string
  interfaceName: string
  sourceFile: string
  props: ComponentPropDoc[]
}

const COMPONENT_API = componentApiData as Record<string, ComponentApiTable[]>

export function getComponentApi(storyId: string): ComponentApiTable[] {
  return COMPONENT_API[storyId] ?? []
}

export type ComponentCategoryId =
  | 'inputs'
  | 'data-display'
  | 'feedback'
  | 'surfaces'
  | 'navigation'
  | 'overlays-layout'

export interface ComponentCategoryMeta {
  id: ComponentCategoryId
  label: Record<Locale, string>
}

export const COMPONENT_CATEGORIES: readonly ComponentCategoryMeta[] = [
  { id: 'inputs', label: { en: 'Inputs', zh: '输入控件' } },
  { id: 'data-display', label: { en: 'Data Display', zh: '数据展示' } },
  { id: 'feedback', label: { en: 'Feedback', zh: '状态与反馈' } },
  { id: 'surfaces', label: { en: 'Surfaces', zh: '容器与表面' } },
  { id: 'navigation', label: { en: 'Navigation', zh: '导航与操作' } },
  {
    id: 'overlays-layout',
    label: { en: 'Overlays & Layout', zh: '浮层与布局' },
  },
]

const CATEGORY_MAP: Record<string, ComponentCategoryId> = {
  // Inputs
  button: 'inputs',
  'icon-button': 'inputs',
  'split-button': 'inputs',
  'copy-button': 'inputs',
  checkbox: 'inputs',
  radio: 'inputs',
  switch: 'inputs',
  slider: 'inputs',
  rating: 'inputs',
  'text-field': 'inputs',
  'password-field': 'inputs',
  'search-field': 'inputs',
  'number-field': 'inputs',
  'token-field': 'inputs',
  'editable-text': 'inputs',
  select: 'inputs',
  combobox: 'inputs',
  'otp-field': 'inputs',
  calendar: 'inputs',
  'date-picker': 'inputs',
  'date-range-picker': 'inputs',
  'color-picker': 'inputs',
  'font-picker': 'inputs',
  'file-dropzone': 'inputs',
  'shortcut-recorder': 'inputs',
  form: 'inputs',
  'form-field': 'inputs',
  toggle: 'inputs',
  'segmented-control': 'inputs',
  'option-card': 'inputs',

  // Data display
  avatar: 'data-display',
  badge: 'data-display',
  tag: 'data-display',
  'status-dot': 'data-display',
  table: 'data-display',
  'data-grid': 'data-display',
  'tree-data-grid': 'data-display',
  'list-view': 'data-display',
  'description-list': 'data-display',
  tree: 'data-display',
  code: 'data-display',
  typography: 'data-display',
  icon: 'data-display',
  'key-cap': 'data-display',
  divider: 'data-display',
  'empty-state': 'data-display',
  'section-label': 'data-display',
  'step-list': 'data-display',
  extras: 'data-display',

  // Feedback
  progress: 'feedback',
  meter: 'feedback',
  spinner: 'feedback',
  skeleton: 'feedback',
  callout: 'feedback',
  banner: 'feedback',
  guidance: 'feedback',
  toast: 'feedback',
  dialog: 'feedback',
  drawer: 'feedback',

  // Surfaces
  card: 'surfaces',
  accordion: 'surfaces',
  collapsible: 'surfaces',
  preferences: 'surfaces',
  inspector: 'surfaces',
  'desktop-controls': 'surfaces',
  'window-frame': 'surfaces',

  // Navigation
  tabs: 'navigation',
  'pill-tabs': 'navigation',
  breadcrumb: 'navigation',
  pagination: 'navigation',
  menu: 'navigation',
  'command-palette': 'navigation',
  link: 'navigation',
  sidebar: 'navigation',
  'activity-bar': 'navigation',
  'action-bar': 'navigation',
  toolbar: 'navigation',
  'filter-bar': 'navigation',
  'find-replace-bar': 'navigation',
  'status-bar': 'navigation',

  // Overlays & Layout
  popover: 'overlays-layout',
  'preview-card': 'overlays-layout',
  tooltip: 'overlays-layout',
  splitter: 'overlays-layout',
  'dock-area': 'overlays-layout',
  'scroll-area': 'overlays-layout',
}

type StoryModule = { default: Story }
type ReactModule = { default: Story | StoryExtension }

const compiledModules = import.meta.glob<StoryModule>(
  '../../../packages/js/dazzui/example/src/stories/*.tsx',
  { eager: true }
)

const reactModules = import.meta.glob<ReactModule>(
  '../../../packages/js/dazzui/example/src/stories/react/*.tsx',
  { eager: true }
)

const compiledRaw = import.meta.glob<string>(
  '../../../packages/js/dazzui/example/src/stories/*.tsx',
  { query: '?raw', import: 'default', eager: true }
)

const reactRaw = import.meta.glob<string>(
  '../../../packages/js/dazzui/example/src/stories/react/*.tsx',
  { query: '?raw', import: 'default', eager: true }
)

const isStory = (entry: Story | StoryExtension): entry is Story =>
  'Preview' in entry

export interface CatalogStory extends Story {
  category: ComponentCategoryId
  isCrossPlatform: boolean
  sourceFile: string
  rawSource: string
}

function findRawByStoryId(
  map: Record<string, string>,
  id: string
): { file: string; raw: string } | null {
  for (const [key, raw] of Object.entries(map)) {
    const fileName = key.split('/').pop() ?? ''
    if (fileName === `${id}.tsx`) {
      const marker = 'packages/js/dazzui/'
      const idx = key.indexOf(marker)
      return {
        file: idx >= 0 ? key.slice(idx) : fileName,
        raw,
      }
    }
  }
  return null
}

const compiledStories: Story[] = Object.values(compiledModules)
  .map(mod => mod.default)
  .filter(Boolean)
  .sort((a, b) => a.name.localeCompare(b.name))

const reactEntries = Object.values(reactModules)
  .map(mod => mod.default)
  .filter(Boolean)

export const CATALOG_STORIES: readonly CatalogStory[] = [
  ...compiledStories.map(story => {
    const extra = reactEntries.filter(
      entry => !isStory(entry) && entry.id === story.id
    )
    const rawInfo = findRawByStoryId(compiledRaw, story.id)
    return {
      ...story,
      examples: extra.length
        ? [...story.examples, ...extra.flatMap(e => e.examples)]
        : story.examples,
      category: CATEGORY_MAP[story.id] ?? 'overlays-layout',
      isCrossPlatform: true,
      sourceFile:
        rawInfo?.file ??
        `packages/js/dazzui/example/src/stories/${story.id}.tsx`,
      rawSource: rawInfo?.raw ?? '',
    }
  }),
  ...reactEntries.filter(isStory).map(story => {
    const rawInfo = findRawByStoryId(reactRaw, story.id)
    return {
      ...story,
      category: CATEGORY_MAP[story.id] ?? 'overlays-layout',
      isCrossPlatform: false,
      sourceFile:
        rawInfo?.file ??
        `packages/js/dazzui/example/src/stories/react/${story.id}.tsx`,
      rawSource: rawInfo?.raw ?? '',
    }
  }),
].sort((a, b) => a.name.localeCompare(b.name))

export function getStoryById(id: string): CatalogStory | undefined {
  return CATALOG_STORIES.find(story => story.id === id)
}

export function getStoriesByCategory(): {
  category: ComponentCategoryMeta
  stories: CatalogStory[]
}[] {
  return COMPONENT_CATEGORIES.map(category => ({
    category,
    stories: CATALOG_STORIES.filter(story => story.category === category.id),
  })).filter(group => group.stories.length > 0)
}

export function slugifyHeading(text: string): string {
  return text
    .toLowerCase()
    .replaceAll(/[^a-z0-9\u4e00-\u9fa5]+/g, '-')
    .replaceAll(/^-+|-+$/g, '')
}

function dedent(source: string): string {
  const lines = source.replace(/^\n+|\n+$/g, '').split('\n')
  const nonEmpty = lines.filter(line => line.trim().length > 0)
  if (nonEmpty.length === 0) return ''
  const indent = Math.min(
    ...nonEmpty.map(line => {
      const match = line.match(/^\s*/)
      return match ? match[0].length : 0
    })
  )
  return lines.map(line => line.slice(indent)).join('\n')
}

/**
 * Extracts the exact `Demo` JSX/component snippet for a given example title
 * directly from the raw story source file, falling back to a concise React
 * import snippet when an example comes from an extension file.
 */
export function extractReactExampleCode(
  story: CatalogStory,
  exampleTitle: string
): string {
  const raw = story.rawSource
  if (raw) {
    const escaped = exampleTitle.replaceAll(/[.*+?^${}()|[\]\\]/g, '\\$&')
    const titlePattern = new RegExp(`title:\\s*['"\`]${escaped}['"\`]`)
    const match = titlePattern.exec(raw)
    if (match) {
      const demoIdx = raw.indexOf('Demo:', match.index)
      if (demoIdx !== -1) {
        // Walk balanced braces/parens from `Demo:` until the closing `,` or `}` of the example object
        let depthParen = 0
        let depthBrace = 0
        let inStr: string | null = null
        let escapedChar = false
        let end = raw.length
        for (let i = demoIdx + 5; i < raw.length; i++) {
          const ch = raw[i]
          if (escapedChar) {
            escapedChar = false
            continue
          }
          if (ch === '\\') {
            escapedChar = true
            continue
          }
          if (inStr) {
            if (ch === inStr) inStr = null
            continue
          }
          if (ch === "'" || ch === '"' || ch === '`') {
            inStr = ch
            continue
          }
          if (ch === '(') depthParen++
          else if (ch === ')') depthParen--
          else if (ch === '{') depthBrace++
          else if (ch === '}') {
            if (depthBrace === 0 && depthParen === 0) {
              end = i
              break
            }
            depthBrace--
          } else if (ch === ',' && depthBrace === 0 && depthParen === 0) {
            end = i
            break
          }
        }
        const snippet = raw.slice(demoIdx + 5, end).trim()
        if (snippet) {
          const importMatch = raw.match(
            /^import\s+[\s\S]*?from\s+['"]@dazzlabs\/dazzui['"]/m
          )
          const importLine = importMatch
            ? importMatch[0]
            : `import { ${story.name.replaceAll(/\s+/g, '')} } from '@dazzlabs/dazzui'`
          const lines = snippet.split('\n')
          const formatted =
            lines.length > 1
              ? [lines[0], dedent(lines.slice(1).join('\n'))].join('\n')
              : snippet
          const indented = formatted
            .split('\n')
            .map((line, i) => (i === 0 ? line : line ? `  ${line}` : ''))
            .join('\n')
          return `${importLine}\n\nexport function Example() {\n  const Demo = ${indented}\n  return <Demo />\n}`
        }
      }
    }
  }

  const componentSymbol = story.name.replaceAll(/\s+/g, '')
  return `import { ${componentSymbol} } from '@dazzlabs/dazzui'\n\nexport function Example() {\n  return <${componentSymbol} />\n}`
}

/**
 * Produces idiomatic usage code for React (real extracted TSX), Flutter,
 * SwiftUI, and GPUI for any component example.
 */
export function getExampleCode(
  story: CatalogStory,
  exampleTitle: string,
  toolkit: CodeToolkit
): string {
  if (toolkit === 'react') {
    return extractReactExampleCode(story, exampleTitle)
  }

  const pascal = story.name.replaceAll(/\s+/g, '')
  const snake = story.id.replaceAll('-', '_')

  if (toolkit === 'flutter') {
    return `import 'package:dazzui/dazzui.dart';
import 'package:flutter/widgets.dart';

// ${story.name} — ${exampleTitle}
class ${pascal}Example extends StatelessWidget {
  const ${pascal}Example({super.key});

  @override
  Widget build(BuildContext context) {
    return Dazz${pascal}(
      // Uses DazzUI semantic tint, size & generated theme tokens
    );
  }
}`
  }

  if (toolkit === 'swiftui') {
    return `import DazzUI
import SwiftUI

// ${story.name} — ${exampleTitle}
struct ${pascal}Example: View {
  var body: some View {
    Dazz${pascal}()
      .dazzTheme(.brightLight)
  }
}`
  }

  // gpui (Rust)
  return `use dazzui::prelude::*;
use gpui::*;

// ${story.name} — ${exampleTitle}
fn render_${snake}(cx: &mut Context<Self>) -> impl IntoElement {
    ${pascal}::new("${story.id}")
        .tint(Tint::Primary)
}`
}

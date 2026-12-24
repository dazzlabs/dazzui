import {
  BASE_SUPPORT,
  CHILDREN as C,
  extendSupport,
  gaps,
  hasOnlyKeys,
  walkScene,
} from './support.mjs'
import { glyphSvgs, glyphSvg, kitGlyphNames } from './gpui.mjs'

// Keep this list beside the native scene mapper: a listed prop must be read.
export const SUPPORT = extendSupport(BASE_SUPPORT, {
  omit: {
    PreferenceThemeSwatches: true,
    Select: ['state'],
    AvatarGroup: ['size'],
    Calendar: ['navigation', 'aria-label'],
    DateRangePicker: ['weekStartsOn'],
    Autocomplete: ['size'],
    Tree: ['expanded', 'onExpandedChange', 'tint'],
  },
  add: {
    FormField: ['tint'],
    EmptyState: [C],
    Avatar: ['tint', 'fallback', 'src'],
    Callout: ['icon'],
    Collapsible: ['open', 'onOpenChange'],
    RadioGroup: ['value', 'onValueChange', 'tint'],
    SegmentedControl: ['defaultValue', 'tint', 'stretch'],
    IconButton: ['disabled', 'onClick'],
    Checkbox: ['checked', 'onCheckedChange'],
    Switch: ['checked', 'onCheckedChange'],
    Toggle: ['tint', 'disabled', 'pressed', 'onPressedChange'],
    TextField: ['tint', 'value', 'onValueChange'],
    Slider: [
      'tint',
      'disabled',
      'value',
      'onValueChange',
      'min',
      'max',
      'step',
    ],
    Accordion: ['value', 'onValueChange'],
    NumberField: ['onValueChange'],
    OtpField: ['onValueChange'],
    Combobox: ['onValueChange'],
    OptionCard: [C],
    PillTabs: ['value', 'onValueChange'],
    Autocomplete: ['onValueChange'],
  },
})

const MENU_KEYS = [
  'label',
  'icon',
  'shortcut',
  'disabled',
  'onSelect',
  'checked',
  'items',
]
const CHOICE_KEYS = ['value', 'label', 'disabled', 'icon', 'hint', 'count']
const TREE_KEYS = ['id', 'label', 'icon', 'meta', 'disabled', 'children']

export function sceneGaps(id, scene) {
  const problems = gaps(
    [{ id, preview: scene, examples: [] }],
    SUPPORT,
    'Native Shell'
  )
  const validMenu = items =>
    Array.isArray(items) &&
    items.every(item =>
      item.type === 'separator'
        ? hasOnlyKeys(item, ['type'])
        : typeof item.label === 'string' &&
          hasOnlyKeys(item, MENU_KEYS) &&
          (!item.items || validMenu(item.items))
    )
  const validTree = items =>
    Array.isArray(items) &&
    items.every(
      o =>
        typeof o.id === 'string' &&
        typeof o.label === 'string' &&
        hasOnlyKeys(o, TREE_KEYS) &&
        (!o.children || validTree(o.children))
    )
  const validSelect = items =>
    Array.isArray(items) &&
    items.every(o =>
      o.options
        ? typeof o.label === 'string' &&
          hasOnlyKeys(o, ['label', 'options']) &&
          validSelect(o.options)
        : typeof o.label === 'string' &&
          hasOnlyKeys(o, ['value', 'label', 'disabled'])
    )

  walkScene(scene, value => {
    const props = value.props ?? {}
    if (value.$el === 'Badge' && props.variant === 'weak')
      problems.push(`${id}: Badge variant ${props.variant} is not mapped`)
    if (value.$el === 'RadioGroup') {
      const items = props.items ?? props.options
      if (
        !Array.isArray(items) ||
        items.some(
          o =>
            typeof o.label !== 'string' ||
            !hasOnlyKeys(o, ['value', 'label', 'disabled'])
        )
      )
        problems.push(`${id}: rich choice items are not mapped`)
    }
    if (['Menu', 'ContextMenu', 'Menubar'].includes(value.$el)) {
      const valid =
        value.$el === 'Menubar'
          ? Array.isArray(props.menus) &&
            props.menus.every(
              m =>
                typeof m.label === 'string' &&
                hasOnlyKeys(m, ['label', 'items']) &&
                validMenu(m.items)
            )
          : validMenu(props.items)
      if (!valid) problems.push(`${id}: unsupported menu item data`)
    }
    if (['SegmentedControl', 'PillTabs', 'ToggleGroup'].includes(value.$el)) {
      if (
        !Array.isArray(props.items) ||
        props.items.some(
          o => typeof o.value !== 'string' || !hasOnlyKeys(o, CHOICE_KEYS)
        )
      )
        problems.push(`${id}: unsupported choice item data`)
    }
    if (value.$el === 'Tree' && !validTree(props.items))
      problems.push(`${id}: unsupported tree item data`)
    if (value.$el === 'Select' || value.$el === 'Combobox') {
      if (!validSelect(props.options))
        problems.push(`${id}: rich select options are not mapped`)
      if (props.placeholder && typeof props.placeholder !== 'string')
        problems.push(`${id}: rich select placeholders are not mapped`)
    }
    if (
      '$do' in value &&
      value.$do.some(action => !('set' in action) && !('toast' in action))
    )
      problems.push(`${id}: action other than a state setter is not mapped`)
  })
  return [...new Set(problems)]
}

export function storyData(story) {
  const scene = (id, title, value, note) => ({
    id,
    title,
    ...(note ? { note } : {}),
    ...value,
    gaps: sceneGaps(id, value),
  })
  return {
    id: story.id,
    name: story.name,
    summary: story.summary,
    preview: scene(`${story.id}/preview`, 'Preview', story.preview),
    examples: story.examples.map((e, i) =>
      scene(`${story.id}/${i}`, e.title, e.scene, e.note)
    ),
  }
}

export function unsupported(stories) {
  return stories.flatMap(story => {
    const data = storyData(story)
    return [data.preview, ...data.examples].flatMap(scene => scene.gaps)
  })
}

export function outputs(root, stories, themes) {
  const base = 'packages/rust/dazzui-nsh'
  const data = stories.map(storyData)
  const files = new Map(
    data.map(story => [
      `${base}/example/src/stories/${story.id}.json`,
      JSON.stringify(story, null, 2) + '\n',
    ])
  )
  files.set(
    `${base}/example/src/stories/mod.rs`,
    `// Generated by tools/codegen from React stories. Do not edit.\npub const STORIES: &[&str] = &[\n${data.map(s => `    include_str!(${JSON.stringify(s.id + '.json')}),`).join('\n')}\n];\n`
  )
  files.set(
    `${base}/example/src/generated/themes.json`,
    JSON.stringify(themes, null, 2) + '\n'
  )
  files.set(
    `${base}/example/coverage.json`,
    JSON.stringify(
      data
        .flatMap(s => [s.preview, ...s.examples])
        .map(s => ({ id: s.id, supported: s.gaps.length === 0, gaps: s.gaps })),
      null,
      2
    ) + '\n'
  )
  const icons = glyphSvgs(root, stories)
  for (const name of kitGlyphNames(root)) icons.set(name, glyphSvg(root, name))
  files.set(
    `${base}/src/generated/glyphs.rs`,
    `// Generated from React's Fluent icons by tools/codegen. Do not edit.\npub const GLYPHS: &[(&str, &str)] = &[\n${[
      ...icons,
    ]
      .sort(([a], [b]) => a.localeCompare(b))
      .map(
        ([name, svg]) =>
          `    (${JSON.stringify(name)}, r#"${svg.replaceAll('fill="#000"', 'fill="currentColor"')}"#),`
      )
      .join('\n')}\n];\n`
  )
  return files
}

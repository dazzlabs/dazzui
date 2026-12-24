import {
  BASE_SUPPORT,
  checkEnums,
  CHILDREN as C,
  extendSupport,
  gaps,
  isCssLength,
  isIntInRange,
  isPosNumber,
  rustRawString,
  SIDES,
  validateToastStructure,
  validToastOptions,
  walkScene,
} from './support.mjs'

// The GTK interpreter must implement every listed prop. Unsupported scenes
// remain visible as explicit gaps rather than rendering a misleading subset.
export const SUPPORT = extendSupport(BASE_SUPPORT, {
  omit: {
    PreferenceThemeSwatches: true,
    PreferenceGroup: ['action'],
    PreferenceSection: ['action'],
    PreferenceRow: ['icon'],
  },
  add: {
    SidebarFooter: [C],
    Splitter: ['onSizesChange'],
    IconButton: ['disabled'],
    OtpField: [
      'tint',
      'value',
      'defaultValue',
      'onValueChange',
      'onValueInvalid',
      'onValueComplete',
      'validationType',
      'mask',
      'readOnly',
      'disabled',
      'required',
    ],
    ShortcutRecorder: ['placeholder', 'recordingLabel', 'clearLabel', 'tint'],
    Avatar: ['tint', 'fallback'],
    Tooltip: ['align', 'delay', 'closeDelay', 'disabled'],
    PreviewCard: ['side', 'align', 'delay', 'closeDelay'],
    Popover: ['align'],
    Menu: ['align', 'side', 'tint'],
    ContextMenu: ['tint'],
    Menubar: ['tint', 'disabled'],
    Table: ['tint', 'aria-label'],
    TableRow: ['active', 'interactive', 'onClick'],
    Drawer: ['size'],
    ToastProvider: ['limit'],
    Accordion: ['value', 'onValueChange', 'disabled'],
    AccordionItem: ['icon', 'meta', 'disabled'],
    ToggleGroup: ['variant', 'tint'],
    Step: ['tint'],
    Combobox: [
      'value',
      'onValueChange',
      'size',
      'state',
      'tint',
      'disabled',
      'required',
      'readOnly',
    ],
    Autocomplete: [
      'value',
      'defaultValue',
      'onValueChange',
      'empty',
      'state',
      'tint',
      'mono',
      'disabled',
      'required',
      'readOnly',
    ],
    SearchField: ['size', 'disabled'],
    SegmentedControl: ['tint', 'stretch'],
    Tag: ['removeLabel', 'variant', 'size', 'disabled'],
    PillTabs: ['value', 'onValueChange', 'tint'],
    Meter: ['min', 'max'],
    OptionCard: ['tint'],
    Callout: ['icon'],
    Fieldset: ['disabled'],
    Checkbox: ['checked', 'onCheckedChange'],
    Switch: ['checked', 'onCheckedChange'],
    Select: ['mono', 'readOnly', 'required'],
    Slider: [
      'value',
      'tint',
      'disabled',
      'min',
      'max',
      'step',
      'largeStep',
      'minStepsBetweenValues',
      'thumbCollisionBehavior',
      'thumbAlignment',
      'onValueChange',
      'onValueCommitted',
    ],
    Spinner: ['tint', 'label'],
    NumberField: [
      'value',
      'onValueChange',
      'size',
      'tint',
      'state',
      'disabled',
    ],
    CodeBlock: ['wrap', 'actions'],
    Collapsible: ['icon', 'open', 'onOpenChange'],
    EmptyState: [C],
    Form: ['onFormSubmit', 'errors', 'validationMode'],
    FormField: ['tint', 'name', 'disabled', 'validationMode'],
    SidebarProvider: ['defaultOpen', 'open', 'onOpenChange'],
    Sidebar: ['side', 'collapsed', 'width'],
    SidebarMenuButton: ['variant', 'tint', 'size', 'disabled', 'aria-label'],
    SidebarMenuBadge: ['tint'],
    SidebarTrigger: [C, 'label', 'disabled'],
    Calendar: ['month', 'defaultMonth', 'onMonthChange', 'locale'],
    DateRangePicker: ['locale', 'labels'],
    Toggle: ['pressed', 'onPressedChange', 'tint', 'disabled'],
  },
})

const UNMAPPED_FORM_CONTROLS = [
  'Select',
  'Combobox',
  'Autocomplete',
  'OtpField',
  'NumberField',
  'DateRangePicker',
  'Checkbox',
  'Switch',
  'RadioGroup',
  'Slider',
  'Dialog',
  'Popover',
  'PreviewCard',
]
const TREE_ITEM_KEYS = [
  'id',
  'label',
  'icon',
  'meta',
  'disabled',
  'children',
  'text',
]
const MENU_ITEM_KEYS = [
  'label',
  'icon',
  'shortcut',
  'checked',
  'disabled',
  'onSelect',
]

const hasDynamicNode = value =>
  Array.isArray(value)
    ? value.some(hasDynamicNode)
    : Boolean(
        value &&
        typeof value === 'object' &&
        Object.entries(value).some(
          ([key, child]) => key.startsWith('$') || hasDynamicNode(child)
        )
      )

export function sceneGaps(id, scene) {
  const problems = gaps([{ id, preview: scene, examples: [] }], SUPPORT, 'GTK4')
  walkScene(scene.content, (value, inToast) => {
    const props = value.props ?? {}
    validateToastStructure(value, inToast, id, problems, {
      strictChildren: true,
    })
    for (const step of Array.isArray(value.$do) ? value.$do : []) {
      if (step.toast === undefined) continue
      if (!inToast)
        problems.push(`${id}: toast action requires a ToastProvider`)
      if (!validToastOptions(step.toast, { allowConcat: true }))
        problems.push(`${id}: rich or invalid toast options are not yet mapped`)
    }
    if (
      ['Table', 'TableHead', 'TableRow', 'Splitter'].includes(value.$el) &&
      value.children !== undefined &&
      !Array.isArray(value.children)
    )
      problems.push(`${id}: dynamic ${value.$el} children are not yet mapped`)
    if (
      value.$el === 'Table' &&
      Array.isArray(value.children) &&
      value.children.some(
        node => !['TableHead', 'TableRow'].includes(node?.$el)
      )
    )
      problems.push(`${id}: table children must be headers or rows`)
    if (
      ['TableHead', 'TableRow'].includes(value.$el) &&
      Array.isArray(value.children) &&
      value.children.some(node => node?.$el !== 'TableCell')
    )
      problems.push(`${id}: table rows need TableCell children`)
    if (
      value.$el === 'TableCell' &&
      ['head', 'align'].some(key => typeof props[key] === 'object')
    )
      problems.push(
        `${id}: dynamic table cell drawing props are not yet mapped`
      )
    if (['Combobox', 'Autocomplete'].includes(value.$el)) {
      if (props.empty !== undefined && typeof props.empty !== 'string')
        problems.push(`${id}: rich combobox empty content is not yet mapped`)
      if (value.$el === 'Combobox' && Array.isArray(props.options)) {
        for (const option of props.options.flatMap(
          item => item.options ?? [item]
        ))
          if (
            typeof option.value !== 'string' ||
            typeof option.label !== 'string'
          )
            problems.push(
              `${id}: combobox options need string values and labels`
            )
      }
      if (
        value.$el === 'Autocomplete' &&
        Array.isArray(props.items) &&
        props.items.some(item => typeof item !== 'string')
      )
        problems.push(`${id}: autocomplete suggestions must be strings`)
    }
    if (
      value.$el === 'Button' &&
      props.type !== undefined &&
      !['button', 'submit', 'reset'].includes(props.type)
    )
      problems.push(`${id}: dynamic button form actions are not yet mapped`)
    if (['Form', 'FormField'].includes(value.$el)) {
      if (
        props.validationMode !== undefined &&
        !['onSubmit', 'onBlur', 'onChange'].includes(props.validationMode)
      )
        problems.push(`${id}: dynamic form validation modes are not yet mapped`)
      if (
        value.$el === 'FormField' &&
        ['label', 'hint'].some(
          key => props[key] !== undefined && typeof props[key] !== 'string'
        )
      )
        problems.push(`${id}: rich form labels and hints are not yet mapped`)
      if (value.$el === 'Form') {
        const visitForm = node => {
          if (!node || typeof node !== 'object') return
          if (node !== value && node.$el === 'Form')
            problems.push(`${id}: nested forms are not supported`)
          if (node !== value && UNMAPPED_FORM_CONTROLS.includes(node.$el))
            problems.push(
              `${id}: form validation for ${node.$el} is not yet mapped`
            )
          if (node.children !== undefined && !Array.isArray(node.children))
            problems.push(`${id}: dynamic form children are not yet mapped`)
          for (const child of Array.isArray(node.children) ? node.children : [])
            visitForm(child)
        }
        visitForm(value)
      }
    }
    if (value.$el === 'Drawer') {
      if (props.side !== undefined && !SIDES.includes(props.side))
        problems.push(`${id}: dynamic drawer side is not yet mapped`)
      if (
        props.size !== undefined &&
        !isPosNumber(props.size) &&
        !isCssLength(props.size, { positive: true })
      )
        problems.push(`${id}: drawer size needs a positive fixed length`)
      for (const key of ['title', 'description'])
        if (props[key] !== undefined && typeof props[key] !== 'string')
          problems.push(
            `${id}: rich or dynamic drawer ${key} is not yet mapped`
          )
      if (!props.trigger?.$el)
        problems.push(`${id}: a drawer needs an authored trigger`)
      if (value.children !== undefined && !Array.isArray(value.children))
        problems.push(`${id}: dynamic drawer children are not yet mapped`)
    }
    if (value.$el?.startsWith('Sidebar')) {
      if (value.children !== undefined && !Array.isArray(value.children))
        problems.push(`${id}: dynamic sidebar children are not yet mapped`)
      if (value.$el === 'Sidebar') {
        checkEnums(
          props,
          {
            side: ['left', 'right'],
            variant: ['sidebar', 'floating', 'inset'],
            collapsible: ['offcanvas', 'icon', 'none'],
          },
          key =>
            problems.push(`${id}: dynamic sidebar ${key} is not yet mapped`)
        )
        if (props.width !== undefined && !isCssLength(props.width))
          problems.push(`${id}: sidebar width needs a fixed length`)
      }
      if (
        ['SidebarMenuButton', 'SidebarMenuBadge', 'SidebarGroupLabel'].includes(
          value.$el
        ) &&
        (Array.isArray(value.children) ? value.children : []).some(
          child => typeof child !== 'string' && typeof child !== 'number'
        )
      )
        problems.push(`${id}: rich sidebar captions are not yet mapped`)
      if (
        value.$el === 'SidebarMenuButton' &&
        props.tooltip !== undefined &&
        typeof props.tooltip !== 'string'
      )
        problems.push(`${id}: rich sidebar tooltips are not yet mapped`)
      if (
        value.$el === 'SidebarTrigger' &&
        props.label !== undefined &&
        typeof props.label !== 'string'
      )
        problems.push(
          `${id}: dynamic sidebar trigger labels are not yet mapped`
        )
      if (value.$el === 'SidebarTrigger' && (value.children ?? []).length)
        problems.push(`${id}: custom sidebar trigger glyphs are not yet mapped`)
    }
    if (value.$el === 'DateRangePicker') {
      for (const key of [
        'months',
        'weekStartsOn',
        'timeStep',
        'locale',
        'labels',
        'presets',
        'durations',
        'today',
      ])
        if (hasDynamicNode(props[key]))
          problems.push(`${id}: dynamic date-range ${key} is not yet mapped`)
      if (props.months !== undefined && ![1, 2].includes(props.months))
        problems.push(`${id}: date-range picker shows one or two months`)
      if (
        props.weekStartsOn !== undefined &&
        !isIntInRange(props.weekStartsOn, 0, 6)
      )
        problems.push(`${id}: invalid date-range week start`)
      if (
        props.timeStep !== undefined &&
        !isIntInRange(props.timeStep, 1, 1440)
      )
        problems.push(`${id}: date-range time step needs whole minutes`)
      if (
        props.presets !== undefined &&
        (!Array.isArray(props.presets) ||
          props.presets.some(
            p =>
              !Array.isArray(p.days) ||
              p.days.length !== 2 ||
              p.days.some(n => !Number.isInteger(n))
          ))
      )
        problems.push(`${id}: date-range presets need day offsets`)
      if (
        props.durations !== undefined &&
        (!Array.isArray(props.durations) ||
          props.durations.some(d => !Number.isInteger(d.minutes)))
      )
        problems.push(`${id}: date-range durations need whole minutes`)
    }
    if (value.$el === 'Calendar') {
      checkEnums(
        props,
        {
          mode: ['single', 'range'],
          months: [1, 2],
          weekStartsOn: [0, 1, 2, 3, 4, 5, 6],
          navigation: [true, false],
        },
        key =>
          problems.push(
            `${id}: dynamic or invalid calendar ${key} is not yet mapped`
          )
      )
      if (props.locale !== undefined && typeof props.locale !== 'string')
        problems.push(`${id}: dynamic calendar locales are not yet mapped`)
    }
    if (value.$el === 'Frame') {
      if (
        props.width !== undefined &&
        props.width !== '100%' &&
        !isCssLength(props.width)
      )
        problems.push(`${id}: frame widths need a fixed length or 100%`)
      if (props.height !== undefined && !isCssLength(props.height))
        problems.push(`${id}: frame heights need a fixed length`)
    }
    if (value.$el === 'Splitter') {
      if (
        props.orientation &&
        !['horizontal', 'vertical'].includes(props.orientation)
      )
        problems.push(`${id}: dynamic splitter orientation is not yet mapped`)
      if (
        Array.isArray(value.children) &&
        value.children.some(node => node?.$el !== 'SplitterPanel')
      )
        problems.push(`${id}: splitter children must be panels`)
    }
    if (value.$el === 'SplitterPanel') {
      for (const key of ['minSize', 'maxSize'])
        if (props[key] !== undefined && typeof props[key] !== 'number')
          problems.push(
            `${id}: dynamic splitter constraints are not yet mapped`
          )
    }
    if (value.$el === 'OtpField') {
      if (!Number.isInteger(props.length) || props.length <= 0)
        problems.push(`${id}: OTP length must be a positive committed integer`)
      if (
        props.groupAfter !== undefined &&
        (!Number.isInteger(props.groupAfter) || props.groupAfter < 0)
      )
        problems.push(
          `${id}: OTP grouping needs a committed nonnegative integer`
        )
      for (const key of [
        'groupAfter',
        'size',
        'state',
        'tint',
        'validationType',
        'required',
      ])
        if (typeof props[key] === 'object')
          problems.push(`${id}: dynamic OTP ${key} is not yet mapped`)
      if (
        props.validationType !== undefined &&
        !['numeric', 'alpha', 'alphanumeric', 'none'].includes(
          props.validationType
        )
      )
        problems.push(`${id}: unsupported OTP validation type`)
    }
    if (value.$el === 'Tree') {
      const ids = new Set()
      const walk = nodes => {
        if (!Array.isArray(nodes)) {
          problems.push(`${id}: dynamic tree arrays are not yet mapped`)
          return
        }
        for (const node of nodes) {
          if (!node || typeof node.id !== 'string' || ids.has(node.id))
            problems.push(`${id}: tree ids must be unique strings`)
          else ids.add(node.id)
          for (const key of Object.keys(node ?? {}))
            if (!TREE_ITEM_KEYS.includes(key))
              problems.push(`${id}: tree item ${key} is not yet mapped`)
          if (node?.children !== undefined) walk(node.children)
        }
      }
      walk(props.items)
      for (const key of ['size', 'tint'])
        if (typeof props[key] === 'object')
          problems.push(`${id}: dynamic tree drawing props are not yet mapped`)
    }
    if (['Menu', 'ContextMenu', 'Menubar'].includes(value.$el)) {
      const sets =
        value.$el === 'Menubar' ? props.menus : [{ items: props.items }]
      if (!Array.isArray(sets))
        problems.push(`${id}: dynamic menu arrays are not yet mapped`)
      else
        for (const menu of sets) {
          if (value.$el === 'Menubar') {
            if (typeof menu.label !== 'string')
              problems.push(`${id}: dynamic menubar labels are not yet mapped`)
            for (const key of Object.keys(menu))
              if (!['label', 'items', 'disabled'].includes(key))
                problems.push(`${id}: menubar entry ${key} is not yet mapped`)
          }
          if (!Array.isArray(menu.items))
            problems.push(`${id}: dynamic menu items are not yet mapped`)
          else
            for (const item of menu.items)
              for (const key of Object.keys(item))
                if (!MENU_ITEM_KEYS.includes(key))
                  problems.push(`${id}: menu item ${key} is not yet mapped`)
        }
    }
    if (value.$el === 'Slider') {
      for (const key of [
        'min',
        'max',
        'step',
        'largeStep',
        'minStepsBetweenValues',
        'thumbAlignment',
        'thumbCollisionBehavior',
      ])
        if (typeof props[key] === 'object')
          problems.push(`${id}: dynamic slider ${key} is not yet mapped`)
      if (
        props.thumbAlignment !== undefined &&
        props.thumbAlignment !== 'center'
      )
        problems.push(`${id}: inset slider thumbs are not yet mapped`)
      if (
        props.thumbCollisionBehavior !== undefined &&
        !['push', 'none'].includes(props.thumbCollisionBehavior)
      )
        problems.push(`${id}: slider swap collision is not yet mapped`)
      for (const key of ['value', 'defaultValue'])
        if (Array.isArray(props[key]) && !props[key].length)
          problems.push(`${id}: empty slider arrays are not yet mapped`)
    }
    if (value.$el === 'Select') {
      const options = props.options
      if (!Array.isArray(options))
        problems.push(`${id}: dynamic select options are not yet mapped`)
      else if (
        options.some(
          o =>
            typeof o.label !== 'string' ||
            o.options?.some(o => typeof o.label !== 'string')
        )
      )
        problems.push(`${id}: rich select option labels are not yet mapped`)
      if (props.placeholder && typeof props.placeholder !== 'string')
        problems.push(`${id}: rich select placeholders are not yet mapped`)
    }
  })
  return [...new Set(problems)]
}

/** A story keeps React's preview/examples split and its shared scene addresses. */
export function storyJSON(story) {
  const scene = (id, title, value, note) => ({
    id,
    title,
    ...(note ? { note } : {}),
    ...value,
    gaps: sceneGaps(id, value),
  })
  return JSON.stringify(
    {
      id: story.id,
      name: story.name,
      summary: story.summary,
      preview: scene(`${story.id}/preview`, 'Preview', story.preview),
      examples: story.examples.map((e, i) =>
        scene(`${story.id}/${i}`, e.title, e.scene, e.note)
      ),
    },
    null,
    2
  )
}

const header =
  '// Generated by tools/codegen from the React example. Do not edit.\n'
const moduleName = id => id.replaceAll('-', '_')
export const storyFile = id => `${moduleName(id)}.rs`
export function storyRust(story) {
  return `${header}pub const STORY: &str = ${rustRawString(storyJSON(story))};\n`
}
export function storiesIndexRust(stories) {
  return `${header}
${stories.map(s => `mod ${moduleName(s.id)};`).join('\n')}

pub const SOURCES: &[&str] = &[
${stories.map(s => `    ${moduleName(s.id)}::STORY,`).join('\n')}
];

pub fn all() -> &'static [crate::support::story::Story] {
    static STORIES: std::sync::OnceLock<Vec<crate::support::story::Story>> = std::sync::OnceLock::new();
    STORIES.get_or_init(|| SOURCES.iter().map(|source| serde_json::from_str(source).expect("Generated story")).collect())
}

pub fn story_of(id: &str) -> Option<&'static crate::support::story::Story> {
    all().iter().find(|story| story.id == id)
}

pub fn matching(query: &str) -> Vec<&'static crate::support::story::Story> {
    let needle = query.trim().to_lowercase();
    all().iter().filter(|story| story.name.to_lowercase().contains(&needle) || story.summary.to_lowercase().contains(&needle)).collect()
}
`
}
export function themesRust(groups) {
  return `${header}
#[derive(Clone, Copy, Debug)]
pub struct Family { pub value: &'static str, pub title: &'static str }
#[derive(Clone, Copy, Debug)]
pub struct FamilyGroup { pub title: &'static str, pub families: &'static [Family] }

pub const FAMILY_GROUPS: &[FamilyGroup] = &[
${groups.map(group => `    FamilyGroup { title: ${JSON.stringify(group.title)}, families: &[\n${group.families.map(f => `        Family { value: ${JSON.stringify(f.value)}, title: ${JSON.stringify(f.title)} },`).join('\n')}\n    ] },`).join('\n')}
];
`
}

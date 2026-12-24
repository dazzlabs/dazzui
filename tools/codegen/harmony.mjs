import {
  BASE_SUPPORT,
  checkEnums,
  CHILDREN as C,
  extendSupport,
  gaps,
  hasOnlyKeys,
  isCssLength,
  isFiniteNumber,
  isIntInRange,
  isNonNegNumber,
  isPosNumber,
  SIDES,
  SIZES,
  validateToastStructure,
  validateWindowChrome,
  validIconNode,
  validTabsItems,
  validToastOptions,
  walkScene,
  WINDOW_SUPPORT,
} from './support.mjs'
import { dateFormulaType } from './harmony-dates.mjs'

// Keep this list paired with example/entry/.../lib/SceneNode.ets. A scene
// with any gap is shown as a gap in full; it is never partly rendered.
export const SUPPORT = extendSupport(BASE_SUPPORT, {
  omit: {
    PreferenceThemeSwatches: true,
    Select: ['state', 'tint'],
    Callout: ['size'],
    PreferenceGroup: ['action'],
    PreferenceSection: ['action'],
    PreferenceRow: ['icon', 'tint'],
  },
  add: {
    ...WINDOW_SUPPORT,
    DateRangePicker: ['locale', 'labels'],
    Calendar: ['month', 'defaultMonth', 'onMonthChange', 'locale'],
    ToastProvider: ['limit'],
    SidebarProvider: ['open', 'defaultOpen', 'onOpenChange'],
    Sidebar: ['side'],
    SidebarMenuButton: ['size', 'variant', 'tint', 'disabled'],
    SidebarMenuBadge: ['tint'],
    SidebarTrigger: ['label'],
    ShortcutRecorder: ['placeholder', 'recordingLabel', 'clearLabel', 'tint'],
    Combobox: ['value', 'onValueChange', 'size', 'disabled', 'aria-label'],
    Autocomplete: [
      'value',
      'defaultValue',
      'onValueChange',
      'empty',
      'disabled',
      'aria-label',
    ],
    IconButton: ['disabled', 'onClick'],
    Toggle: ['tint', 'disabled', 'pressed', 'onPressedChange'],
    Avatar: ['tint', 'fallback'],
    Checkbox: ['checked', 'onCheckedChange'],
    Switch: ['checked', 'onCheckedChange'],
    TextField: ['value', 'onValueChange'],
    OtpField: [
      'value',
      'defaultValue',
      'onValueChange',
      'onValueComplete',
      'onValueInvalid',
      'tint',
      'disabled',
      'readOnly',
      'required',
      'autoSubmit',
    ],
    SearchField: ['size', 'disabled'],
    RadioGroup: ['value', 'onValueChange', 'tint', 'disabled'],
    Slider: [
      'value',
      'onValueChange',
      'min',
      'max',
      'step',
      'tint',
      'disabled',
    ],
    Meter: ['min', 'max'],
    Spinner: ['tint'],
    SegmentedControl: ['defaultValue', 'tint'],
    NumberField: ['value', 'onValueChange', 'size', 'disabled'],
    OptionCard: ['tint'],
    Fieldset: ['disabled'],
    EmptyState: [C],
    Step: [C],
    DialogClose: [C],
    Drawer: ['size'],
    DrawerClose: [C],
    PreviewCard: [
      'side',
      'align',
      'delay',
      'closeDelay',
      'open',
      'defaultOpen',
      'onOpenChange',
    ],
    Tooltip: ['delay', 'closeDelay', 'disabled'],
  },
})

const PICKER_LABEL_KEYS = [
  'placeholder',
  'presets',
  'start',
  'end',
  'duration',
  'allDay',
  'cancel',
  'done',
]
const TREE_KEYS = [
  'id',
  'label',
  'text',
  'icon',
  'meta',
  'disabled',
  'children',
]
const MENU_KEYS = [
  'label',
  'disabled',
  'onSelect',
  'icon',
  'shortcut',
  'checked',
]
const PLAIN_LABEL_ELEMENTS = [
  'Badge',
  'Checkbox',
  'KeyCap',
  'Code',
  'Text',
  'SectionLabel',
  'DialogClose',
  'SidebarGroupLabel',
  'SidebarMenuBadge',
  'SidebarMenuButton',
]
const ALLOWED_EXPR_KEYS = [
  '$el',
  '$at',
  '$icon',
  '$do',
  '$state',
  '$eq',
  '$arg',
  '$date',
  '$get',
  '$dateText',
  '$if',
  '$not',
  '$concat',
  '$dateRange',
]

const validDateParts = input =>
  Array.isArray(input) &&
  input.length >= 3 &&
  input.length <= 7 &&
  input.every(Number.isInteger) &&
  Number.isFinite(
    new Date(
      input[0],
      input[1],
      input[2],
      input[3] ?? 0,
      input[4] ?? 0,
      input[5] ?? 0,
      input[6] ?? 0
    ).getTime()
  )

const validRangeFormula = range =>
  Boolean(
    range &&
    hasOnlyKeys(range, ['start', 'end']) &&
    dateFormulaType(range.start) === 'date' &&
    dateFormulaType(range.end) === 'date'
  )

export function sceneGaps(id, scene) {
  const problems = gaps(
    [{ id, preview: scene, examples: [] }],
    SUPPORT,
    'HarmonyOS'
  )
  const resolveState = input =>
    input?.$state ? scene.state?.[input.$state] : input

  walkScene(scene, (value, inToast) => {
    const props = value.props ?? {}
    if (['WindowFrame', 'WindowTitlebar'].includes(value.$el))
      validateWindowChrome(props, id, problems, {
        platformPrefix: 'invalid or dynamic',
        otherPrefix: 'unsupported',
      })
    if (
      Object.hasOwn(value, '$dateRange') &&
      !validRangeFormula(value.$dateRange)
    )
      problems.push(`${id}: invalid date range formula`)
    if (value.$el === 'DateRangePicker') {
      const date = input =>
        Array.isArray(input?.$date) &&
        input.$date.length >= 3 &&
        input.$date.length <= 7 &&
        input.$date.every(Number.isInteger)
      for (const key of ['value', 'defaultValue'])
        if (props[key] !== undefined) {
          const input = resolveState(props[key])
          if (
            input !== null &&
            (!input ||
              !hasOnlyKeys(input, ['start', 'end', 'allDay']) ||
              !date(input.start) ||
              !date(input.end) ||
              typeof input.allDay !== 'boolean')
          )
            problems.push(`${id}: invalid picker ${key}`)
        }
      if (props.today !== undefined && !date(props.today))
        problems.push(`${id}: invalid picker today`)
      checkEnums(
        props,
        { months: [1, 2], size: SIZES, state: ['default', 'error'] },
        key => problems.push(`${id}: invalid or dynamic picker ${key}`)
      )
      if (
        props.weekStartsOn !== undefined &&
        !isIntInRange(props.weekStartsOn, 0, 6)
      )
        problems.push(`${id}: invalid picker week start`)
      if (props.timeStep !== undefined && !isPosNumber(props.timeStep))
        problems.push(`${id}: invalid picker time step`)
      if (props.locale !== undefined && typeof props.locale !== 'string')
        problems.push(`${id}: dynamic picker locale`)
      if (
        props.labels !== undefined &&
        (!props.labels ||
          Object.entries(props.labels).some(
            ([key, label]) =>
              !PICKER_LABEL_KEYS.includes(key) || typeof label !== 'string'
          ))
      )
        problems.push(`${id}: invalid picker labels`)
      if (
        props.presets !== undefined &&
        (!Array.isArray(props.presets) ||
          props.presets.some(
            preset =>
              !preset ||
              !hasOnlyKeys(preset, ['label', 'range']) ||
              typeof preset.label !== 'string' ||
              !validRangeFormula(preset.range?.$dateRange)
          ))
      )
        problems.push(`${id}: unsupported picker presets`)
      if (
        props.durations !== undefined &&
        (!Array.isArray(props.durations) ||
          props.durations.some(
            duration =>
              !duration ||
              !hasOnlyKeys(duration, ['label', 'minutes']) ||
              typeof duration.label !== 'string' ||
              !isFiniteNumber(duration.minutes)
          ))
      )
        problems.push(`${id}: invalid picker durations`)
    }
    for (const [key, valid] of Object.entries({
      $date: validDateParts,
      $get: input =>
        Array.isArray(input) &&
        input.length === 2 &&
        ['start', 'end', 'allDay'].includes(input[1]),
      $dateText: input =>
        Array.isArray(input) &&
        input.length === 2 &&
        ['date', 'datetime'].includes(input[1]),
      $if: input => Array.isArray(input) && input.length === 3,
      $concat: Array.isArray,
    }))
      if (Object.hasOwn(value, key) && !valid(value[key]))
        problems.push(`${id}: invalid expression ${key}`)
    if (value.$el === 'Calendar') {
      const date = input => input == null || validDateParts(input.$date)
      const range = input =>
        input != null &&
        typeof input === 'object' &&
        Object.hasOwn(input, 'start') &&
        Object.hasOwn(input, 'end') &&
        hasOnlyKeys(input, ['start', 'end']) &&
        date(input.start) &&
        date(input.end)
      checkEnums(
        props,
        {
          mode: ['single', 'range'],
          size: ['small', 'medium'],
          months: [1, 2],
        },
        key => problems.push(`${id}: invalid or dynamic calendar ${key}`)
      )
      if (
        props.weekStartsOn !== undefined &&
        !isIntInRange(props.weekStartsOn, 0, 6)
      )
        problems.push(`${id}: invalid or dynamic calendar week start`)
      for (const key of ['today', 'min', 'max', 'month', 'defaultMonth'])
        if (props[key] !== undefined && !date(resolveState(props[key])))
          problems.push(`${id}: invalid calendar date ${key}`)
      for (const key of ['value', 'defaultValue'])
        if (
          props[key] !== undefined &&
          !(props.mode === 'range'
            ? range(resolveState(props[key]))
            : date(resolveState(props[key])))
        )
          problems.push(`${id}: invalid calendar ${key}`)
      if (props.locale !== undefined && typeof props.locale !== 'string')
        problems.push(`${id}: dynamic calendar locale`)
      if (
        props.navigation !== undefined &&
        typeof props.navigation !== 'boolean'
      )
        problems.push(`${id}: dynamic calendar navigation`)
    }
    if (
      value.$el === 'Tabs' &&
      !validTabsItems(resolveState(props.items), { uniqueValues: true })
    )
      problems.push(`${id}: rich or invalid navigation tab items`)
    validateToastStructure(value, inToast, id, problems)
    if (value.$el === 'PreviewCard') {
      checkEnums(
        props,
        { side: SIDES, align: ['start', 'center', 'end'] },
        key => problems.push(`${id}: dynamic or unsupported preview ${key}`)
      )
      for (const key of ['delay', 'closeDelay'])
        if (props[key] !== undefined && !isNonNegNumber(props[key]))
          problems.push(`${id}: dynamic or invalid preview ${key}`)
      if (
        props.width !== undefined &&
        !isPosNumber(props.width) &&
        !isCssLength(props.width, { positive: true })
      )
        problems.push(`${id}: unsupported preview width`)
      if (!['Link', 'Button', 'IconButton'].includes(props.trigger?.$el))
        problems.push(`${id}: unsupported preview trigger`)
    }
    if (value.$el === 'Text') {
      for (const child of value.children ?? []) {
        if (child?.$el !== 'PreviewCard') continue
        const trigger = child.props?.trigger
        if (
          trigger?.$el !== 'Link' ||
          trigger.props?.external ||
          (trigger.children ?? []).some(
            run => run && typeof run === 'object' && run.$el
          )
        )
          problems.push(`${id}: inline previews require a plain link trigger`)
      }
    }
    if (value.$el === 'Sidebar')
      checkEnums(
        props,
        {
          side: ['left', 'right'],
          variant: ['sidebar', 'floating', 'inset'],
          collapsible: ['offcanvas', 'icon', 'none'],
        },
        key => problems.push(`${id}: dynamic or unsupported sidebar ${key}`)
      )
    if (value.$el === 'SidebarMenuButton') {
      checkEnums(
        props,
        {
          size: SIZES,
          variant: [
            'filled',
            'tinted',
            'outlined',
            'recessed',
            'normal',
            'plain',
          ],
        },
        key =>
          problems.push(`${id}: dynamic or unsupported sidebar button ${key}`)
      )
      if (props.icon !== undefined && !validIconNode(props.icon))
        problems.push(
          `${id}: rich or dynamic sidebar glyphs are not mapped on HarmonyOS`
        )
      if (props.tooltip !== undefined && typeof props.tooltip !== 'string')
        problems.push(
          `${id}: rich or dynamic sidebar tooltips are not mapped on HarmonyOS`
        )
    }
    if (
      value.$el === 'SidebarMenuItem' &&
      ((value.children ?? []).filter(
        child => child?.$el === 'SidebarMenuButton'
      ).length !== 1 ||
        (value.children ?? []).some(
          child =>
            !['SidebarMenuButton', 'SidebarMenuBadge'].includes(child?.$el)
        ))
    )
      problems.push(`${id}: unsupported sidebar menu composition`)
    if (value.$el === 'Tree') {
      const badge = node =>
        node?.$el === 'Badge' &&
        Object.values(node.props ?? {}).every(
          prop => typeof prop === 'string'
        ) &&
        (node.children ?? []).every(child =>
          ['string', 'number'].includes(typeof child)
        )
      const valid = items =>
        Array.isArray(items) &&
        items.every(
          item =>
            item &&
            typeof item.id === 'string' &&
            typeof item.label === 'string' &&
            hasOnlyKeys(item, TREE_KEYS) &&
            (item.text === undefined || typeof item.text === 'string') &&
            (item.disabled === undefined ||
              typeof item.disabled === 'boolean') &&
            (item.icon === undefined || validIconNode(item.icon)) &&
            (item.meta === undefined ||
              typeof item.meta === 'string' ||
              typeof item.meta === 'number' ||
              badge(item.meta)) &&
            (item.children === undefined || valid(item.children))
        )
      if (!valid(props.items))
        problems.push(
          `${id}: rich or dynamic tree items are not mapped on HarmonyOS`
        )
    }
    if (value.$el === 'Drawer') {
      if (props.footer?.$state || props.footer?.$eq)
        problems.push(
          `${id}: dynamic drawer footer presence is not mapped on HarmonyOS`
        )
      if (
        props.trigger !== undefined &&
        !['Button', 'IconButton', 'Toggle', 'Link'].includes(props.trigger?.$el)
      )
        problems.push(`${id}: unsupported drawer trigger control`)
      if (props.side !== undefined && !SIDES.includes(props.side))
        problems.push(`${id}: unsupported drawer edge`)
      for (const key of ['title', 'description'])
        if (props[key] !== undefined && typeof props[key] !== 'string')
          problems.push(
            `${id}: rich or dynamic drawer ${key} is not mapped on HarmonyOS`
          )
      if (
        props.size !== undefined &&
        !isNonNegNumber(props.size) &&
        !isCssLength(props.size, { percent: true })
      )
        problems.push(`${id}: unsupported drawer size`)
    }
    if (
      value.$el === 'DrawerClose' &&
      props.render !== undefined &&
      !['Button', 'IconButton', 'Toggle', 'Link'].includes(props.render?.$el)
    )
      problems.push(`${id}: unsupported drawer close control`)
    if (
      value.$el === 'DrawerClose' &&
      props.render === undefined &&
      value.children?.some(child => child?.$el || child?.$icon)
    )
      problems.push(
        `${id}: rich drawer close labels require a mapped render control`
      )
    if (value.$el === 'Slider') {
      if (props.size !== undefined && !SIZES.includes(props.size))
        problems.push(`${id}: dynamic or unsupported slider size`)
      for (const key of ['value', 'defaultValue']) {
        const entry = props[key]
        if (
          entry !== undefined &&
          !entry?.$state &&
          !isFiniteNumber(entry) &&
          !(
            Array.isArray(entry) &&
            entry.length >= 2 &&
            entry.every(isFiniteNumber)
          )
        )
          problems.push(
            `${id}: slider ${key} requires a number or at least two numeric endpoints`
          )
      }
      const min = props.min ?? 0
      const max = props.max ?? 100
      const step = props.step ?? 1
      if (
        ![min, max, step].every(isFiniteNumber) ||
        min >= max ||
        step <= 0 ||
        step > max - min
      )
        problems.push(`${id}: dynamic or invalid slider bounds or step`)
    }
    if (
      ['Select', 'Combobox', 'RadioGroup', 'SegmentedControl'].includes(
        value.$el
      )
    ) {
      const valid = (options, groups = true) =>
        Array.isArray(options) &&
        options.every(
          o =>
            o &&
            typeof o.label === 'string' &&
            (o.options
              ? groups &&
                ['Select', 'Combobox'].includes(value.$el) &&
                valid(o.options, false)
              : typeof o.value === 'string' &&
                (!o.icon ||
                  (value.$el === 'SegmentedControl' &&
                    typeof o.icon.$icon === 'string')))
        )
      if (!valid(props.options ?? props.items))
        problems.push(
          `${id}: rich or dynamic options are not yet mapped on HarmonyOS`
        )
    }
    if (['Combobox', 'Autocomplete'].includes(value.$el)) {
      for (const key of ['empty', 'placeholder'])
        if (props[key] !== undefined && typeof props[key] !== 'string')
          problems.push(
            `${id}: rich or dynamic ${key} content is not mapped on HarmonyOS`
          )
    }
    if (
      value.$el === 'Autocomplete' &&
      (!Array.isArray(props.items) ||
        props.items.some(item => typeof item !== 'string'))
    )
      problems.push(
        `${id}: rich or dynamic suggestions are not mapped on HarmonyOS`
      )
    if (
      value.$el === 'Select' &&
      props.placeholder &&
      typeof props.placeholder !== 'string'
    )
      problems.push(
        `${id}: rich select placeholders are not yet mapped on HarmonyOS`
      )
    if (
      value.$el === 'TextField' &&
      props.type &&
      !['text', 'password', 'email', 'number', 'tel', 'url'].includes(
        props.type
      )
    )
      problems.push(
        `${id}: input type ${props.type} is not mapped on HarmonyOS`
      )
    if (
      ['Button', 'IconButton', 'Toggle'].includes(value.$el) &&
      value.children?.some(
        child =>
          typeof child === 'object' &&
          child.$el &&
          !['Icon', 'Spinner'].includes(child.$el)
      )
    )
      problems.push(
        `${id}: composite button labels are not yet mapped on HarmonyOS`
      )
    if (
      ['Menu', 'ContextMenu'].includes(value.$el) &&
      (!Array.isArray(props.items) ||
        props.items.some(
          item =>
            !hasOnlyKeys(item, MENU_KEYS) || typeof item.label !== 'string'
        ))
    )
      problems.push(`${id}: rich menu items are not yet mapped on HarmonyOS`)
    for (const action of value.$do ?? []) {
      if (
        typeof action.remove === 'string' &&
        typeof action.key === 'string' &&
        Object.hasOwn(action, 'match') &&
        hasOnlyKeys(action, ['remove', 'key', 'match'])
      )
        continue
      if (Object.hasOwn(action, 'set') && hasOnlyKeys(action, ['set', 'to']))
        continue
      if (Object.keys(action).length !== 1 || !Object.hasOwn(action, 'toast'))
        problems.push(`${id}: unsupported scene action`)
      else if (!inToast)
        problems.push(`${id}: toast action requires a ToastProvider`)
      else if (!validToastOptions(action.toast))
        problems.push(
          `${id}: rich or invalid toast options are not mapped on HarmonyOS`
        )
    }
    if (
      PLAIN_LABEL_ELEMENTS.includes(value.$el) &&
      value.children?.some(
        child =>
          typeof child === 'object' &&
          child.$el &&
          !(
            value.$el === 'Text' &&
            (['Code', 'Link', 'PreviewCard'].includes(child.$el) ||
              (child.$el === 'Icon' &&
                value.children.every(
                  run =>
                    run?.$el === 'Icon' ||
                    (typeof run === 'string' && !run.trim())
                )))
          )
      )
    )
      problems.push(`${id}: rich labels are not yet mapped on HarmonyOS`)
    for (const key of Object.keys(value))
      if (key.startsWith('$') && !ALLOWED_EXPR_KEYS.includes(key))
        problems.push(`${id}: expression ${key} is not mapped on HarmonyOS`)
  })
  return [...new Set(problems)]
}

/** A typed wire format: the ArkTS interpreter needs neither any nor reflection. */
export function value(input) {
  if (input == null) return { kind: 'null' }
  if (typeof input === 'string') return { kind: 'string', text: input }
  if (typeof input === 'number') return { kind: 'number', number: input }
  if (typeof input === 'boolean') return { kind: 'boolean', boolean: input }
  if (Array.isArray(input)) return { kind: 'array', items: input.map(value) }
  if (input.$el)
    return {
      kind: 'element',
      name: input.$el,
      address: input.$at ?? -1,
      fields: Object.fromEntries(
        Object.entries(input.props ?? {}).map(([key, v]) => [key, value(v)])
      ),
      items: (input.children ?? []).map(value),
    }
  if (input.$icon) return { kind: 'icon', text: input.$icon }
  if (input.$state) return { kind: 'state', text: input.$state }
  if (input.$arg !== undefined) return { kind: 'argument', number: input.$arg }
  if (input.$eq) return { kind: 'eq', items: input.$eq.map(value) }
  if (input.$date) return { kind: 'date', items: input.$date.map(value) }
  if (input.$dateRange)
    return {
      kind: 'dateRange',
      fields: {
        start: value(input.$dateRange.start),
        end: value(input.$dateRange.end),
      },
    }
  if (input.$get) return { kind: 'get', items: input.$get.map(value) }
  if (input.$dateText)
    return { kind: 'dateText', items: input.$dateText.map(value) }
  if (input.$if) return { kind: 'if', items: input.$if.map(value) }
  if (input.$not) return { kind: 'not', items: [value(input.$not)] }
  if (input.$concat) return { kind: 'concat', items: input.$concat.map(value) }
  if (input.$do) return { kind: 'actions', items: input.$do.map(value) }
  return {
    kind: 'object',
    fields: Object.fromEntries(
      Object.entries(input).map(([key, v]) => [key, value(v)])
    ),
  }
}

export function storiesData(stories) {
  const scene = (id, title, scene, note = '') => ({
    id,
    title,
    note,
    content: value(scene.content),
    initial: Object.fromEntries(
      Object.entries(scene.state ?? {}).map(([key, v]) => [key, value(v)])
    ),
    gaps: sceneGaps(id, scene),
  })
  return stories.map(story => ({
    id: story.id,
    name: story.name,
    summary: story.summary,
    preview: scene(`${story.id}/preview`, 'Preview', story.preview),
    examples: story.examples.map((example, i) =>
      scene(`${story.id}/${i}`, example.title, example.scene, example.note)
    ),
  }))
}

const header =
  '// Generated by tools/codegen from the React example. Do not edit.\n'
export function storiesETS(stories) {
  return `${header}import { Story } from '../lib/SceneTypes'\n\nexport const STORIES: Story[] = JSON.parse(${JSON.stringify(JSON.stringify(storiesData(stories)))}) as Story[]\n`
}
export function themesETS(groups) {
  return `${header}import { ThemeGroup } from '../lib/SceneTypes'\n\nexport const THEME_GROUPS: ThemeGroup[] = ${JSON.stringify(groups, null, 2)}\n`
}

export function coverageJSON(stories) {
  const scenes = storiesData(stories).flatMap(story => [
    story.preview,
    ...story.examples,
  ])
  return (
    JSON.stringify(
      {
        platform: 'harmony',
        total: scenes.length,
        mapped: scenes.filter(scene => scene.gaps.length === 0).length,
        gaps: Object.fromEntries(
          scenes
            .filter(scene => scene.gaps.length)
            .map(scene => [scene.id, scene.gaps])
        ),
      },
      null,
      2
    ) + '\n'
  )
}

/** The key a support list uses for a component that takes children. */
export const CHILDREN = '#children'

export const TINTS = [
  'primary',
  'neutral',
  'info',
  'success',
  'warning',
  'danger',
]
export const SIZES = ['small', 'medium', 'large']
export const SIDES = ['top', 'bottom', 'left', 'right']
export const WINDOW_PLATFORMS = [
  'macos',
  'macos15',
  'windows',
  'gnome',
  'ubuntu',
  'kde',
  'omarchy',
]
const WINDOW_SIZE_KEYS = [
  'width',
  'height',
  'minWidth',
  'maxWidth',
  'minHeight',
  'maxHeight',
]
const TABS_ITEM_KEYS = [
  'value',
  'label',
  'icon',
  'count',
  'status',
  'busy',
  'detail',
  'closable',
  'title',
  'disabled',
]
const TOAST_OPTION_KEYS = [
  'id',
  'title',
  'tint',
  'icon',
  'action',
  'dismissable',
  'dismissLabel',
  'timeout',
  'priority',
  'onClose',
]

const C = CHILDREN
const tint = 'tint'
const size = 'size'
const label = 'aria-label'

/**
 * Canonical portable component/prop support table. Every desktop platform
 * extends or narrows this single source of truth via `extendSupport`.
 */
export const BASE_SUPPORT = {
  // The stage.
  Row: ['gap', 'width', 'align', 'justify', C],
  Col: ['gap', 'width', 'align', C],
  Frame: ['width', 'height', C],
  Text: ['tone', 'strong', tint, C],

  Accordion: ['defaultValue', 'multiple', 'divided', C],
  AccordionItem: ['value', 'title', C],
  ActionBar: ['align', C],
  Autocomplete: ['items', 'placeholder', size],
  Avatar: ['name', size, 'shape'],
  AvatarGroup: ['max', size, C],
  Badge: ['variant', tint, size, C],
  Button: [
    'variant',
    tint,
    size,
    'shortcut',
    'disabled',
    'type',
    'fullWidth',
    'onClick',
    C,
  ],
  Calendar: [
    'mode',
    'value',
    'defaultValue',
    'onValueChange',
    size,
    'months',
    'min',
    'max',
    'weekStartsOn',
    'today',
    'navigation',
    tint,
    label,
  ],
  Callout: [tint, size, 'title', 'action', C],
  Card: ['variant', size, C],
  Checkbox: [
    'defaultChecked',
    'indeterminate',
    'disabled',
    'note',
    tint,
    size,
    C,
  ],
  Code: [C],
  CodeBlock: ['code', 'title', 'language', 'lineNumbers', 'copyable'],
  Collapsible: ['title', 'defaultOpen', 'meta', C],
  Combobox: ['options', 'defaultValue', 'placeholder', 'empty', 'clearable'],
  ContextMenu: ['items', C],
  DateRangePicker: [
    'value',
    'defaultValue',
    'onValueChange',
    'presets',
    'durations',
    'timeStep',
    'months',
    'weekStartsOn',
    'today',
    size,
    'state',
    tint,
    'disabled',
    label,
  ],
  Dialog: ['width', 'tone', 'trigger', C],
  DialogBody: [C],
  DialogClose: ['render'],
  DialogFooter: [C],
  DialogHeader: ['title', 'subtitle'],
  Divider: ['tone', 'orientation'],
  Drawer: ['side', 'title', 'description', 'trigger', 'footer', C],
  DrawerClose: ['render'],
  EmptyState: ['title', 'action'],
  Fieldset: ['legend', C],
  Form: ['onSubmit', C],
  FormField: ['label', 'hint', 'state', C],
  Icon: ['icon', size],
  IconButton: ['label', 'variant', tint, size, C],
  KeyCap: ['variant', size, C],
  Link: ['href', 'external', 'underline', tint, C],
  Menu: ['trigger', 'items'],
  Menubar: ['menus'],
  Meter: ['value', 'label', 'showValue', size, tint, label],
  NumberField: ['defaultValue', 'unit', 'min', 'max', 'step', label],
  OptionCard: ['title', 'description', 'selected', 'onClick', 'disabled'],
  OtpField: ['length', 'groupAfter', size, 'state', label],
  PillTabs: ['items', 'defaultValue', label],
  Popover: ['trigger', 'title', 'description', 'width', 'side', C],
  PopoverClose: ['render'],
  PreferenceGroup: ['title', 'description', 'action', C],
  PreferenceRow: ['title', 'subtitle', 'icon', tint, 'onOpen', C],
  PreferenceSection: ['label', 'footer', 'action', C],
  PreferenceThemeSwatches: [
    'options',
    'value',
    'defaultValue',
    'onValueChange',
    label,
  ],
  Preferences: [C],
  PreviewCard: ['trigger', 'width', C],
  Progress: ['value', size, tint, 'gradient', label],
  RadioGroup: ['options', 'defaultValue', size, label],
  SearchField: ['value', 'onValueChange', 'placeholder', label],
  SectionLabel: ['faint', tint, C],
  SegmentedControl: [
    'items',
    'value',
    'onValueChange',
    size,
    'iconOnly',
    'activeStyle',
    label,
  ],
  Select: [
    'options',
    'value',
    'defaultValue',
    'onValueChange',
    'placeholder',
    'state',
    'tint',
    size,
    'disabled',
    label,
  ],
  ShortcutRecorder: [
    'value',
    'onValueChange',
    'onClear',
    'state',
    'disabled',
    label,
  ],
  Sidebar: ['variant', 'collapsible', C],
  SidebarContent: [C],
  SidebarGroup: [C],
  SidebarGroupContent: [C],
  SidebarGroupLabel: [C],
  SidebarHeader: [C],
  SidebarInset: [C],
  SidebarMenu: [C],
  SidebarMenuBadge: [C],
  SidebarMenuButton: ['icon', 'tooltip', 'active', 'onClick', C],
  SidebarMenuItem: [C],
  SidebarProvider: [C],
  SidebarTrigger: [],
  Skeleton: ['shape', 'width', 'height'],
  SkeletonText: ['lines'],
  Slider: ['defaultValue', size, 'showValue', label],
  Spinner: [size, 'onAccent'],
  Splitter: ['orientation', C],
  SplitterPanel: ['defaultSize', 'minSize', 'maxSize', C],
  Step: ['status', 'label', 'meta'],
  StepList: [C],
  Switch: ['defaultChecked', size, tint, 'disabled', label],
  Table: [C],
  TableCell: ['head', 'align', C],
  TableHead: [C],
  TableRow: [C],
  Tag: ['selected', 'onSelectedChange', 'onRemove', tint, C],
  TextField: [
    'defaultValue',
    'placeholder',
    'type',
    'required',
    'state',
    'readOnly',
    'mono',
    size,
    'disabled',
    'multiline',
    'rows',
    label,
  ],
  ToastProvider: [C],
  ToastViewport: ['placement'],
  Toggle: ['label', size, 'defaultPressed', 'variant', C],
  ToggleGroup: ['items', 'value', 'onValueChange', 'multiple', size, label],
  Tooltip: ['label', 'side', C],
  Tree: [
    'items',
    size,
    'defaultExpanded',
    'expanded',
    'onExpandedChange',
    'selected',
    'onSelectedChange',
    tint,
    label,
  ],
}

/** Shared native-shell window and tab extensions used by GPUI and HarmonyOS. */
export const WINDOW_SUPPORT = {
  WindowFrame: [
    C,
    'title',
    'subtitle',
    'platform',
    'titleHidden',
    'titlebar',
    'fullSizeContent',
    'controls',
    'inactive',
    ...WINDOW_SIZE_KEYS,
    'onClose',
    'onMinimize',
    'onMaximize',
  ],
  WindowTitlebar: [
    'title',
    'subtitle',
    'titleHidden',
    'controls',
    'leading',
    'toolbar',
    'trailing',
    'accessory',
    'onClose',
    'onMinimize',
    'onMaximize',
  ],
  WindowBody: [C],
  WindowMain: [C],
  WindowContent: [C],
  WindowFooter: [C],
  WindowPane: [C],
  ChromeBar: [
    C,
    'width',
    'height',
    'padding',
    'background',
    'borderWidth',
    'borderColor',
  ],
  Tabs: ['items', 'value', 'onValueChange', 'onClose', 'trailing', label],
}

/**
 * Derive a platform's `SUPPORT` table from a base table with explicit
 * additions, replacements, and omissions — avoiding hundreds of duplicated lines.
 */
export function extendSupport(
  base,
  { add = {}, replace = {}, omit = {} } = {}
) {
  const out = structuredClone(base)
  for (const [name, dropped] of Object.entries(omit)) {
    if (dropped === true) delete out[name]
    else if (out[name])
      out[name] = out[name].filter(prop => !dropped.includes(prop))
  }
  for (const [name, props] of Object.entries(replace)) out[name] = [...props]
  for (const [name, props] of Object.entries(add)) {
    const existing = out[name] ?? []
    out[name] = [...new Set([...existing, ...props])]
  }
  return out
}

/**
 * Every component and prop the stories set that a platform's list does not
 * name — each one something that platform would silently leave out.
 */
export function gaps(stories, support, platform) {
  const found = new Set()
  const visit = (value, where) => {
    if (Array.isArray(value)) return value.forEach(item => visit(item, where))
    if (!value || typeof value !== 'object') return
    if ('$el' in value) {
      const known = support[value.$el]
      if (!known)
        found.add(`${where}: <${value.$el}> is not drawn by ${platform}`)
      else {
        for (const prop of Object.keys(value.props ?? {}))
          if (!known.includes(prop))
            found.add(
              `${where}: <${value.$el} ${prop}> is not drawn by ${platform}`
            )
        if (value.children && !known.includes(CHILDREN))
          found.add(`${where}: <${value.$el}> takes no children on ${platform}`)
      }
    }
    for (const item of Object.values(value)) visit(item, where)
  }
  for (const story of stories) {
    visit(story.preview, `${story.id} preview`)
    for (const example of story.examples)
      visit(example.scene, `${story.id} / ${example.title}`)
  }
  return [...found]
}

/* Shared AST & schema validators ----------------------------------------- */

export const isFiniteNumber = value =>
  typeof value === 'number' && Number.isFinite(value)
export const isNonNegNumber = value => isFiniteNumber(value) && value >= 0
export const isPosNumber = value => isFiniteNumber(value) && value > 0
export const isIntInRange = (value, min, max) =>
  Number.isInteger(value) && value >= min && value <= max
export const isCssLength = (
  value,
  { percent = false, positive = false } = {}
) =>
  typeof value === 'string' &&
  (percent
    ? /^\d+(?:\.\d+)?(?:px|rem|%)$/
    : /^(?:\d+(?:\.\d*)?|\.\d+)(?:px|rem)$/
  ).test(value) &&
  (!positive || parseFloat(value) > 0)
export const hasOnlyKeys = (obj, allowed) =>
  Object.keys(obj).every(key => allowed.includes(key))
export const validIconNode = node =>
  node?.$el === 'Icon' &&
  typeof node.props?.icon?.$icon === 'string' &&
  (node.props.size === undefined || isFiniteNumber(node.props.size))

export function checkEnums(props, table, onInvalid) {
  for (const [key, choices] of Object.entries(table))
    if (props[key] !== undefined && !choices.includes(props[key]))
      onInvalid(key)
}

/** Walk a compiled scene AST, tracking whether the node sits inside a ToastProvider. */
export function walkScene(root, visit, toastScope = false) {
  if (Array.isArray(root)) {
    for (const item of root) walkScene(item, visit, toastScope)
    return
  }
  if (!root || typeof root !== 'object') return
  const inToast = toastScope || root.$el === 'ToastProvider'
  visit(root, inToast)
  for (const child of Object.values(root)) walkScene(child, visit, inToast)
}

/** Canonical declarative Toast options validator shared across native ports. */
export function validToastOptions(options, { allowConcat = false } = {}) {
  if (!options || typeof options !== 'object' || Array.isArray(options))
    return false
  const scalar = item =>
    typeof item === 'string' ||
    typeof item === 'number' ||
    typeof item?.$state === 'string' ||
    (allowConcat && Array.isArray(item?.$concat))
  const text = item =>
    allowConcat
      ? scalar(item)
      : typeof item === 'string' || typeof item?.$state === 'string'
  return (
    scalar(options.title) &&
    hasOnlyKeys(options, TOAST_OPTION_KEYS) &&
    (options.id === undefined || text(options.id)) &&
    (options.tint === undefined || TINTS.includes(options.tint)) &&
    (options.icon === undefined || typeof options.icon?.$icon === 'string') &&
    (options.dismissable === undefined ||
      typeof options.dismissable === 'boolean') &&
    (options.dismissLabel === undefined || text(options.dismissLabel)) &&
    (options.timeout === undefined || isNonNegNumber(options.timeout)) &&
    (options.priority === undefined ||
      ['low', 'high'].includes(options.priority)) &&
    (options.onClose === undefined || Array.isArray(options.onClose?.$do)) &&
    (options.action === undefined ||
      (scalar(options.action?.label) &&
        Array.isArray(options.action?.onClick?.$do) &&
        hasOnlyKeys(options.action, ['label', 'onClick'])))
  )
}

/** Validate `ToastProvider` and `ToastViewport` structure and placement. */
export function validateToastStructure(
  value,
  inToast,
  id,
  problems,
  { strictChildren = false } = {}
) {
  const props = value.props ?? {}
  if (value.$el === 'ToastProvider') {
    if (
      props.limit !== undefined &&
      (!Number.isInteger(props.limit) || props.limit < 0)
    )
      problems.push(`${id}: invalid or dynamic toast limit`)
    if (strictChildren) {
      if (
        !Array.isArray(value.children) ||
        value.children.filter(n => n.$el === 'ToastViewport').length !== 1
      )
        problems.push(`${id}: a toast provider needs one direct viewport`)
      if (
        Array.isArray(value.children) &&
        value.children.filter(n => n.$el !== 'ToastViewport').length !== 1
      )
        problems.push(
          `${id}: toast provider siblings need an authored Row or Col`
        )
    }
  }
  if (value.$el === 'ToastViewport') {
    if (!inToast) problems.push(`${id}: ToastViewport requires a ToastProvider`)
    if (
      props.placement !== undefined &&
      !['top', 'bottom'].includes(props.placement)
    )
      problems.push(`${id}: invalid or dynamic toast placement`)
  }
}

/** Validate `WindowFrame` / `WindowTitlebar` chrome props shared by GPUI and HarmonyOS. */
export function validateWindowChrome(
  props,
  where,
  problems,
  { platformPrefix = 'unsupported', otherPrefix = 'unsupported' } = {}
) {
  if (
    props.platform !== undefined &&
    !WINDOW_PLATFORMS.includes(props.platform)
  )
    problems.push(`${where}: ${platformPrefix} window platform`)
  if (
    props.controls !== undefined &&
    props.controls !== false &&
    (!props.controls ||
      typeof props.controls !== 'object' ||
      Array.isArray(props.controls) ||
      Object.entries(props.controls).some(
        ([key, state]) =>
          !['close', 'minimize', 'maximize'].includes(key) ||
          ![true, false, 'enabled', 'disabled', 'hidden'].includes(state)
      ))
  )
    problems.push(`${where}: ${otherPrefix} window controls`)
  if (
    props.titlebar !== undefined &&
    props.titlebar !== false &&
    (!props.titlebar ||
      typeof props.titlebar !== 'object' ||
      Array.isArray(props.titlebar) ||
      Object.keys(props.titlebar).some(
        key => !['leading', 'toolbar', 'trailing', 'accessory'].includes(key)
      ))
  )
    problems.push(`${where}: ${otherPrefix} window titlebar`)
  for (const key of WINDOW_SIZE_KEYS)
    if (
      props[key] !== undefined &&
      !isNonNegNumber(props[key]) &&
      !isCssLength(props[key], { percent: true })
    )
      problems.push(`${where}: ${otherPrefix} window ${key}`)
}

/** Validate `Tabs` item arrays shared by GPUI and HarmonyOS. */
export function validTabsItems(items, { uniqueValues = false } = {}) {
  return (
    Array.isArray(items) &&
    items.every(
      item =>
        item &&
        typeof item.value === 'string' &&
        typeof item.label === 'string' &&
        hasOnlyKeys(item, TABS_ITEM_KEYS) &&
        (item.icon === undefined || typeof item.icon?.$icon === 'string') &&
        (item.count === undefined || isFiniteNumber(item.count)) &&
        ['busy', 'closable', 'disabled'].every(
          key => item[key] === undefined || typeof item[key] === 'boolean'
        ) &&
        ['detail', 'title'].every(
          key => item[key] === undefined || typeof item[key] === 'string'
        ) &&
        (item.status === undefined ||
          ['neutral', 'primary', 'success', 'warning', 'danger'].includes(
            item.status
          ))
    ) &&
    (!uniqueValues ||
      new Set(items.map(item => item.value)).size === items.length)
  )
}

/** Collect every Fluent glyph name (`$icon`) referenced anywhere in a story tree. */
export function collectGlyphNames(stories, initial = []) {
  const names = new Set(initial)
  const visit = value => {
    if (Array.isArray(value)) return value.forEach(visit)
    if (!value || typeof value !== 'object') return
    if (typeof value.$icon === 'string') names.add(value.$icon)
    Object.values(value).forEach(visit)
  }
  visit(stories)
  return names
}

/** Fence arbitrary text as a Rust raw string literal. */
export function rustRawString(text) {
  let hashes = '#'
  while (text.includes(`"${hashes}`)) hashes += '#'
  return `r${hashes}"${text}"${hashes}`
}

import {
  Avatar,
  AvatarGroup,
  Badge,
  Button,
  Callout,
  Checkbox,
  CheckboxGroup,
  Code,
  CodeBlock,
  Dialog,
  DialogBody,
  DialogClose,
  DialogFooter,
  DialogHeader,
  Icon,
  IconButton,
  KeyCap,
  Meter,
  NumberField,
  PillTabs,
  Popover,
  Progress,
  RadioGroup,
  SearchField,
  SegmentedControl,
  Select,
  Skeleton,
  SkeletonText,
  Slider,
  Spinner,
  Step,
  StepList,
  Switch,
  Tabs,
  Tag,
  TextField,
  ToggleGroup,
  Tooltip,
  TooltipProvider,
} from '@dazzlabs/dazzui'
import {
  CheckmarkCircle16Regular,
  Color16Regular,
  Info16Regular,
  Settings16Regular,
  Sparkle16Regular,
  TextBold16Regular,
  TextItalic16Regular,
  TextUnderline16Regular,
  Warning16Regular,
} from '@fluentui/react-icons'
import { useState } from 'react'
import { getMessages, type Locale } from '@/lib/i18n'
import { SectionCard } from './section-card'

type Category =
  | 'all'
  | 'actions'
  | 'inputs'
  | 'selection'
  | 'navigation'
  | 'feedback'
  | 'data'

export function ComponentGallery({ locale }: { locale: Locale }) {
  const copy = getMessages(locale).componentsPage
  const isZh = locale === 'zh'
  const [category, setCategory] = useState<Category>('all')

  // Interactive specimen state
  const [formatFlags, setFormatFlags] = useState<string[]>(['bold'])
  const [searchQuery, setSearchQuery] = useState('')
  const [tokenCount, setTokenCount] = useState<number | null>(12)
  const [sliderVal, setSliderVal] = useState(64)
  const [switchOn, setSwitchOn] = useState(true)
  const [selectedTargets, setSelectedTargets] = useState<string[]>([
    'react',
    'flutter',
  ])
  const [density, setDensity] = useState('comfortable')
  const [segment, setSegment] = useState<'tokens' | 'stories' | 'conformance'>(
    'tokens'
  )
  const [activeTab, setActiveTab] = useState<'overview' | 'css' | 'swift'>(
    'overview'
  )
  const [tags, setTags] = useState(['React', 'Flutter', 'SwiftUI', 'GPUI'])
  const [selectedTag, setSelectedTag] = useState(true)

  const show = (section: Exclude<Category, 'all'>) =>
    category === 'all' || category === section

  return (
    <TooltipProvider>
      <div className="space-y-8">
        {/* Category filter bar */}
        <div className="flex flex-wrap items-center justify-between gap-3 border-b pb-5">
          <PillTabs<Category>
            value={category}
            onValueChange={setCategory}
            items={[
              { value: 'all', label: copy.filterAll },
              { value: 'actions', label: copy.categories.actions },
              { value: 'inputs', label: copy.categories.inputs },
              { value: 'selection', label: copy.categories.selection },
              { value: 'navigation', label: copy.categories.navigation },
              { value: 'feedback', label: copy.categories.feedback },
              { value: 'data', label: copy.categories.data },
            ]}
          />
        </div>

        <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
          {/* 1. Buttons & Toggles */}
          {show('actions') && (
            <SectionCard
              variant="outlined"
              title={isZh ? '按钮与工具栏切换' : 'Buttons & Toggles'}
              description={
                isZh
                  ? '五种变体（filled / tinted / outlined / recessed / plain）与六种语义色阶。'
                  : 'Five surface recipes (filled, tinted, outlined, recessed, plain) across six semantic tints.'
              }
              className="p-6"
            >
              <div className="flex flex-col gap-4 pt-2">
                <div className="flex flex-wrap items-center gap-2">
                  <Button variant="filled">Filled</Button>
                  <Button variant="tinted">Tinted</Button>
                  <Button variant="outlined">Outlined</Button>
                  <Button variant="recessed">Recessed</Button>
                  <Button variant="plain">Plain</Button>
                </div>
                <div className="flex flex-wrap items-center gap-2">
                  <Button variant="filled" tint="success" size="small">
                    Success
                  </Button>
                  <Button variant="filled" tint="warning" size="small">
                    Warning
                  </Button>
                  <Button variant="filled" tint="danger" size="small">
                    Danger
                  </Button>
                  <Button variant="tinted" tint="info" size="small">
                    Info
                  </Button>
                  <Button variant="outlined" tint="neutral" size="small">
                    Neutral
                  </Button>
                </div>
                <div className="flex flex-wrap items-center gap-3 border-t pt-3">
                  <ToggleGroup
                    value={formatFlags}
                    onValueChange={setFormatFlags}
                    items={[
                      {
                        value: 'bold',
                        label: <Icon icon={TextBold16Regular} />,
                        hint: 'Bold',
                      },
                      {
                        value: 'italic',
                        label: <Icon icon={TextItalic16Regular} />,
                        hint: 'Italic',
                      },
                      {
                        value: 'underline',
                        label: <Icon icon={TextUnderline16Regular} />,
                        hint: 'Underline',
                      },
                    ]}
                  />
                  <Tooltip label={isZh ? '主题调色盘' : 'Theme palette'}>
                    <IconButton label="Palette">
                      <Icon icon={Color16Regular} />
                    </IconButton>
                  </Tooltip>
                  <Tooltip label={isZh ? '偏好设置' : 'Preferences'}>
                    <IconButton label="Settings">
                      <Icon icon={Settings16Regular} />
                    </IconButton>
                  </Tooltip>
                </div>
              </div>
            </SectionCard>
          )}

          {/* 2. Inputs & Fields */}
          {show('inputs') && (
            <SectionCard
              variant="outlined"
              title={isZh ? '输入控件与滑块' : 'Inputs, Select & Sliders'}
              description={
                isZh
                  ? '基于 Base UI 的焦点管理、键盘步进与数值约束。'
                  : 'Base UI focus management, keyboard stepping, and accessible dropdown positioning.'
              }
              className="p-6"
            >
              <div className="flex flex-col gap-3.5 pt-2">
                <SearchField
                  value={searchQuery}
                  onValueChange={setSearchQuery}
                  placeholder={
                    isZh ? '搜索 Token 或组件…' : 'Search tokens or components…'
                  }
                  shortcut="⌘K"
                />
                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                  <TextField
                    defaultValue="@dazzlabs/dazzui"
                    aria-label="Package name"
                  />
                  <NumberField
                    value={tokenCount}
                    onValueChange={setTokenCount}
                    min={1}
                    max={72}
                    unit="themes"
                    aria-label="Theme count"
                  />
                </div>
                <Select
                  defaultValue="react"
                  aria-label="Target toolkit"
                  options={[
                    { value: 'react', label: 'React (@dazzlabs/dazzui)' },
                    { value: 'flutter', label: 'Flutter (dazzui)' },
                    { value: 'swiftui', label: 'SwiftUI (DazzUI)' },
                    { value: 'winui3', label: 'WinUI 3 (DazzUI)' },
                    { value: 'gpui', label: 'GPUI (dazzui)' },
                  ]}
                />
                <div className="flex items-center gap-4 pt-1">
                  <Switch
                    checked={switchOn}
                    onCheckedChange={setSwitchOn}
                    aria-label="Live contrast check"
                  />
                  <div className="flex-1">
                    <Slider
                      value={sliderVal}
                      onValueChange={value =>
                        setSliderVal(Array.isArray(value) ? value[0] : value)
                      }
                      aria-label="Contrast threshold"
                    />
                  </div>
                  <span className="type-numeric w-9 text-right text-xs text-fg-secondary">
                    {sliderVal}%
                  </span>
                </div>
              </div>
            </SectionCard>
          )}

          {/* 3. Selection & Choices */}
          {show('selection') && (
            <SectionCard
              variant="outlined"
              title={isZh ? '选择、分段与标签' : 'Selection, Segments & Tags'}
              description={
                isZh
                  ? '复选框组、单选组、桌面分段控件与可交互过滤标签。'
                  : 'Checkbox groups with indeterminate states, radio groups, segmented controls, and interactive tags.'
              }
              className="p-6"
            >
              <div className="flex flex-col gap-4 pt-2">
                <SegmentedControl<'tokens' | 'stories' | 'conformance'>
                  stretch
                  value={segment}
                  onValueChange={setSegment}
                  items={[
                    { value: 'tokens', label: 'Tokens' },
                    { value: 'stories', label: 'Stories' },
                    { value: 'conformance', label: 'Conformance' },
                  ]}
                />
                <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                  <CheckboxGroup
                    value={selectedTargets}
                    onValueChange={setSelectedTargets}
                    allValues={['react', 'flutter', 'swiftui']}
                  >
                    <Checkbox parent>
                      {isZh ? '全选平台' : 'All platforms'}
                    </Checkbox>
                    <Checkbox value="react">React</Checkbox>
                    <Checkbox value="flutter">Flutter</Checkbox>
                    <Checkbox value="swiftui">SwiftUI</Checkbox>
                  </CheckboxGroup>
                  <RadioGroup
                    value={density}
                    onValueChange={setDensity}
                    options={[
                      {
                        value: 'compact',
                        label: isZh ? '紧凑密度' : 'Compact',
                      },
                      {
                        value: 'comfortable',
                        label: isZh ? '标准 AppKit' : 'AppKit standard',
                      },
                      {
                        value: 'system',
                        label: isZh ? '跟随系统缩放' : 'Follow OS scale',
                      },
                    ]}
                  />
                </div>
                <div className="flex flex-wrap items-center gap-1.5 border-t pt-3">
                  <Tag
                    selected={selectedTag}
                    onSelectedChange={setSelectedTag}
                    icon={<Icon icon={Sparkle16Regular} size={12} />}
                  >
                    {isZh ? '对比度已校验' : 'Contrast verified'}
                  </Tag>
                  {tags.map(tag => (
                    <Tag
                      key={tag}
                      variant="outlined"
                      tint="neutral"
                      onRemove={() =>
                        setTags(prev => prev.filter(item => item !== tag))
                      }
                      removeLabel={`Remove ${tag}`}
                    >
                      {tag}
                    </Tag>
                  ))}
                </div>
              </div>
            </SectionCard>
          )}

          {/* 4. Navigation & Chrome */}
          {show('navigation') && (
            <SectionCard
              variant="outlined"
              title={isZh ? '标签页、流程与快捷键' : 'Tabs, Steps & KeyCaps'}
              description={
                isZh
                  ? '适用于桌面工具栏的 Tabs、多步流水线状态与快捷键徽章。'
                  : 'Toolbar tabs, pipeline step lists, and keyboard shortcut badges.'
              }
              className="p-6"
            >
              <div className="flex flex-col gap-4 pt-2">
                <Tabs<'overview' | 'css' | 'swift'>
                  value={activeTab}
                  onValueChange={setActiveTab}
                  items={[
                    { value: 'overview', label: 'Overview', count: 12 },
                    { value: 'css', label: 'style.css' },
                    { value: 'swift', label: 'Colors.swift' },
                  ]}
                />
                <div className="rounded-box border bg-window p-3">
                  <StepList>
                    <Step
                      status="done"
                      label={
                        isZh ? '解析 Terrazzo Token 图' : 'Parse Terrazzo graph'
                      }
                      meta="140ms"
                    />
                    <Step
                      status="done"
                      label={
                        isZh
                          ? '校验 72 套主题 WCAG 对比度'
                          : 'Verify WCAG contrast across 72 themes'
                      }
                      meta="PASS"
                    />
                    <Step
                      status="active"
                      label={
                        isZh
                          ? '分发代码至 12 个平台包'
                          : 'Distribute to 12 platform packages'
                      }
                      meta="running"
                    />
                  </StepList>
                </div>
                <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-fg-secondary">
                  <span>
                    {isZh ? '快捷键提示控件：' : 'Keyboard hint tokens:'}
                  </span>
                  <div className="flex items-center gap-1.5">
                    <KeyCap>⌘</KeyCap>
                    <KeyCap>K</KeyCap>
                    <span className="mx-1 text-fg-faint">·</span>
                    <KeyCap>⇧</KeyCap>
                    <KeyCap>⌘</KeyCap>
                    <KeyCap>T</KeyCap>
                  </div>
                </div>
              </div>
            </SectionCard>
          )}

          {/* 5. Feedback & Overlays */}
          {show('feedback') && (
            <SectionCard
              variant="outlined"
              title={isZh ? '状态反馈与浮层' : 'Feedback, Progress & Overlays'}
              description={
                isZh
                  ? '语义 Callout、进度条、计量器、加载态与无障碍 Dialog / Popover。'
                  : 'Semantic callouts, progress & meters, spinners, skeletons, and accessible dialogs & popovers.'
              }
              className="p-6"
            >
              <div className="flex flex-col gap-3.5 pt-2">
                <Callout
                  tint="info"
                  icon={<Icon icon={Info16Regular} />}
                  title={
                    isZh ? '零运行时 Token 依赖' : 'Zero runtime token overhead'
                  }
                >
                  {isZh
                    ? '所有主题变量在构建期写入各平台包，开箱即用。'
                    : 'Generated token files are committed into each package directly.'}
                </Callout>
                <Callout
                  tint="warning"
                  icon={<Icon icon={Warning16Regular} />}
                  title={isZh ? '对比度守卫已启用' : 'Contrast guard active'}
                >
                  {isZh
                    ? '任何低于 WCAG AA 对比度阈值的修改都会中断构建。'
                    : 'Any role falling below WCAG contrast thresholds fails the token build.'}
                </Callout>
                <div className="space-y-2.5 pt-1">
                  <Progress value={78} gradient />
                  <Meter
                    value={62}
                    max={100}
                    label={isZh ? 'Conformance 场景覆盖' : 'Conformance scenes'}
                    showValue
                  />
                </div>
                <div className="flex flex-wrap items-center justify-between gap-3 border-t pt-3">
                  <div className="flex items-center gap-3">
                    <Spinner size="small" />
                    <Badge variant="tinted" tint="success">
                      <Icon icon={CheckmarkCircle16Regular} size={12} />
                      Ready
                    </Badge>
                  </div>
                  <div className="flex items-center gap-2">
                    <Popover
                      title={isZh ? '快速浮层' : 'Anchored popover'}
                      description={
                        isZh
                          ? '基于 Base UI 的防碰撞定位，点击外部即可轻触关闭。'
                          : 'Collision-aware Base UI popover with light dismiss.'
                      }
                      trigger={
                        <Button variant="outlined" tint="neutral" size="small">
                          Popover
                        </Button>
                      }
                    >
                      <p className="pt-2 text-xs text-fg-tertiary">
                        {isZh
                          ? '支持键盘 Escape 关闭与焦点回退。'
                          : 'Supports Escape dismissal and automatic focus restoration.'}
                      </p>
                    </Popover>
                    <Dialog
                      trigger={
                        <Button variant="filled" size="small">
                          Dialog
                        </Button>
                      }
                    >
                      <DialogHeader
                        title={
                          isZh ? '发布 Token 快照' : 'Publish token snapshot'
                        }
                        subtitle="pnpm tokens && pnpm conformance:check"
                        monoSubtitle
                      />
                      <DialogBody>
                        <p className="text-sm text-fg-secondary">
                          {isZh
                            ? '此操作会重新编译 Terrazzo Token 并同步到所有桌面与移动端包，确保 72 套主题均通过对比度检查。'
                            : 'This rebuilds the Terrazzo token graph, runs WCAG contrast checks across all 72 themes, and updates every platform package.'}
                        </p>
                      </DialogBody>
                      <DialogFooter>
                        <DialogClose
                          render={
                            <Button variant="outlined" tint="neutral">
                              {isZh ? '取消' : 'Cancel'}
                            </Button>
                          }
                        />
                        <DialogClose
                          render={
                            <Button variant="filled">
                              {isZh ? '确认' : 'Confirm'}
                            </Button>
                          }
                        />
                      </DialogFooter>
                    </Dialog>
                  </div>
                </div>
              </div>
            </SectionCard>
          )}

          {/* 6. Data & Display */}
          {show('data') && (
            <SectionCard
              variant="outlined"
              title={isZh ? '头像、代码与骨架屏' : 'Avatars, Code & Skeletons'}
              description={
                isZh
                  ? '头像叠层、行内与多行代码展示块以及平滑骨架加载态。'
                  : 'Overlapped avatar groups, copyable code blocks, inline code runs, and loading skeletons.'
              }
              className="p-6"
            >
              <div className="flex flex-col gap-4 pt-2">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <AvatarGroup max={4}>
                    <Avatar name="React Web" tint="primary" />
                    <Avatar name="Flutter Dart" tint="info" />
                    <Avatar name="SwiftUI Mac" tint="success" />
                    <Avatar name="GPUI Rust" tint="warning" />
                    <Avatar name="WinUI CSharp" tint="danger" />
                  </AvatarGroup>
                  <div className="flex items-center gap-1.5">
                    <Code>data-theme</Code>
                    <Code>var(--accent)</Code>
                  </div>
                </div>
                <CodeBlock
                  title="Install"
                  language="bash"
                  copyable
                  code={`pnpm add @dazzlabs/dazzui`}
                />
                <div className="flex items-center gap-3 rounded-box border bg-window p-3">
                  <Skeleton shape="circle" width={36} height={36} />
                  <div className="flex-1">
                    <SkeletonText lines={2} />
                  </div>
                </div>
              </div>
            </SectionCard>
          )}
        </div>
      </div>
    </TooltipProvider>
  )
}

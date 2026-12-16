import {
  Badge,
  Button,
  Code,
  Icon,
  Progress,
  THEME_FAMILY_META,
  useTheme,
  type IconGlyph,
} from '@dazzlabs/dazzui'
import {
  CheckmarkCircle16Regular,
  Color16Regular,
  Cube16Regular,
  Desktop16Regular,
} from '@fluentui/react-icons'
import { getMessages, type Locale } from '@/lib/i18n'
import { drawnFamilyDetails } from '@/lib/themes-data'

const featureIcons: Record<string, IconGlyph> = {
  'single-token-source': Cube16Regular,
  'native-toolkits': Desktop16Regular,
  'machine-conformance': CheckmarkCircle16Regular,
  'living-themes': Color16Regular,
}

function FeatureVisual({ id, locale }: { id: string; locale: Locale }) {
  const { family, appearance, setFamily } = useTheme()

  if (id === 'single-token-source') {
    const outputs = [
      { lang: 'CSS', path: 'packages/js/dazzui/src/generated/style.css' },
      { lang: 'Dart', path: 'packages/dart/dazzui/lib/src/generated/' },
      { lang: 'Swift', path: 'packages/swift/DazzUI/Sources/…/Generated/' },
      {
        lang: 'Rust',
        path: 'packages/rust/dazzui/src/generated/theme_tokens.rs',
      },
      { lang: 'C#', path: 'packages/csharp/DazzUI/src/DazzUI/Generated/' },
      { lang: 'ArkTS', path: 'packages/arkts/dazzui/src/main/ets/generated/' },
    ]
    return (
      <div className="flex h-full flex-col justify-between rounded-md bg-window p-4 sm:p-5">
        <div className="flex items-center justify-between gap-2 border-b pb-3">
          <div className="flex items-center gap-2">
            <Badge variant="filled" size="small">
              ds
            </Badge>
            <span className="font-mono text-xs text-fg-secondary">
              pnpm tokens
            </span>
          </div>
          <Badge variant="tinted" tint="success" size="small">
            WCAG ✓
          </Badge>
        </div>
        <div className="my-3 grid grid-cols-1 gap-2 sm:grid-cols-2">
          {outputs.map(item => (
            <div
              key={item.lang}
              className="flex flex-col gap-1 rounded-box border bg-card px-3 py-2"
            >
              <span className="text-xs font-semibold text-fg">{item.lang}</span>
              <span className="truncate font-mono text-[11px] text-fg-tertiary">
                {item.path}
              </span>
            </div>
          ))}
        </div>
        <div className="flex items-center justify-between border-t pt-2.5 text-xs text-fg-tertiary">
          <span>
            {locale === 'zh'
              ? '零运行时依赖 · 自动格式化并提交'
              : 'Zero runtime dependency · formatted & committed'}
          </span>
          <Code>terrazzo</Code>
        </div>
      </div>
    )
  }

  if (id === 'native-toolkits') {
    const desktop = [
      'React',
      'Flutter',
      'SwiftUI',
      'WinUI 3',
      'GPUI',
      'Native Shell',
      'GTK4',
      'ArkUI PC',
    ]
    const mobile = [
      'iOS SwiftUI',
      'Android Compose',
      'HarmonyOS Mobile',
      'Mobile Web',
    ]
    return (
      <div className="flex h-full flex-col justify-between gap-4 rounded-md bg-window p-4 sm:p-5">
        <div>
          <p className="mb-2.5 text-xs font-semibold tracking-wide text-fg-tertiary uppercase">
            {locale === 'zh'
              ? '桌面端 · 共享几何与状态配方'
              : 'Desktop · shared geometry & recipes'}
          </p>
          <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
            {desktop.map(name => (
              <div
                key={name}
                className="flex items-center justify-center rounded-box border bg-card px-2.5 py-2.5 text-center text-xs font-medium text-fg"
              >
                {name}
              </div>
            ))}
          </div>
        </div>
        <div className="border-t pt-3.5">
          <p className="mb-2.5 text-xs font-semibold tracking-wide text-fg-tertiary uppercase">
            {locale === 'zh'
              ? '移动端 · 原生控件 + DazzUI 色彩'
              : 'Mobile · OS controls + DazzUI colour'}
          </p>
          <div className="grid grid-cols-2 gap-2">
            {mobile.map(name => (
              <div
                key={name}
                className="flex items-center justify-between rounded-box border bg-accent-surface px-3 py-2 text-xs font-medium text-fg"
              >
                <span>{name}</span>
                <span className="size-2 rounded-full bg-accent" />
              </div>
            ))}
          </div>
        </div>
      </div>
    )
  }

  if (id === 'machine-conformance') {
    const rows = [
      { target: 'React (Ref)', score: 100, note: '189 scenes' },
      { target: 'Flutter', score: 99, note: '12 themes' },
      { target: 'SwiftUI', score: 98, note: '12 themes' },
      { target: 'GPUI', score: 97, note: '12 themes' },
      { target: 'Native Shell', score: 97, note: '189 scenes' },
      { target: 'WinUI 3', score: 96, note: 'SSH runner' },
    ]
    return (
      <div className="flex h-full flex-col justify-between gap-3 rounded-md bg-window p-4 sm:p-5">
        <div className="flex items-center justify-between border-b pb-2.5">
          <span className="font-mono text-xs font-semibold text-fg">
            pnpm conformance:check
          </span>
          <Badge variant="tinted" tint="success" size="small">
            PASS
          </Badge>
        </div>
        <div className="flex flex-col gap-2.5">
          {rows.map(row => (
            <div key={row.target} className="space-y-1">
              <div className="flex items-center justify-between text-xs">
                <span className="font-medium text-fg">{row.target}</span>
                <span className="font-mono text-[11px] text-fg-tertiary">
                  {row.note}
                </span>
              </div>
              <Progress size="small" value={row.score} tint="primary" />
            </div>
          ))}
        </div>
      </div>
    )
  }

  return (
    <div className="flex h-full flex-col justify-between gap-3 rounded-md bg-window p-4 sm:p-5">
      <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-3">
        {drawnFamilyDetails.map(item => {
          const active = family === item.family
          return (
            <button
              key={item.family}
              type="button"
              onClick={() => setFamily(item.family)}
              data-theme={`${item.family}-${appearance}`}
              className="flex flex-col gap-2 rounded-box border bg-window p-2.5 text-left transition-transform hover:-translate-y-0.5"
            >
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold text-fg">
                  {THEME_FAMILY_META[item.family].title}
                </span>
                {active && (
                  <span className="size-2 rounded-full bg-accent" aria-hidden />
                )}
              </div>
              <div className="flex items-center gap-1.5">
                <Button variant="filled" size="small" render={<span />}>
                  Aa
                </Button>
                <Badge variant="tinted" size="small">
                  12
                </Badge>
              </div>
            </button>
          )
        })}
      </div>
      <p className="text-center text-xs text-fg-tertiary">
        {locale === 'zh'
          ? '点击上方任意卡片立即切换全站主题'
          : 'Click any palette card above to switch the live site theme'}
      </p>
    </div>
  )
}

export function FeatureList({
  locale,
  heading: Heading = 'h3',
}: {
  locale: Locale
  heading?: 'h2' | 'h3'
}) {
  const featureItems = getMessages(locale).home.featureItems

  return (
    <div className="border-t">
      {featureItems.map(feature => (
        <article
          id={feature.id}
          key={feature.id}
          className="landing-reveal flex scroll-mt-24 flex-col items-center gap-6 border-b py-10 lg:flex-row lg:gap-16 lg:py-20 lg:even:flex-row-reverse"
        >
          <div className="w-full lg:basis-3/5">
            <div className="w-full rounded-lg border bg-linear-to-br from-accent/5 via-window to-accent/10 p-2">
              <FeatureVisual id={feature.id} locale={locale} />
            </div>
          </div>
          <div className="w-full lg:basis-2/5">
            <Badge tint="neutral" size="large" className="mb-4 gap-1.5">
              <Icon
                icon={featureIcons[feature.id] ?? Cube16Regular}
                size={14}
              />
              {feature.category}
            </Badge>
            <Heading className="text-2xl font-semibold md:text-3xl">
              {feature.title}
            </Heading>
            <p className="mt-4 text-lg leading-8 text-fg-tertiary">
              {feature.details}
            </p>
          </div>
        </article>
      ))}
    </div>
  )
}

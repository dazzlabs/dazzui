import {
  Button,
  Icon,
  IconButton,
  SegmentedControl,
  Skeleton,
  Tooltip,
  useTheme,
  type Appearance,
} from '@dazzlabs/dazzui'
import {
  ArrowClockwise16Regular,
  Checkmark16Regular,
  Code16Regular,
  Copy16Regular,
  WeatherMoon16Regular,
  WeatherSunny16Regular,
} from '@fluentui/react-icons'
import { useEffect, useState, type ReactNode } from 'react'
import type { Locale } from '@/lib/i18n'
import { getExampleCode, type CatalogStory } from '@/lib/stories-catalog'
import {
  CODE_TOOLKITS,
  useToolkit,
  type CodeToolkit,
} from '@/lib/toolkit-context'

const LOCALE_SENSITIVE_STORIES = new Set([
  'calendar',
  'date-picker',
  'date-range-picker',
])

/**
 * MUI-style interactive component Demo Card:
 * - Centered preview stage with optional per-demo appearance override
 * - 42px bottom toolbar (multi-platform code tabs when expanded, Expand/Collapse
 *   code, Copy source, Reset demo, and local Light/Dark toggle)
 * - Seamlessly attached collapsible code drawer
 */
export function DemoCard({
  story,
  title,
  locale,
  children,
  defaultExpanded = false,
}: {
  story: CatalogStory
  title: string
  locale: Locale
  children: ReactNode
  defaultExpanded?: boolean
}) {
  const isZh = locale === 'zh'
  const { family, appearance } = useTheme()
  const { codeToolkit, setCodeToolkit } = useToolkit()
  const [expanded, setExpanded] = useState(defaultExpanded)
  const [resetKey, setResetKey] = useState(0)
  const [copied, setCopied] = useState(false)
  const [localAppearance, setLocalAppearance] = useState<Appearance | null>(
    null
  )
  const [mounted, setMounted] = useState(
    () => !LOCALE_SENSITIVE_STORIES.has(story.id)
  )

  useEffect(() => {
    if (!mounted) setMounted(true)
  }, [mounted])

  const effectiveAppearance = localAppearance ?? appearance
  const localTheme = localAppearance
    ? (`${family}-${localAppearance}` as const)
    : undefined

  const sourceCode = getExampleCode(story, title, codeToolkit)

  async function copySource() {
    try {
      await navigator.clipboard.writeText(sourceCode)
      setCopied(true)
      window.setTimeout(() => setCopied(false), 1800)
    } catch {
      // Clipboard unavailable.
    }
  }

  function toggleLocalAppearance() {
    setLocalAppearance(prev => {
      const current = prev ?? appearance
      return current === 'dark' ? 'light' : 'dark'
    })
  }

  return (
    <div className="overflow-hidden rounded-card border bg-window">
      {/* Preview stage */}
      <div
        data-theme-preview=""
        data-theme={localTheme}
        className="demo-stage flex min-h-[120px] w-full items-center justify-center overflow-x-auto px-5 py-8 text-fg"
      >
        <div key={resetKey} className="flex max-w-full justify-center">
          {mounted ? children : <Skeleton width={260} height={180} />}
        </div>
      </div>

      {/* 42px MUI-style toolbar */}
      <div
        role="toolbar"
        aria-label={`${title} demo controls`}
        className="flex min-h-[42px] flex-wrap items-center justify-between gap-2 border-t bg-card px-3 py-1.5"
      >
        <div className="flex items-center gap-2">
          {expanded ? (
            <SegmentedControl<CodeToolkit>
              size="small"
              value={codeToolkit}
              onValueChange={setCodeToolkit}
              items={CODE_TOOLKITS.map(id => ({
                value: id,
                label:
                  id === 'react'
                    ? 'React'
                    : id === 'flutter'
                      ? 'Flutter'
                      : id === 'swiftui'
                        ? 'SwiftUI'
                        : 'GPUI',
              }))}
            />
          ) : (
            <span className="text-xs text-fg-muted">
              {localAppearance
                ? `${family}-${localAppearance}`
                : `${family}-${appearance}`}
            </span>
          )}
        </div>

        <div className="flex items-center gap-1">
          <Button
            size="small"
            variant="outlined"
            tint="neutral"
            onClick={() => setExpanded(prev => !prev)}
            aria-expanded={expanded}
          >
            <Icon icon={Code16Regular} size={14} />
            {expanded
              ? isZh
                ? '收起代码'
                : 'Collapse code'
              : isZh
                ? '展开代码'
                : 'Expand code'}
          </Button>

          <Tooltip
            label={
              copied
                ? isZh
                  ? '已复制源码'
                  : 'Copied!'
                : isZh
                  ? '复制源码'
                  : 'Copy source'
            }
          >
            <IconButton
              size="small"
              label={isZh ? '复制源码' : 'Copy source'}
              onClick={() => void copySource()}
            >
              <Icon icon={copied ? Checkmark16Regular : Copy16Regular} />
            </IconButton>
          </Tooltip>

          <Tooltip label={isZh ? '重置示例状态' : 'Reset demo'}>
            <IconButton
              size="small"
              label={isZh ? '重置示例状态' : 'Reset demo'}
              onClick={() => {
                setResetKey(prev => prev + 1)
                setLocalAppearance(null)
              }}
            >
              <Icon icon={ArrowClockwise16Regular} />
            </IconButton>
          </Tooltip>

          <Tooltip
            label={
              isZh
                ? '切换此示例的浅/深色外观'
                : 'Toggle light/dark preview for this demo'
            }
          >
            <IconButton
              size="small"
              label={isZh ? '切换局部外观' : 'Toggle demo appearance'}
              onClick={toggleLocalAppearance}
            >
              <Icon
                icon={
                  effectiveAppearance === 'dark'
                    ? WeatherSunny16Regular
                    : WeatherMoon16Regular
                }
              />
            </IconButton>
          </Tooltip>
        </div>
      </div>

      {/* Collapsible attached code block */}
      {expanded && (
        <div className="demo-code-panel border-t">
          <div className="flex items-center justify-between border-b px-4 py-1.5 text-[11px] text-fg-tertiary">
            <span className="font-mono">
              {codeToolkit === 'react'
                ? story.sourceFile
                : codeToolkit === 'flutter'
                  ? `packages/dart/dazzui (${story.id}.dart)`
                  : codeToolkit === 'swiftui'
                    ? `packages/swift/DazzUI (${story.name.replaceAll(/\s+/g, '')}.swift)`
                    : `packages/rust/dazzui (${story.id.replaceAll('-', '_')}.rs)`}
            </span>
            <span className="uppercase">{codeToolkit}</span>
          </div>
          <pre className="docs-scroll m-0 overflow-x-auto p-4 text-fg">
            <code>{sourceCode}</code>
          </pre>
        </div>
      )}
    </div>
  )
}

import {
  WeatherMoon20Regular as Moon,
  WeatherSunny20Regular as Sun,
} from '@fluentui/react-icons'
import {
  applyThemeVariant,
  Button,
  DEFAULT_THEME_VARIANT,
  FileTrigger,
  Icon,
  isThemeVariant,
  OptionCard,
  SegmentedControl,
  Sidebar,
  SidebarContent,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  Toggle,
} from '@dazzlabs/dazzui'
import { type ReactNode, useEffect, useLayoutEffect, useState } from 'react'

import { DEFAULT_ICON_PACK, isIconPack } from '../lib/icons'
import { useQuery } from '../lib/location'
import { FAMILY_GROUPS, type Theme } from '../lib/themes'
import { ThemePreview } from './theme-preview'

interface Props {
  theme: Theme
  setTheme: (theme: Theme) => void
  width: number
  /** Whether the panel is put away. The shell owns the state; the kit's
   * trailing column travels there. */
  collapsed: boolean
  /** The panel's own edge, placed by the shell that keeps its width. */
  resizer: ReactNode
}

const scales = ['85', '100', '110', '115'].map(value => ({
  value,
  label: `${value}%`,
}))

const variants = [
  { value: 'tinted', label: 'Tinted' },
  { value: 'minimal', label: 'Minimal' },
]

const iconPacks = [
  { value: 'lucide', label: 'Lucide' },
  { value: 'phosphor', label: 'Phosphor' },
]

function Icons() {
  const [requested, setIcons] = useQuery('icons')
  const pack = isIconPack(requested) ? requested : DEFAULT_ICON_PACK

  return (
    <SidebarGroup>
      <SidebarGroupLabel>Icons</SidebarGroupLabel>
      <SegmentedControl
        aria-label="Icon library"
        items={iconPacks}
        value={pack}
        onValueChange={setIcons}
        stretch
      />
    </SidebarGroup>
  )
}

function Variant() {
  const [requested, setVariant] = useQuery('variant')
  const variant =
    requested && isThemeVariant(requested) ? requested : DEFAULT_THEME_VARIANT
  useLayoutEffect(() => {
    applyThemeVariant(variant)
    return () => {
      applyThemeVariant(DEFAULT_THEME_VARIANT)
    }
  }, [variant])

  return (
    <SidebarGroup>
      <SidebarGroupLabel>Variant</SidebarGroupLabel>
      <SegmentedControl
        aria-label="Theme variant"
        items={variants}
        value={variant}
        onValueChange={setVariant}
        stretch
      />
    </SidebarGroup>
  )
}

/** The root also covers menus and dialogs rendered through a portal. */
function Scaling() {
  const [requested, setScale] = useQuery('scaling')
  const scale = scales.find(item => item.value === requested)?.value ?? '100'
  useLayoutEffect(() => {
    const root = document.documentElement
    root.style.setProperty('--gallery-scale', String(Number(scale) / 100))
    return () => {
      root.style.removeProperty('--gallery-scale')
    }
  }, [scale])

  return (
    <SidebarGroup>
      <SidebarGroupLabel>Scaling</SidebarGroupLabel>
      <SegmentedControl
        aria-label="Scaling"
        items={scales}
        value={scale}
        onValueChange={setScale}
        stretch
      />
    </SidebarGroup>
  )
}

// Only a user-selected, trusted Web stylesheet is applied, for this tab.
function LocalStyles() {
  const [file, setFile] = useState<File>()
  const [failed, setFailed] = useState(false)
  useEffect(() => {
    setFailed(false)
    if (!file) return
    const style = document.createElement('style')
    let active = true
    file
      .text()
      .then(css => {
        if (!active) return
        style.textContent = css
        document.head.append(style)
      })
      .catch(() => {
        if (active) setFailed(true)
      })
    return () => {
      active = false
      style.remove()
    }
  }, [file])

  return (
    <SidebarGroupContent>
      <FileTrigger extensions={['css']} onSelect={files => setFile(files[0])}>
        Load local CSS
      </FileTrigger>
      {file && (
        <Button title={file.name} onClick={() => setFile(undefined)}>
          Remove CSS
        </Button>
      )}
      {failed && <span role="alert">Could not read the stylesheet.</span>}
    </SidebarGroupContent>
  )
}

export function ThemePanel({
  theme,
  setTheme,
  width,
  collapsed,
  resizer,
}: Props) {
  const dark = theme.mode === 'dark'

  /* The chosen theme may be thirty rows down; open on it, and again each
     time the panel is opened. */
  useEffect(() => {
    if (collapsed) return
    document
      .querySelector('.gk-themes [aria-checked="true"]')
      ?.scrollIntoView({ block: 'center' })
  }, [collapsed])

  return (
    <Sidebar
      side="right"
      collapsible="offcanvas"
      collapsed={collapsed}
      width={`${width}px`}
      className="gk-themes"
    >
      {collapsed ? null : resizer}
      <SidebarHeader className="gk-themes__head">
        <strong>Theme</strong>
        <Toggle
          label={dark ? 'Switch to light' : 'Switch to dark'}
          pressed={dark}
          onPressedChange={pressed =>
            setTheme({ ...theme, mode: pressed ? 'dark' : 'light' })
          }
        >
          <Icon icon={dark ? Moon : Sun} />
        </Toggle>
      </SidebarHeader>
      <Variant />
      <Scaling />
      <Icons />
      <SidebarContent>
        {FAMILY_GROUPS.map(({ title, families }) => (
          <SidebarGroup key={title}>
            <SidebarGroupLabel>{title}</SidebarGroupLabel>
            {title === 'Omarchy' && <LocalStyles />}
            <SidebarGroupContent
              className="gk-themes__grid"
              role="radiogroup"
              aria-label={title}
            >
              {families.map(family => {
                const active = family.value === theme.family
                const row = {
                  family: family.value,
                  mode: active
                    ? theme.mode
                    : (family.sourceAppearance ?? theme.mode),
                }
                return (
                  <OptionCard
                    key={family.value}
                    className="gk-themes__tile"
                    selected={active}
                    title={
                      <>
                        <ThemePreview theme={row} />
                        <span className="gk-themes__name">{family.title}</span>
                      </>
                    }
                    aria-label={family.title}
                    onClick={() => setTheme(row)}
                  />
                )
              })}
            </SidebarGroupContent>
          </SidebarGroup>
        ))}
      </SidebarContent>
    </Sidebar>
  )
}

import {
  IconProvider,
  type IconGlyph,
  type IconGlyphProps,
  type SystemIcons,
} from '@dazzlabs/dazzui'
import {
  ArrowUpRight as LucideArrowUpRight,
  Calendar as LucideCalendar,
  Check as LucideCheck,
  CheckCircle2 as LucideCheckCircle2,
  ChevronDown as LucideChevronDown,
  ChevronLeft as LucideChevronLeft,
  ChevronRight as LucideChevronRight,
  ChevronUp as LucideChevronUp,
  ChevronsUpDown as LucideChevronsUpDown,
  CircleMinus as LucideCircleMinus,
  CircleX as LucideCircleX,
  Copy as LucideCopy,
  Eye as LucideEye,
  EyeOff as LucideEyeOff,
  Info as LucideInfo,
  Minus as LucideMinus,
  Moon as LucideMoon,
  MoreHorizontal as LucideMoreHorizontal,
  PanelLeft as LucidePanelLeft,
  Pencil as LucidePencil,
  RefreshCw as LucideRefreshCw,
  Search as LucideSearch,
  Sun as LucideSun,
  Trash2 as LucideTrash2,
  TriangleAlert as LucideTriangleAlert,
  X as LucideX,
  type LucideIcon,
} from 'lucide-react'
import {
  ArrowUpRight as PhosphorArrowUpRight,
  ArrowsClockwise as PhosphorArrowsClockwise,
  Broom as PhosphorBroom,
  CalendarBlank as PhosphorCalendarBlank,
  CaretDown as PhosphorCaretDown,
  CaretLeft as PhosphorCaretLeft,
  CaretRight as PhosphorCaretRight,
  CaretUp as PhosphorCaretUp,
  CaretUpDown as PhosphorCaretUpDown,
  Check as PhosphorCheck,
  CheckCircle as PhosphorCheckCircle,
  Copy as PhosphorCopy,
  DotsThree as PhosphorDotsThree,
  Eye as PhosphorEye,
  EyeSlash as PhosphorEyeSlash,
  IconContext as PhosphorIconContext,
  Info as PhosphorInfo,
  MagnifyingGlass as PhosphorMagnifyingGlass,
  Minus as PhosphorMinus,
  MinusCircle as PhosphorMinusCircle,
  Moon as PhosphorMoon,
  PencilSimple as PhosphorPencilSimple,
  SidebarSimple as PhosphorSidebarSimple,
  Sun as PhosphorSun,
  Warning as PhosphorWarning,
  X as PhosphorX,
  XCircle as PhosphorXCircle,
  type Icon as PhosphorIcon,
} from '@phosphor-icons/react'
import { createContext, useContext, type ReactNode } from 'react'

export const ICON_PACKS = ['lucide', 'phosphor'] as const
export type IconPack = (typeof ICON_PACKS)[number]
export const DEFAULT_ICON_PACK: IconPack = 'lucide'

export function isIconPack(
  value: string | null | undefined
): value is IconPack {
  return value === 'lucide' || value === 'phosphor'
}

export function lucideIcon(Glyph: LucideIcon): IconGlyph {
  function LucideAdapter(props: IconGlyphProps) {
    return <Glyph size="1em" strokeWidth={2} {...props} />
  }
  LucideAdapter.displayName = `Lucide(${Glyph.displayName ?? Glyph.name})`
  return LucideAdapter
}

export function phosphorIcon(Glyph: PhosphorIcon): IconGlyph {
  function PhosphorAdapter(props: IconGlyphProps) {
    return <Glyph size="1em" {...props} />
  }
  PhosphorAdapter.displayName = `Phosphor(${Glyph.displayName ?? Glyph.name})`
  return PhosphorAdapter
}

export const LUCIDE_SYSTEM_ICONS: SystemIcons = {
  arrowUpRight: lucideIcon(LucideArrowUpRight),
  calendar: lucideIcon(LucideCalendar),
  check: lucideIcon(LucideCheck),
  chevronDown: lucideIcon(LucideChevronDown),
  chevronLeft: lucideIcon(LucideChevronLeft),
  chevronRight: lucideIcon(LucideChevronRight),
  chevronUp: lucideIcon(LucideChevronUp),
  chevronsUpDown: lucideIcon(LucideChevronsUpDown),
  clear: lucideIcon(LucideCircleX),
  clearAll: lucideIcon(LucideTrash2),
  close: lucideIcon(LucideX),
  copy: lucideIcon(LucideCopy),
  danger: lucideIcon(LucideCircleX),
  edit: lucideIcon(LucidePencil),
  eye: lucideIcon(LucideEye),
  eyeOff: lucideIcon(LucideEyeOff),
  info: lucideIcon(LucideInfo),
  minus: lucideIcon(LucideMinus),
  moon: lucideIcon(LucideMoon),
  moreHorizontal: lucideIcon(LucideMoreHorizontal),
  neutral: lucideIcon(LucideCircleMinus),
  panelLeft: lucideIcon(LucidePanelLeft),
  search: lucideIcon(LucideSearch),
  success: lucideIcon(LucideCheckCircle2),
  sun: lucideIcon(LucideSun),
  sync: lucideIcon(LucideRefreshCw),
  warning: lucideIcon(LucideTriangleAlert),
}

export const PHOSPHOR_SYSTEM_ICONS: SystemIcons = {
  arrowUpRight: phosphorIcon(PhosphorArrowUpRight),
  calendar: phosphorIcon(PhosphorCalendarBlank),
  check: phosphorIcon(PhosphorCheck),
  chevronDown: phosphorIcon(PhosphorCaretDown),
  chevronLeft: phosphorIcon(PhosphorCaretLeft),
  chevronRight: phosphorIcon(PhosphorCaretRight),
  chevronUp: phosphorIcon(PhosphorCaretUp),
  chevronsUpDown: phosphorIcon(PhosphorCaretUpDown),
  clear: phosphorIcon(PhosphorXCircle),
  clearAll: phosphorIcon(PhosphorBroom),
  close: phosphorIcon(PhosphorX),
  copy: phosphorIcon(PhosphorCopy),
  danger: phosphorIcon(PhosphorXCircle),
  edit: phosphorIcon(PhosphorPencilSimple),
  eye: phosphorIcon(PhosphorEye),
  eyeOff: phosphorIcon(PhosphorEyeSlash),
  info: phosphorIcon(PhosphorInfo),
  minus: phosphorIcon(PhosphorMinus),
  moon: phosphorIcon(PhosphorMoon),
  moreHorizontal: phosphorIcon(PhosphorDotsThree),
  neutral: phosphorIcon(PhosphorMinusCircle),
  panelLeft: phosphorIcon(PhosphorSidebarSimple),
  search: phosphorIcon(PhosphorMagnifyingGlass),
  success: phosphorIcon(PhosphorCheckCircle),
  sun: phosphorIcon(PhosphorSun),
  sync: phosphorIcon(PhosphorArrowsClockwise),
  warning: phosphorIcon(PhosphorWarning),
}

const IconPackContext = createContext<IconPack>(DEFAULT_ICON_PACK)

export function useIconPack(): IconPack {
  return useContext(IconPackContext)
}

/**
 * Host-level icon provider for the React example: injects the active
 * Lucide or Phosphor icon table into DazzUI's `IconProvider` and shares the
 * active pack with the example's story icons.
 */
export function ExampleIconProvider({
  pack,
  children,
}: {
  pack: IconPack
  children: ReactNode
}) {
  const icons =
    pack === 'phosphor' ? PHOSPHOR_SYSTEM_ICONS : LUCIDE_SYSTEM_ICONS
  return (
    <IconPackContext.Provider value={pack}>
      <PhosphorIconContext.Provider value={{ weight: 'regular' }}>
        <IconProvider icons={icons}>{children}</IconProvider>
      </PhosphorIconContext.Provider>
    </IconPackContext.Provider>
  )
}

export function pairedIcon(
  lucide: LucideIcon,
  phosphor: PhosphorIcon,
  displayName: string
): IconGlyph {
  const LucideGlyph = lucideIcon(lucide)
  const PhosphorGlyph = phosphorIcon(phosphor)
  function PairedGlyph(props: IconGlyphProps) {
    const pack = useIconPack()
    const Glyph = pack === 'phosphor' ? PhosphorGlyph : LucideGlyph
    return <Glyph {...props} />
  }
  PairedGlyph.displayName = displayName
  return PairedGlyph
}

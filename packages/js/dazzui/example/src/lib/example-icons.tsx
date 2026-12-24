import {
  AlignCenter,
  AlignJustify,
  AlignLeft,
  AlignRight,
  ArrowLeft,
  Bold,
  BookOpen,
  CheckCircle2,
  ChevronDown,
  ChevronRight,
  Circle,
  CloudOff,
  Copy,
  Download,
  ExternalLink,
  FileText,
  Folder,
  GanttChart,
  GitBranch,
  History,
  Home,
  Info,
  Italic,
  Kanban,
  List,
  Mail,
  Moon,
  MoreHorizontal,
  PanelLeftOpen,
  PanelRight,
  Pencil,
  Pin,
  Play,
  Plus,
  RefreshCw,
  Scissors,
  Search,
  Send,
  Settings,
  Share2,
  Sun,
  Tag,
  Trash2,
  TriangleAlert,
  Underline,
} from 'lucide-react'
import {
  ArrowLeft as PArrowLeft,
  ArrowSquareOut as PArrowSquareOut,
  ArrowsClockwise as PArrowsClockwise,
  BookOpen as PBookOpen,
  CaretDown as PCaretDown,
  CaretRight as PCaretRight,
  ChartBarHorizontal as PChartBarHorizontal,
  CheckCircle as PCheckCircle,
  Circle as PCircle,
  ClockCounterClockwise as PClockCounterClockwise,
  CloudSlash as PCloudSlash,
  Copy as PCopy,
  DotsThree as PDotsThree,
  DownloadSimple as PDownloadSimple,
  EnvelopeSimple as PEnvelopeSimple,
  FileText as PFileText,
  Folder as PFolder,
  GearSix as PGearSix,
  GitBranch as PGitBranch,
  House as PHouse,
  Info as PInfo,
  Kanban as PKanban,
  ListBullets as PListBullets,
  MagnifyingGlass as PMagnifyingGlass,
  Moon as PMoon,
  PaperPlaneRight as PPaperPlaneRight,
  PencilSimple as PPencilSimple,
  Play as PPlay,
  Plus as PPlus,
  PushPin as PPushPin,
  Scissors as PScissors,
  ShareNetwork as PShareNetwork,
  Sidebar as PSidebar,
  SidebarSimple as PSidebarSimple,
  Sun as PSun,
  Tag as PTag,
  TextAlignCenter as PTextAlignCenter,
  TextAlignJustify as PTextAlignJustify,
  TextAlignLeft as PTextAlignLeft,
  TextAlignRight as PTextAlignRight,
  TextB as PTextB,
  TextItalic as PTextItalic,
  TextUnderline as PTextUnderline,
  Trash as PTrash,
  Warning as PWarning,
} from '@phosphor-icons/react'

import { pairedIcon } from './icons'

/*
 * Vite alias target for `@fluentui/react-icons` inside the React example.
 *
 * Portable stories keep their canonical imports so `tools/codegen` can still
 * compile them to native toolkits untouched, while the live React gallery
 * switches every story and shell glyph dynamically between Lucide and Phosphor.
 */

const Add = pairedIcon(Plus, PPlus, 'Add')
const ArrowDownload = pairedIcon(Download, PDownloadSimple, 'ArrowDownload')
const ArrowLeftGlyph = pairedIcon(ArrowLeft, PArrowLeft, 'ArrowLeft')
const ArrowSync = pairedIcon(RefreshCw, PArrowsClockwise, 'ArrowSync')
const Board = pairedIcon(Kanban, PKanban, 'Board')
const Book = pairedIcon(BookOpen, PBookOpen, 'Book')
const Branch = pairedIcon(GitBranch, PGitBranch, 'Branch')
const CheckmarkCircle = pairedIcon(
  CheckCircle2,
  PCheckCircle,
  'CheckmarkCircle'
)
const ChevronDownGlyph = pairedIcon(ChevronDown, PCaretDown, 'ChevronDown')
const ChevronRightGlyph = pairedIcon(ChevronRight, PCaretRight, 'ChevronRight')
const CircleGlyph = pairedIcon(Circle, PCircle, 'Circle')
const CloudOffGlyph = pairedIcon(CloudOff, PCloudSlash, 'CloudOff')
const CopyGlyph = pairedIcon(Copy, PCopy, 'Copy')
const CutGlyph = pairedIcon(Scissors, PScissors, 'Cut')
const DeleteGlyph = pairedIcon(Trash2, PTrash, 'Delete')
const DocumentGlyph = pairedIcon(FileText, PFileText, 'Document')
const EditGlyph = pairedIcon(Pencil, PPencilSimple, 'Edit')
const FolderGlyph = pairedIcon(Folder, PFolder, 'Folder')
const HistoryGlyph = pairedIcon(History, PClockCounterClockwise, 'History')
const HomeGlyph = pairedIcon(Home, PHouse, 'Home')
const InfoGlyph = pairedIcon(Info, PInfo, 'Info')
const MailGlyph = pairedIcon(Mail, PEnvelopeSimple, 'Mail')
const MoreHorizontalGlyph = pairedIcon(
  MoreHorizontal,
  PDotsThree,
  'MoreHorizontal'
)
const OpenGlyph = pairedIcon(ExternalLink, PArrowSquareOut, 'Open')
const PanelLeftExpandGlyph = pairedIcon(
  PanelLeftOpen,
  PSidebar,
  'PanelLeftExpand'
)
const PanelRightGlyph = pairedIcon(PanelRight, PSidebarSimple, 'PanelRight')
const PinGlyph = pairedIcon(Pin, PPushPin, 'Pin')
const PlayGlyph = pairedIcon(Play, PPlay, 'Play')
const SearchGlyph = pairedIcon(Search, PMagnifyingGlass, 'Search')
const SendGlyph = pairedIcon(Send, PPaperPlaneRight, 'Send')
const SettingsGlyph = pairedIcon(Settings, PGearSix, 'Settings')
const ShareGlyph = pairedIcon(Share2, PShareNetwork, 'Share')
const TagGlyph = pairedIcon(Tag, PTag, 'Tag')
const TextAlignCenterGlyph = pairedIcon(
  AlignCenter,
  PTextAlignCenter,
  'TextAlignCenter'
)
const TextAlignJustifyGlyph = pairedIcon(
  AlignJustify,
  PTextAlignJustify,
  'TextAlignJustify'
)
const TextAlignLeftGlyph = pairedIcon(
  AlignLeft,
  PTextAlignLeft,
  'TextAlignLeft'
)
const TextAlignRightGlyph = pairedIcon(
  AlignRight,
  PTextAlignRight,
  'TextAlignRight'
)
const TextBoldGlyph = pairedIcon(Bold, PTextB, 'TextBold')
const TextBulletListGlyph = pairedIcon(List, PListBullets, 'TextBulletList')
const TextItalicGlyph = pairedIcon(Italic, PTextItalic, 'TextItalic')
const TextUnderlineGlyph = pairedIcon(
  Underline,
  PTextUnderline,
  'TextUnderline'
)
const TimelineGlyph = pairedIcon(GanttChart, PChartBarHorizontal, 'Timeline')
const WarningGlyph = pairedIcon(TriangleAlert, PWarning, 'Warning')
const WeatherMoonGlyph = pairedIcon(Moon, PMoon, 'WeatherMoon')
const WeatherSunnyGlyph = pairedIcon(Sun, PSun, 'WeatherSunny')

export {
  Add as Add16Regular,
  Add as Add20Regular,
  Add as AddRegular,
  ArrowDownload as ArrowDownload16Regular,
  ArrowLeftGlyph as ArrowLeft16Regular,
  ArrowSync as ArrowSync16Regular,
  Board as Board20Regular,
  Book as Book20Regular,
  Branch as BranchRegular,
  CheckmarkCircle as CheckmarkCircle20Regular,
  ChevronDownGlyph as ChevronDown16Regular,
  ChevronRightGlyph as ChevronRight16Regular,
  CircleGlyph as CircleRegular,
  CloudOffGlyph as CloudOff20Regular,
  CopyGlyph as Copy16Regular,
  CopyGlyph as Copy20Regular,
  CutGlyph as Cut20Regular,
  DeleteGlyph as Delete16Regular,
  DeleteGlyph as Delete20Regular,
  DocumentGlyph as Document20Regular,
  EditGlyph as Edit20Regular,
  FolderGlyph as Folder20Regular,
  HistoryGlyph as HistoryRegular,
  HomeGlyph as Home20Regular,
  InfoGlyph as Info20Regular,
  MailGlyph as Mail20Regular,
  MoreHorizontalGlyph as MoreHorizontal20Regular,
  MoreHorizontalGlyph as MoreHorizontalRegular,
  OpenGlyph as Open16Regular,
  PanelLeftExpandGlyph as PanelLeftExpand20Regular,
  PanelRightGlyph as PanelRight20Regular,
  PinGlyph as Pin20Regular,
  PlayGlyph as PlayRegular,
  SearchGlyph as Search16Regular,
  SearchGlyph as Search20Regular,
  SendGlyph as Send16Regular,
  SettingsGlyph as Settings16Regular,
  SettingsGlyph as Settings20Regular,
  ShareGlyph as Share16Regular,
  ShareGlyph as Share20Regular,
  TagGlyph as TagRegular,
  TextAlignCenterGlyph as TextAlignCenter20Regular,
  TextAlignJustifyGlyph as TextAlignJustify20Regular,
  TextAlignLeftGlyph as TextAlignLeft20Regular,
  TextAlignRightGlyph as TextAlignRight20Regular,
  TextBoldGlyph as TextBold20Regular,
  TextBulletListGlyph as TextBulletList20Regular,
  TextItalicGlyph as TextItalic20Regular,
  TextUnderlineGlyph as TextUnderline20Regular,
  TimelineGlyph as Timeline20Regular,
  WarningGlyph as Warning20Regular,
  WeatherMoonGlyph as WeatherMoon20Regular,
  WeatherSunnyGlyph as WeatherSunny20Regular,
}

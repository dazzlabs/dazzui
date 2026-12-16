import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react'

export const CODE_TOOLKITS = ['react', 'flutter', 'swiftui', 'gpui'] as const
export type CodeToolkit = (typeof CODE_TOOLKITS)[number]

export const ALL_TOOLKITS = [
  {
    id: 'react',
    label: 'React',
    badge: 'Web',
    codeTab: 'react' as CodeToolkit,
  },
  {
    id: 'flutter',
    label: 'Flutter',
    badge: 'Dart',
    codeTab: 'flutter' as CodeToolkit,
  },
  {
    id: 'swiftui',
    label: 'SwiftUI',
    badge: 'macOS',
    codeTab: 'swiftui' as CodeToolkit,
  },
  {
    id: 'winui3',
    label: 'WinUI 3',
    badge: 'C#',
    codeTab: 'react' as CodeToolkit,
  },
  {
    id: 'gpui',
    label: 'GPUI',
    badge: 'Rust',
    codeTab: 'gpui' as CodeToolkit,
  },
  {
    id: 'nsh',
    label: 'Native Shell',
    badge: 'Rust',
    codeTab: 'gpui' as CodeToolkit,
  },
  {
    id: 'gtk4',
    label: 'GTK4',
    badge: 'Rust',
    codeTab: 'gpui' as CodeToolkit,
  },
  {
    id: 'arkts',
    label: 'HarmonyOS',
    badge: 'ArkTS',
    codeTab: 'react' as CodeToolkit,
  },
] as const

export type ToolkitId = (typeof ALL_TOOLKITS)[number]['id']

const STORAGE_KEY = 'dazzui-site-toolkit'

interface ToolkitContextValue {
  toolkit: ToolkitId
  codeToolkit: CodeToolkit
  setToolkit: (next: ToolkitId) => void
  setCodeToolkit: (next: CodeToolkit) => void
}

const ToolkitContext = createContext<ToolkitContextValue | null>(null)

function isToolkitId(value: unknown): value is ToolkitId {
  return ALL_TOOLKITS.some(item => item.id === value)
}

export function ToolkitProvider({ children }: { children: ReactNode }) {
  const [toolkit, setToolkitState] = useState<ToolkitId>('react')

  useEffect(() => {
    try {
      const saved = window.localStorage.getItem(STORAGE_KEY)
      if (isToolkitId(saved)) setToolkitState(saved)
    } catch {
      // Ignore blocked storage.
    }
  }, [])

  const setToolkit = useCallback((next: ToolkitId) => {
    setToolkitState(next)
    try {
      window.localStorage.setItem(STORAGE_KEY, next)
    } catch {
      // Ignore blocked storage.
    }
  }, [])

  const setCodeToolkit = useCallback(
    (next: CodeToolkit) => {
      setToolkit(next)
    },
    [setToolkit]
  )

  const codeToolkit = useMemo<CodeToolkit>(() => {
    const match = ALL_TOOLKITS.find(item => item.id === toolkit)
    return match ? match.codeTab : 'react'
  }, [toolkit])

  const value = useMemo(
    () => ({ toolkit, codeToolkit, setToolkit, setCodeToolkit }),
    [toolkit, codeToolkit, setToolkit, setCodeToolkit]
  )

  return (
    <ToolkitContext.Provider value={value}>{children}</ToolkitContext.Provider>
  )
}

export function useToolkit(): ToolkitContextValue {
  const ctx = useContext(ToolkitContext)
  if (!ctx) {
    return {
      toolkit: 'react',
      codeToolkit: 'react',
      setToolkit: () => {},
      setCodeToolkit: () => {},
    }
  }
  return ctx
}

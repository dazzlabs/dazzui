import { TooltipProvider } from '@dazzlabs/dazzui'
import { useEffect } from 'react'

import { DEFAULT_ICON_PACK, ExampleIconProvider, isIconPack } from './lib/icons'
import { usePage, useQuery } from './lib/location'
import { applyTheme, parseTheme, themeId } from './lib/themes'
import { Shell } from './components/shell'

export function App() {
  const [themeValue, setThemeValue] = useQuery('theme')
  const [iconsValue] = useQuery('icons')
  const [page, open] = usePage()
  const theme = parseTheme(themeValue)
  const iconPack = isIconPack(iconsValue) ? iconsValue : DEFAULT_ICON_PACK
  const id = themeId(theme)

  useEffect(() => {
    applyTheme(document.documentElement, parseTheme(id)).catch(console.error)
  }, [id])

  return (
    <ExampleIconProvider pack={iconPack}>
      <TooltipProvider>
        <Shell
          page={page}
          open={open}
          theme={theme}
          setTheme={next => setThemeValue(themeId(next))}
        />
      </TooltipProvider>
    </ExampleIconProvider>
  )
}

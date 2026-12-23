import { resolveThemes } from './resolve.mjs'
import { resolveMinimalOverrides } from './variants.mjs'
import { tints } from '../scripts/tints.mjs'

/** Resolved theme snapshots embedded in the standalone WinUI assembly. */
export default function winUI3Plugin({ modeSelectors = [] } = {}) {
  return {
    name: '@dazzlabs/dazzui-ds-plugin-winui3',
    build({ tokens, outputFile }) {
      const result = resolveThemes(tokens, modeSelectors)
      outputFile('winui3/tokens.json', `${JSON.stringify(result, null, 2)}\n`)
      const minimal = resolveMinimalOverrides(tokens)
      if (
        Object.keys(minimal.light).length > 0 &&
        Object.keys(minimal.dark).length > 0
      ) {
        const darkTints = {}
        if (minimal.dark['color.surface']) {
          for (const tint of tints.slice(1)) {
            for (const state of ['normal', 'hovered', 'pressed']) {
              darkTints[`filled.content.${state}.${tint}`] =
                minimal.dark['color.surface']
            }
          }
        }
        const variants = {
          minimal: {
            light: minimal.light,
            dark: {
              ...minimal.dark,
              'control.color.tints': darkTints,
            },
          },
        }
        outputFile(
          'winui3/variants.json',
          `${JSON.stringify(variants, null, 2)}\n`
        )
      }
    },
  }
}

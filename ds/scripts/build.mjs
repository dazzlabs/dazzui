import fs from 'node:fs/promises'
import os from 'node:os'
import path from 'node:path'
import { execFile } from 'node:child_process'
import { promisify } from 'node:util'
import { loadTokens, writeFiles } from '@terrazzo/cli'
import { Logger, build, parse } from '@terrazzo/parser'
import YAML from 'yaml'
import yamlToMomoa from 'yaml-to-momoa'
import { writeOmarchyCSS } from './omarchy-css.mjs'
import config from '../terrazzo.config.mjs'
import { expandRecipes } from './recipes.mjs'
import { checkMetrics, expandThemes } from './themes.mjs'

const execFileAsync = promisify(execFile)

/**
 * Where each platform package's generated sources land.
 *
 * This package is a generator, not a dependency: a platform package holds the
 * output rather than importing it, so it builds and ships without the design
 * system being installed alongside it. `dist/` is only the staging area the
 * plugins write to on the way here.
 *
 * The distributed files are committed: what a token change does to a
 * platform is then visible in the diff rather than only after a rebuild.
 */
const TARGETS = [
  {
    package: 'dazzui-tokens (Rust)',
    dir: path.join(
      '..',
      'packages',
      'rust',
      'dazzui-tokens',
      'src',
      'generated'
    ),
    files: ['rust/theme_tokens.rs'],
  },
  {
    package: 'dazzui-mobile (HarmonyOS)',
    dir: path.join(
      '..',
      'packages',
      'arkts',
      'dazzui-mobile',
      'src',
      'main',
      'ets',
      'generated'
    ),
    files: ['harmony-mobile/DazzThemes.ets'],
  },
  {
    package: 'dazzui (HarmonyOS)',
    dir: path.join(
      '..',
      'packages',
      'arkts',
      'dazzui',
      'src',
      'main',
      'ets',
      'generated'
    ),
    files: ['harmony/ThemeData.ets'],
  },
  {
    package: 'dazzui (GTK4)',
    dir: path.join('..', 'packages', 'rust', 'dazzui-gtk4', 'src', 'generated'),
    files: ['gtk4/tokens.css', 'gtk4/themes.rs'],
  },
  {
    package: 'DazzUI (WinUI 3)',
    dir: path.join(
      '..',
      'packages',
      'csharp',
      'DazzUI',
      'src',
      'DazzUI',
      'Generated'
    ),
    files: ['winui3/tokens.json', 'winui3/variants.json'],
  },
  {
    package: 'dazzui-mobile',
    dir: path.join(
      '..',
      'packages',
      'kotlin',
      'dazzui-mobile',
      'src',
      'main',
      'kotlin',
      'dev',
      'dazzlabs',
      'dazzui',
      'mobile',
      'generated'
    ),
    files: ['compose/DazzColorSchemes.kt'],
  },
  {
    package: '@dazzlabs/dazzui',
    dir: path.join('..', 'packages', 'js', 'dazzui', 'src', 'generated'),
    files: ['style.css', 'control.css', 'runtime.ts', 'themes.ts'],
  },
  {
    package: '@dazzlabs/dazzui-html',
    dir: path.join('..', 'packages', 'js', 'dazzui-html', 'src', 'generated'),
    files: ['html/tokens.css', 'html/control.css'],
  },
  {
    package: '@dazzlabs/dazzui-mobile',
    dir: path.join('..', 'packages', 'js', 'dazzui-mobile', 'src', 'generated'),
    files: ['mobile/mobile.css', 'mobile/families.ts'],
  },
  {
    package: 'dazzui',
    dir: path.join(
      '..',
      'packages',
      'dart',
      'dazzui',
      'lib',
      'src',
      'generated'
    ),
    files: ['flutter/colors.dart', 'flutter/theme_variables.dart'],
  },
  {
    package: 'dazzui (GPUI)',
    dir: path.join('..', 'packages', 'rust', 'dazzui', 'src', 'generated'),
    files: ['gpui/theme_catalog.rs'],
  },
  {
    package: 'DazzUI',
    dir: path.join(
      '..',
      'packages',
      'swift',
      'DazzUI',
      'Sources',
      'DazzUI',
      'Generated'
    ),
    files: [
      'swiftui/Colors.swift',
      'swiftui/ThemeName.swift',
      'swiftui/ThemeFamily.swift',
      'swiftui/ThemeVariables.swift',
    ],
  },
  {
    package: 'DazzUIMobile',
    dir: path.join(
      '..',
      'packages',
      'swift',
      'DazzUIMobile',
      'Sources',
      'DazzUIMobile',
      'Theme',
      'Generated'
    ),
    files: [
      'mobile-swiftui/Colors.swift',
      'mobile-swiftui/Palette.swift',
      'mobile-swiftui/ThemeFamily.swift',
      'mobile-swiftui/NativeColorSchemes.swift',
    ],
  },
]

/**
 * What `tz build` does, done here so one step can come first.
 *
 * The token files are read exactly as the CLI reads them and handed to the
 * same `parse` and `build` it calls. The step in between is the recipe
 * table: `control.color` writes only its decisions, and `expandRecipes`
 * fills in the derived cells before the graph exists, so every plugin reads
 * the full table and none of them carries a rule of its own. Nothing is
 * written back — the expanded document lives only in this process.
 *
 * A file that is expanded is parsed from the expanded object rather than
 * from its text, so a validation error in it is reported against Terrazzo's
 * own print of that object: the same keys in the same order, just without
 * the comments. Every other file keeps its YAML, and its line numbers.
 */
async function generate() {
  const logger = new Logger()

  const sources = await loadTokens(config.tokens, { logger })
  if (!sources) {
    throw new Error('Could not load the token files terrazzo.config.mjs lists.')
  }
  const documents = []
  for (const source of sources) {
    const document = YAML.parse(source.src)
    documents.push(document)
    const expanded = expandThemes(expandRecipes(document))
    if (expanded !== document) source.src = expanded
  }
  checkMetrics(documents)

  const parsed = await parse(sources, { config, logger, yamlToMomoa })
  const result = await build(parsed.tokens, {
    sources: parsed.sources,
    config,
    logger,
  })
  writeFiles(result, { config, logger })
  console.log(`✔  ${Object.keys(parsed.tokens).length} tokens built`)
}

/**
 * The declarations the CSS plugin re-emits despite being excluded.
 *
 * `exclude` is honoured in the `:root` block but not in the theme blocks,
 * where anything aliasing a themed token is written out again — so every
 * excluded recipe leaf leaks back in there. Nothing reads them: the control
 * plugin resolves each one into a finished value beside them, and a raw
 * shade or alpha in the contract is a lever that does nothing.
 */
const LEAKED =
  /^\s*--(?:control-color-[a-z0-9-]+|focus-(?:ring|glow)-(?:shade|alpha)|control-pressed-alpha|dialog-scrim-alpha):.*\n/gm

/** Strip them, and rewrite the staged copy so the gallery reads what ships. */
async function stripLeaks(source) {
  const css = await fs.readFile(source, 'utf8')
  const cleaned = css.replace(LEAKED, '')
  if (cleaned !== css) await fs.writeFile(source, cleaned)
  return cleaned
}

async function distribute() {
  await Promise.all(
    TARGETS.map(async target => {
      const targetDir = path.join(process.cwd(), target.dir)
      await fs.mkdir(targetDir, { recursive: true })

      await Promise.all(
        target.files.map(async file => {
          const source = path.join(process.cwd(), 'dist', file)
          const dest = path.join(targetDir, path.basename(file))

          if (file === 'style.css' || file === 'html/tokens.css') {
            await fs.writeFile(dest, await stripLeaks(source))
          } else {
            await fs.copyFile(source, dest)
          }
          if (file === 'style.css' || file === 'mobile/mobile.css') {
            await writeOmarchyCSS(targetDir, path.basename(file))
          }
        })
      )
      console.log(
        `→ ${target.files.length} files to ${target.package} (${target.dir})`
      )
    })
  )
}

/**
 * The Dart files are committed formatted, so the generator has to leave them
 * the way `dart format` would — otherwise every rebuild dirties the Flutter
 * package with a formatting-only diff. The formatter is looked for on PATH
 * and then in fvm's default install; a machine with neither still builds,
 * it just leaves the formatting to whoever runs Flutter next.
 */
async function formatDart(files) {
  const win = process.platform === 'win32'
  const candidates = win
    ? [
        'dart.exe',
        'dart.bat',
        path.join(os.homedir(), 'fvm/versions/stable/bin/dart.bat'),
      ]
    : ['dart', path.join(os.homedir(), 'fvm/versions/stable/bin/dart')]
  for (const dart of candidates) {
    try {
      if (win && dart.endsWith('.bat')) {
        await execFileAsync('cmd.exe', [
          '/d',
          '/s',
          '/c',
          dart,
          'format',
          ...files,
        ])
      } else {
        await execFileAsync(dart, ['format', ...files])
      }
      return
    } catch {
      // Not this candidate — try the next.
    }
  }
  console.warn('dart not found; the generated Dart files are unformatted.')
}

/**
 * The Rust source is committed formatted for the same reason. `rustfmt` is
 * looked for on PATH; without it the file is left as the plugin wrote it.
 */
async function formatRust(files) {
  const bin = process.platform === 'win32' ? 'rustfmt.exe' : 'rustfmt'
  try {
    await execFileAsync(bin, ['--edition', '2024', ...files])
  } catch {
    console.warn('rustfmt not found; the generated Rust file is unformatted.')
  }
}

async function main() {
  await generate()
  await distribute()

  const dartFiles = TARGETS.flatMap(target =>
    target.files
      .filter(file => file.endsWith('.dart'))
      .map(file => path.join(process.cwd(), target.dir, path.basename(file)))
  )
  const rustFiles = TARGETS.flatMap(target =>
    target.files
      .filter(file => file.endsWith('.rs'))
      .map(file => path.join(process.cwd(), target.dir, path.basename(file)))
  )

  await Promise.all([
    dartFiles.length > 0 ? formatDart(dartFiles) : null,
    rustFiles.length > 0 ? formatRust(rustFiles) : null,
  ])
}

main().catch(err => {
  console.error(err)
  process.exit(1)
})

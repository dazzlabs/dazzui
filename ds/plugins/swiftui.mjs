import { tintLookup } from './tint-lookup.mjs'
import YAML from 'yaml'
import { scalingRole } from './scaling.mjs'
import { buildCatalog } from './catalog.mjs'
import { resolveMinimalColors } from './variants.mjs'

/**
 * Terrazzo plugin to generate the SwiftUI token sources.
 *
 * The Flutter plugin beside it is the model, and the two solve the same
 * problem the same way: neither platform has a cascade, so a theme cannot be
 * a block of overrides layered onto a base one at render time. Each theme is
 * instead resolved whole at build time into its own `ThemeVariables` value,
 * and a token that never moves is simply absent from it.
 *
 * Two files come out:
 *
 * - `Colors.swift` — the `base.color.*` ramps as `ColorSwatch` constants
 * - `ThemeVariables.swift` — the semantic and component layers as one struct,
 *   plus the instance per theme
 *
 * The split between a stored property and a computed one is forced rather
 * than chosen: a token whose value names another token has to read that
 * property, and a default argument in an initialiser cannot reach `self`. So
 * anything aliasing a non-`base` token becomes a computed property, which
 * follows whichever instance it is read from — that is what lets a theme
 * re-point `colorSurface` and have every recipe built on it follow without
 * the generator emitting a single line about it.
 */
class SwiftUIPlugin {
  constructor(options = {}) {
    this.modeSelectors = options.modeSelectors ?? []
    // The mobile package hands a host a family and lets the OS pick its
    // half, so it carries only the themes that come in pairs.
  }

  get name() {
    return '@dazzlabs/dazzui-ds-plugin-swiftui'
  }

  async build(context) {
    const { tokens, sources, outputFile } = context

    outputFile('swiftui/Colors.swift', generateColorsFile(tokens))
    outputFile(
      'swiftui/ThemeVariables.swift',
      generateThemeVariablesFile(tokens, sources, this.modeSelectors, true)
    )
    outputFile(
      'swiftui/ThemeName.swift',
      generateThemeNameFile(this.modeSelectors)
    )
    outputFile(
      'swiftui/ThemeFamily.swift',
      generateThemeFamilyFile(this.modeSelectors)
    )
    // The mobile package wears system controls; only colour crosses over.
    const mobileTokens = Object.fromEntries(
      Object.entries(tokens).filter(([id]) =>
        /^(base\.color\.|color\.)/.test(id)
      )
    )
    mobileTokens['native.tint-shade'] = {
      ...tokens['control.color.filled.surface.normal.shade'],
      id: 'native.tint-shade',
    }
    outputFile('mobile-swiftui/Colors.swift', generateColorsFile(tokens))
    outputFile(
      'mobile-swiftui/Palette.swift',
      generateThemeVariablesFile(mobileTokens, sources, this.modeSelectors)
        .replaceAll('ThemeVariables', 'Palette')
        .replace('The complete token set', 'The colour token set') +
        '\npublic extension Palette {\n' +
        '  /// The ds filled action colour, applied through SwiftUI tint.\n' +
        '  var accent: Color { colorPrimary[nativeTintShade] }\n}\n'
    )
    const catalog = buildCatalog(this.modeSelectors)
    const families = catalog.families.map(entry => entry.family)
    outputFile(
      'mobile-swiftui/ThemeFamily.swift',
      `import SwiftUI

${HEADER}
public enum ThemeFamily: String, CaseIterable, Sendable, Identifiable {
${families.map(family => `  case ${swiftName(family)}`).join('\n')}

  public var id: String { rawValue }

  public var displayName: String {
    switch self {
${catalog.families.map(entry => `    case .${swiftName(entry.family)}: return "${escapeSwift(entry.title)}"`).join('\n')}
    }
  }

  public func palette(for colorScheme: ColorScheme) -> Palette {
    switch self {
${families.map(family => `    case .${swiftName(family)}: return colorScheme == .dark ? .${swiftName(family)}Dark : .${swiftName(family)}Light`).join('\n')}
    }
  }
}
`
    )
  }
}

export default function swiftUIPlugin(options) {
  return new SwiftUIPlugin(options)
}

const HEADER = `// Design tokens generated from Terrazzo
// DO NOT EDIT - This file is auto-generated`

const STATES = ['normal', 'hovered', 'pressed', 'disabled']
const PALETTE_SHADE = /^color\.([^.]+)\.(\d+)$/
const BASE_RAMP_STEP = /^base\.color\.([^.]+)\.(\d+)$/
const RECIPE_LEAF =
  /^(control\.color\.[^.]+\.[^.]+)\.(normal|hovered|pressed|disabled)\.(shade|alpha|color)$/

// MARK: - Colors.swift

/** Every `base.color.<ramp>.<shade>` in the graph becomes a `ColorSwatch`. */
function generateColorsFile(tokens) {
  const ramps = new Map()

  for (const [id, token] of Object.entries(tokens)) {
    const step = BASE_RAMP_STEP.exec(id)
    if (!step || token.$type !== 'color') continue
    const [, ramp, shade] = step
    if (!ramps.has(ramp)) ramps.set(ramp, new Map())
    ramps.get(ramp).set(Number(shade), token)
  }

  const lines = [
    'import SwiftUI',
    '',
    `/// Primitive color tokens.`,
    `///`,
    `/// ${HEADER.split('\n')[1].replace('// ', '')}`,
    'public enum Colors {',
    '  /// Completely invisible.',
    '  public static let transparent = Color(argb: 0x0000_0000)',
    '',
    '  /// Completely opaque black.',
    '  public static let black = Color(argb: 0xFF00_0000)',
    '',
    '  /// Completely opaque white.',
    '  public static let white = Color(argb: 0xFFFF_FFFF)',
    '',
  ]

  for (const [ramp, shades] of [...ramps].sort()) {
    if (ramp === 'black' || ramp === 'white') continue

    lines.push(`  public static let ${swiftName(ramp)} = ColorSwatch([`)
    for (const shade of [...shades.keys()].sort((a, b) => a - b)) {
      lines.push(`    ${shade}: ${colorLiteral(shades.get(shade).$value)},`)
    }
    lines.push('  ])', '')
  }

  lines.push('}')
  return `${lines.join('\n')}\n`
}

// MARK: - ThemeVariables.swift

/**
 * Every theme the graph carries, by the name \`data-theme\` gives it — the
 * drawn families first, each light then dark, then the imported ones in
 * their files' order. Lime Light is the default: its variables are the
 * initialiser's own defaults.
 */
function generateThemeNameFile(modeSelectors) {
  const seen = [
    'lime-light',
    'lime-dark',
    ...collectThemes(modeSelectors).keys(),
  ]
  const families = [
    ...new Set(seen.map(theme => theme.replace(/-(light|dark)$/, ''))),
  ]
  const themes = families.flatMap(family =>
    ['light', 'dark']
      .map(mode => `${family}-${mode}`)
      .filter(theme => seen.includes(theme))
  )
  return `import SwiftUI

${HEADER}

/// Every theme the token graph carries, named as \`data-theme\` names it.
public enum ThemeName: String, CaseIterable, Sendable {
${themes.map(theme => `  case ${swiftName(theme)} = "${theme}"`).join('\n')}

  public var variables: ThemeVariables {
    switch self {
${themes.map(theme => `    case .${swiftName(theme)}: return .${swiftName(theme)}`).join('\n')}
    }
  }

  /// A theme's half is in its name, as it is in the stylesheet.
  public var colorScheme: ColorScheme {
    rawValue.hasSuffix("-dark") ? .dark : .light
  }
}
`
}

/**
 * Every paired theme family in the desktop token graph, with its display name,
 * group (`drawn`, `omarchy`), and light/dark
 * `ThemeName` halves.
 */
function generateThemeFamilyFile(modeSelectors) {
  const { groups, families } = buildCatalog(modeSelectors)
  const drawn = families.filter(entry => entry.group === 'drawn')

  return `import SwiftUI

${HEADER}

/// The category a \`\`ThemeFamily\`\` belongs to.
public enum ThemeGroup: String, CaseIterable, Sendable, Identifiable, Hashable {
${groups.map(group => `  case ${swiftName(group.id)} = "${group.id}"`).join('\n')}

  public var id: String { rawValue }

  public var displayName: String {
    switch self {
${groups.map(group => `    case .${swiftName(group.id)}: return "${escapeSwift(group.title)}"`).join('\n')}
    }
  }
}

/// Every paired theme family the token graph carries, each with a light and dark half.
public enum ThemeFamily: String, CaseIterable, Sendable, Identifiable, Hashable {
${families.map(entry => `  case ${swiftName(entry.family)} = "${entry.family}"`).join('\n')}

  public var id: String { rawValue }

  /// The six drawn DazzUI families.
  public static let drawn: [ThemeFamily] = [
${drawn.map(entry => `    .${swiftName(entry.family)},`).join('\n')}
  ]

  /// The imported families (Omarchy).
  public static let imported: [ThemeFamily] = allCases.filter { !$0.isDrawn }

${groups
  .map(
    group =>
      `  private static let ${swiftName(group.id)}Families: [ThemeFamily] = [\n` +
      families
        .filter(entry => entry.group === group.id)
        .map(entry => `    .${swiftName(entry.family)},`)
        .join('\n') +
      `\n  ]`
  )
  .join('\n\n')}

  public static func families(in group: ThemeGroup) -> [ThemeFamily] {
    switch group {
${groups.map(group => `    case .${swiftName(group.id)}: return ${swiftName(group.id)}Families`).join('\n')}
    }
  }

  public var group: ThemeGroup {
    switch self {
${families.map(entry => `    case .${swiftName(entry.family)}: return .${swiftName(entry.group)}`).join('\n')}
    }
  }

  public var isDrawn: Bool {
    group == .drawn
  }

  public var displayName: String {
    switch self {
${families.map(entry => `    case .${swiftName(entry.family)}: return "${escapeSwift(entry.title)}"`).join('\n')}
    }
  }

  public var light: ThemeName {
    switch self {
${families.map(entry => `    case .${swiftName(entry.family)}: return .${swiftName(entry.light)}`).join('\n')}
    }
  }

  public var dark: ThemeName {
    switch self {
${families.map(entry => `    case .${swiftName(entry.family)}: return .${swiftName(entry.dark)}`).join('\n')}
    }
  }

  public func themeName(dark: Bool) -> ThemeName {
    dark ? self.dark : self.light
  }

  public func themeName(for colorScheme: ColorScheme) -> ThemeName {
    themeName(dark: colorScheme == .dark)
  }
}

public extension ThemeName {
  /// The \`\`ThemeFamily\`\` this palette belongs to.
  var family: ThemeFamily {
    switch self {
${families
  .map(
    entry =>
      `    case .${swiftName(entry.light)}, .${swiftName(entry.dark)}: return .${swiftName(entry.family)}`
  )
  .join('\n')}
    }
  }
}
`
}

function generateThemeVariablesFile(
  tokens,
  sources,
  modeSelectors,
  systemSizing = false
) {
  const categories = categorizeTokensBySource(tokens, sources)
  const { stored, computed } = buildMembers(categories, tokens)

  const lookup = tintLookup(
    ['lime-light', ...collectThemes(modeSelectors).keys()],
    true,
    !systemSizing
  )
  if (!systemSizing)
    stored.push({ name: 'isDark', type: 'Bool', value: 'false', doc: '' })
  stored.push({
    name: 'tintProfile',
    type: 'Int',
    value: String(lookup.id('lime-light')),
    doc: '',
  })
  const params = stored.map(
    member => `    ${member.name}: ${member.type} = ${member.value}`
  )
  const storageParams = stored.map(
    member => `      ${member.name}: ${member.type}`
  )
  const storageForward = stored.map(
    member => `      ${member.name}: ${member.name}`
  )
  const storageAssignments = stored.map(
    member => `      self.${member.name} = ${member.name}`
  )
  const storageFields = stored.map(
    member => `    var ${member.name}: ${member.type}`
  )
  const storageCopyArgs = stored.map(
    member => `        ${member.name}: ${member.name}`
  )
  const properties = stored.map(
    member =>
      `${member.doc}  public var ${member.name}: ${member.type} {\n` +
      `    get { storage.${member.name} }\n` +
      `    set {\n` +
      `      ensureUnique()\n` +
      `      storage.${member.name} = newValue\n` +
      `    }\n` +
      `  }`
  )

  const cacheSection = systemSizing
    ? `
    private struct CacheState: Sendable {
      var controlColors: [ControlColors]?
      var controlMetrics: ControlMetricsTable?
    }

    #if canImport(os)
      private let cache = OSAllocatedUnfairLock(initialState: CacheState())

      func cachedControlColor(at index: Int, _ build: () -> [ControlColors]) -> ControlColors {
        if let hit = cache.withLock({ $0.controlColors?[index] }) {
          return hit
        }
        let built = build()
        return cache.withLock { state in
          if let raced = state.controlColors { return raced[index] }
          state.controlColors = built
          return built[index]
        }
      }

      func cachedControlMetrics(
        for size: ControlSize,
        _ build: () -> ControlMetricsTable
      ) -> ControlMetrics {
        if let hit = cache.withLock({ $0.controlMetrics?[size] }) {
          return hit
        }
        let built = build()
        return cache.withLock { state in
          if let raced = state.controlMetrics { return raced[size] }
          state.controlMetrics = built
          return built[size]
        }
      }

      func invalidateCache() {
        cache.withLock { state in
          state.controlColors = nil
          state.controlMetrics = nil
        }
      }
    #else
      private let cacheLock = NSLock()
      private var cacheState = CacheState()

      func cachedControlColor(at index: Int, _ build: () -> [ControlColors]) -> ControlColors {
        cacheLock.lock()
        if let hit = cacheState.controlColors?[index] {
          cacheLock.unlock()
          return hit
        }
        cacheLock.unlock()
        let built = build()
        cacheLock.lock()
        defer { cacheLock.unlock() }
        if let raced = cacheState.controlColors { return raced[index] }
        cacheState.controlColors = built
        return built[index]
      }

      func cachedControlMetrics(
        for size: ControlSize,
        _ build: () -> ControlMetricsTable
      ) -> ControlMetrics {
        cacheLock.lock()
        if let hit = cacheState.controlMetrics?[size] {
          cacheLock.unlock()
          return hit
        }
        cacheLock.unlock()
        let built = build()
        cacheLock.lock()
        defer { cacheLock.unlock() }
        if let raced = cacheState.controlMetrics { return raced[size] }
        cacheState.controlMetrics = built
        return built[size]
      }

      func invalidateCache() {
        cacheLock.lock()
        cacheState.controlColors = nil
        cacheState.controlMetrics = nil
        cacheLock.unlock()
      }
    #endif`
    : ''

  const storageEquality = systemSizing
    ? ''
    : `\n    func equals(_ other: Storage) -> Bool {\n` +
      stored
        .map(member => `      ${member.name} == other.${member.name}`)
        .join(' &&\n') +
      `\n    }`

  const structEquatable = systemSizing
    ? ''
    : `\n  public static func == (lhs: ThemeVariables, rhs: ThemeVariables) -> Bool {\n` +
      `    lhs.storage === rhs.storage || lhs.storage.equals(rhs.storage)\n` +
      `  }\n`

  const ensureUniqueBody = systemSizing
    ? `    if !isKnownUniquelyReferenced(&storage) {
      storage = storage.copy()
    } else {
      storage.invalidateCache()
    }`
    : `    if !isKnownUniquelyReferenced(&storage) {
      storage = storage.copy()
    }`

  const systemSizingProperty = systemSizing
    ? `  internal var systemSizing: SystemSizingMetrics? {
    get { storage.systemSizing }
    set {
      ensureUnique()
      storage.systemSizing = newValue
    }
  }

  internal func cachedControlColor(at index: Int, _ build: () -> [ControlColors]) -> ControlColors {
    storage.cachedControlColor(at: index, build)
  }

  internal func cachedControlMetrics(
    for size: ControlSize,
    _ build: () -> ControlMetricsTable
  ) -> ControlMetrics {
    storage.cachedControlMetrics(for: size, build)
  }

  internal var storageIdentity: ObjectIdentifier {
    ObjectIdentifier(storage)
  }
`
    : ''

  const imports = systemSizing
    ? `import Foundation\nimport SwiftUI\n#if canImport(os)\n  import os\n#endif`
    : `import SwiftUI`

  const structConformances = systemSizing ? 'Sendable' : 'Sendable, Equatable'

  return `${imports}

/// The complete token set for one theme.
///
/// ${HEADER.split('\n')[1].replace('// ', '')}
${systemSizing ? `/// Orthogonal theme variant carried alongside every theme family and appearance.\npublic enum ThemeVariant: String, CaseIterable, Sendable {\n  case tinted\n  case minimal\n}\n\n` : ''}public struct ThemeVariables: ${structConformances} {
  /// Reference-counted backing storage so passing and reading \`ThemeVariables\`
  /// through SwiftUI view bodies copies one 8-byte pointer instead of the
  /// entire token table, while preserving value semantics via copy-on-write.
  private final class Storage: @unchecked Sendable {
${systemSizing ? '    var systemSizing: SystemSizingMetrics?\n' : ''}${storageFields.join('\n')}${cacheSection}

    init(
${storageParams.join(',\n')}
    ) {
${storageAssignments.join('\n')}
    }

    func copy() -> Storage {
      let duplicate = Storage(
${storageCopyArgs.join(',\n')}
      )
${systemSizing ? '      duplicate.systemSizing = systemSizing\n' : ''}      return duplicate
    }${storageEquality}
  }

  private var storage: Storage

  private mutating func ensureUnique() {
${ensureUniqueBody}
  }
${structEquatable}
${systemSizingProperty}  public init(
${params.join(',\n')}
  ) {
    self.storage = Storage(
${storageForward.join(',\n')}
    )
  }

${properties.join('\n')}

${computed
  .map(
    member =>
      `${member.doc}  public var ${member.name}: ${member.type} { ${
        systemSizing &&
        /^control\.(small|medium|large)\.content$/.test(member.id ?? '')
          ? `systemSizing?.content(.${member.id.split('.')[1]}, design: ${member.value}) ?? ${member.value}`
          : member.value
      } }`
  )
  .join('\n')}
${lookup.method}
${systemSizing ? generateSystemSizing(stored) : ''}${systemSizing ? generateSwiftWithVariant(tokens) : ''}}
${generateThemeInstances(tokens, modeSelectors, stored, lookup)}`
}

function generateSwiftWithVariant(tokens) {
  const minimal = resolveMinimalColors(tokens)
  if (
    Object.keys(minimal.light).length === 0 ||
    Object.keys(minimal.dark).length === 0
  ) {
    return ''
  }
  const formatArgb = ([a, r, g, b]) => {
    const hex = [a, r, g, b]
      .map(v => v.toString(16).padStart(2, '0').toUpperCase())
      .join('')
    return `Color(argb: 0x${hex.slice(0, 4)}_${hex.slice(4)})`
  }
  const renderAssignments = map =>
    Object.entries(map)
      .sort(([a], [b]) => a.localeCompare(b))
      .map(
        ([id, bytes]) =>
          `      copy.${tokenIdToVarName(id)} = ${formatArgb(bytes)}`
      )
      .join('\n')

  return `
  /// Applies an orthogonal theme variant without altering accents, corners or sizing.
  public func withVariant(_ variant: ThemeVariant, colorScheme: ColorScheme) -> ThemeVariables {
    guard variant == .minimal else { return self }
    var copy = self
    if colorScheme == .dark {
${renderAssignments(minimal.dark)}
    } else {
${renderAssignments(minimal.light)}
    }
    return copy
  }
`
}

// Only dimensions scale: ratios, alpha, tracking, weights and timing stay put.
function generateSystemSizing(stored) {
  const args = stored.map(member => {
    let value = member.name
    const control = member.id?.match(/^control\.(small|medium|large)\.size$/)
    const role = scalingRole(member.id, member.tokenType)
    if (control)
      value = `metrics?.control(.${control[1]}).height ?? ${value} * scale`
    else if (role === 'corner') value = `corner(${value})`
    else if (member.type === 'TypeStyle') value += '.scaled(by: scale)'
    else if (role === 'length') value += ' * scale'
    return `      ${member.name}: ${value}`
  })
  return `
  /// Resolves runtime system metrics without changing palette or recipe data.
  internal func resolvingSystemSizing(_ metrics: SystemSizingMetrics) -> ThemeVariables {
    resized(by: metrics.bodyFontSize / bodyMedium.size, metrics: metrics, cornerScale: 1)
  }

  /// User scaling operates on the already resolved design or system table.
  internal func scaled(by factor: CGFloat) -> ThemeVariables {
    resized(by: factor, metrics: systemSizing?.scaled(by: factor), cornerScale: factor)
  }

  private func resized(
    by scale: CGFloat, metrics: SystemSizingMetrics?, cornerScale: CGFloat
  ) -> ThemeVariables {
    // Several themes also use the full-radius sentinel for ordinary roles.
    func corner(_ value: CGFloat) -> CGFloat {
      value == radiusFull ? value : value * cornerScale
    }
    var result = ThemeVariables(
${args.join(',\n')}
    )
    result.systemSizing = metrics
    return result
  }
`
}

/**
 * Split every token into a stored property or a computed one.
 *
 * The test is what the token's value *names*, not what it resolves to: a
 * value naming another semantic token has to follow that token per theme, and
 * only a computed property can. Anything else is stored, so a theme can pass
 * it to the initialiser.
 */
function buildMembers(categories, tokens) {
  const stored = []
  const computed = []
  const seen = new Set()

  const recipes = new Map()
  const ramps = collectSemanticRamps(tokens)

  for (const category of orderedCategories(categories)) {
    for (const subcategory of Object.keys(category.subcategories).sort()) {
      for (const token of category.subcategories[subcategory].tokens) {
        const { id } = token
        if (id.startsWith('base.') || seen.has(id)) continue
        seen.add(id)

        const palette = PALETTE_SHADE.exec(id)
        if (palette) {
          const ramp = ramps.get(palette[1])
          if (!ramp || ramp.emitted) continue
          ramp.emitted = true
          stored.push({
            doc: '',
            name: `color${capitalize(palette[1])}`,
            type: 'ColorSwatch',
            value: `Colors.${swiftName(ramp.base)}`,
          })
          continue
        }

        const leaf = RECIPE_LEAF.exec(id)
        if (leaf) {
          const [, base, state, part] = leaf
          if (!recipes.has(base)) recipes.set(base, { states: {}, doc: '' })
          const recipe = recipes.get(base)
          recipe.states[state] ??= {}
          recipe.states[state][part] = token
          if (!recipe.doc) recipe.doc = docComment(token)
          continue
        }

        let value = convertTokenValue(token, tokens)
        // A length a theme re-picks — a desktop's own control padding —
        // has to be stored, or the theme has no parameter to pass it to; so
        // a default that aliases a semantic step collapses to its value.
        const themed = Object.keys(token.mode ?? {}).some(mode => mode !== '.')
        // Only a step no theme moves, or the stored default goes stale.
        if (value.references && themed && value.type === 'CGFloat') {
          const ref = refId(originalOf(token))
          if (Object.keys(tokens[ref]?.mode ?? {}).some(mode => mode !== '.')) {
            throw new Error(
              `${id} carries a mode but aliases {${ref}}, which themes move ` +
                'too. State it against a base token with a mode per family, ' +
                'the way control.container.radius is.'
            )
          }
          value = { type: 'CGFloat', value: double(dimension(token.$value)) }
        }
        const member = {
          id,
          tokenType: token.$type,
          doc: docComment(token),
          name: tokenIdToVarName(id),
          type: value.type,
          value: value.value,
        }
        ;(value.references ? computed : stored).push(member)
      }
    }
  }

  for (const [base, recipe] of recipes) {
    // A recipe naming a semantic role — `{color.surface}` for the neutral
    // control, `{color.on-accent}` for what a filled one prints — reads a
    // property of this same value, which an initialiser default cannot do.
    // Such a recipe is computed; but a *shade* on it that a theme re-picks
    // (`tinted` reads 700 on paper and 300 on a dark canvas) is stored on
    // its own, so the theme has a parameter to re-point and the computed
    // descriptor reads the step this instance carries.
    if (!descriptorReferences(recipe.states)) {
      stored.push({
        doc: recipe.doc,
        name: tokenIdToVarName(base),
        type: 'ColorDescriptor',
        value: descriptorLiteral(recipe.states, tokens),
      })
      continue
    }
    const shadeNames = {}
    for (const state of STATES) {
      const shade = recipe.states[state]?.shade
      if (!shade || !movesPerTheme(shade)) continue
      const name = tokenIdToVarName(`${base}.${state}.shade`)
      shadeNames[state] = name
      stored.push({
        doc: `  /// The ramp step \`${tokenIdToVarName(base)}\` picks when ${state}; a theme re-points it.\n`,
        name,
        type: 'Int',
        value: String(shade.$value),
      })
    }
    computed.push({
      doc: recipe.doc,
      name: tokenIdToVarName(base),
      type: 'ColorDescriptor',
      value: descriptorLiteral(recipe.states, tokens, '  ', shadeNames),
    })
  }

  return { stored, computed }
}

/** Does a token take a different value under any mode? */
function movesPerTheme(token) {
  return Object.keys(token.mode ?? {}).some(mode => mode !== '.')
}

/**
 * The semantic ramps (`color.primary.*` and friends), each with the base ramp
 * it aliases. A ramp is one `ColorSwatch` property rather than eleven colors,
 * so it can only be emitted when every step points at the same base ramp.
 */
function collectSemanticRamps(tokens) {
  const ramps = new Map()

  for (const [id, token] of Object.entries(tokens)) {
    const palette = PALETTE_SHADE.exec(id)
    if (!palette) continue

    const base = BASE_RAMP_STEP.exec(refId(originalOf(token)) ?? '')
    if (!ramps.has(palette[1])) {
      ramps.set(palette[1], { base: base?.[1] ?? null, bases: new Set() })
    }
    ramps.get(palette[1]).bases.add(base?.[1] ?? null)
  }

  for (const [group, ramp] of ramps) {
    if (ramp.bases.size !== 1 || ramp.base === null) {
      console.warn(
        `Ramp color.${group} does not alias one base ramp; ` +
          'a ramp is one ColorSwatch property, so it has to move whole. ' +
          'Skipping it in the generated Swift.'
      )
      ramps.delete(group)
    }
  }

  return ramps
}

/** One `ThemeVariables` per theme, beside the Lime Light default. */
function generateThemeInstances(tokens, modeSelectors, stored, lookup) {
  const themes = collectThemes(modeSelectors)
  // Swift matches an initialiser's arguments in declaration order, so an
  // override list built in token order would not compile. Each theme's
  // overrides are collected by property name and sorted back into the order
  // the initialiser declares them.
  const declarationOrder = new Map(stored.map((member, i) => [member.name, i]))
  const ramps = collectSemanticRamps(tokens)
  const rampSizes = new Map()
  for (const id of Object.keys(tokens)) {
    const palette = PALETTE_SHADE.exec(id)
    if (palette) {
      rampSizes.set(palette[1], (rampSizes.get(palette[1]) ?? 0) + 1)
    }
  }

  const blocks = [
    `
public extension ThemeVariables {
  /// Lime Light — the default every other theme is written against.
  static let limeLight = ThemeVariables()`,
  ]

  for (const [theme, modes] of themes) {
    const overrides = []
    if (declarationOrder.has('isDark') && modes.includes('dark'))
      overrides.push({ name: 'isDark', value: 'true' })
    overrides.push({ name: 'tintProfile', value: String(lookup.id(theme)) })
    const movedRamps = new Map()
    const movedRecipes = new Map()

    for (const [id, token] of Object.entries(tokens)) {
      if (id.startsWith('base.')) continue

      const palette = PALETTE_SHADE.exec(id)
      if (palette) {
        const themed = valueForTheme(token, modes)
        if (!themed) continue
        const base = BASE_RAMP_STEP.exec(refId(originalOf(themed)) ?? '')
        if (!movedRamps.has(palette[1])) {
          movedRamps.set(palette[1], { bases: new Set(), moved: 0 })
        }
        const moved = movedRamps.get(palette[1])
        moved.bases.add(base?.[1] ?? null)
        moved.moved += 1
        continue
      }

      const leaf = RECIPE_LEAF.exec(id)
      if (leaf) {
        if (valueForTheme(token, modes)) movedRecipes.set(leaf[1], true)
        continue
      }

      const themed = valueForTheme(token, modes)
      if (!themed) continue

      const value = convertTokenValue(
        { ...token, $value: themed.$value, $originalValue: originalOf(themed) },
        tokens
      )
      if (value.references) {
        if (
          value.type !== 'CGFloat' ||
          !declarationOrder.has(tokenIdToVarName(id))
        )
          continue
        overrides.push({
          name: tokenIdToVarName(id),
          value: double(dimension(themed.$value)),
        })
        continue
      }
      overrides.push({ name: tokenIdToVarName(id), value: value.value })
    }

    for (const [group, moved] of [...movedRamps].sort()) {
      const [base] = [...moved.bases]
      if (
        moved.bases.size !== 1 ||
        base === null ||
        moved.moved !== rampSizes.get(group) ||
        !ramps.has(group)
      ) {
        console.warn(
          `Ramp color.${group} moves only part-way under "${theme}"; ` +
            'a ramp is one ColorSwatch property, so it has to move whole. ' +
            'Skipping it in the generated Swift.'
        )
        continue
      }
      overrides.push({
        name: `color${capitalize(group)}`,
        value: `Colors.${swiftName(base)}`,
      })
    }

    for (const base of [...movedRecipes.keys()].sort()) {
      const states = {}
      for (const state of STATES) {
        for (const part of ['shade', 'alpha', 'color']) {
          const token = tokens[`${base}.${state}.${part}`]
          if (!token) continue
          states[state] ??= {}
          const themed = valueForTheme(token, modes)
          states[state][part] = themed
            ? {
                ...token,
                $value: themed.$value,
                $originalValue: originalOf(themed),
              }
            : token
        }
      }
      // A recipe emitted as a computed property has no initialiser parameter
      // of its own: it reads the roles this instance already re-points. The
      // shades a theme re-picks on it are stored members, and those are
      // what move here.
      if (descriptorReferences(states)) {
        for (const state of STATES) {
          const shade = tokens[`${base}.${state}.shade`]
          const themed = shade && valueForTheme(shade, modes)
          if (!themed) continue
          overrides.push({
            name: tokenIdToVarName(`${base}.${state}.shade`),
            value: String(themed.$value),
          })
        }
        continue
      }
      overrides.push({
        name: tokenIdToVarName(base),
        value: descriptorLiteral(states, tokens, '    '),
      })
    }

    if (overrides.length === 0) continue

    overrides.sort(
      (a, b) =>
        (declarationOrder.get(a.name) ?? Infinity) -
        (declarationOrder.get(b.name) ?? Infinity)
    )

    blocks.push(`
  /// The \`${theme}\` counterpart of \`\`limeLight\`\`.
  ///
  /// Every token that moves under this theme is named here; the rest fall
  /// through to the initialiser's defaults, and the computed properties
  /// follow this instance.
  static let ${swiftName(theme)} = ThemeVariables(
${overrides.map(o => `    ${o.name}: ${o.value}`).join(',\n')}
  )`)
  }

  return `${blocks.join('\n')}\n}\n`
}

/**
 * Which modes apply to each theme, in the order they would cascade in CSS.
 *
 * Read back out of the same `modeSelectors` the stylesheets use, so the
 * platforms cannot drift: a theme selected by two modes gets both, later
 * winning, exactly as the equal-specificity CSS blocks would.
 */
function collectThemes(modeSelectors) {
  const themes = new Map()

  for (const { mode, selectors = [] } of modeSelectors) {
    for (const selector of selectors) {
      const match = /\[data-theme='([^']+)'\]/.exec(selector)
      if (!match) continue
      if (!themes.has(match[1])) themes.set(match[1], [])
      themes.get(match[1]).push(mode)
    }
  }

  return themes
}

/** The value a token takes under one theme, or undefined if it never moves. */
function valueForTheme(token, modes) {
  let picked
  for (const mode of modes) {
    if (token.mode?.[mode]) picked = token.mode[mode]
  }
  return picked
}

// MARK: - Color descriptors

function descriptorLiteral(states, tokens, indent = '  ', shadeNames = {}) {
  const params = []

  for (const state of STATES) {
    const parts = states[state]
    if (!parts) continue

    if (parts.color) {
      const value = convertTokenValue(parts.color, tokens)
      params.push(`${indent}  ${state}Color: ${value.value}`)
    }
    if (parts.shade) {
      params.push(
        `${indent}  ${state}Shade: ${shadeNames[state] ?? parts.shade.$value}`
      )
    }
    if (parts.alpha) {
      params.push(`${indent}  ${state}Opacity: ${double(parts.alpha.$value)}`)
    }
  }

  return `ColorDescriptor(\n${params.join(',\n')}\n${indent})`
}

/** Does any state of this recipe name a semantic role rather than a ramp? */
function descriptorReferences(states) {
  return STATES.some(state => {
    const color = states[state]?.color
    if (!color) return false
    const ref = refId(originalOf(color))
    return ref !== null && !ref.startsWith('base.')
  })
}

// MARK: - Value conversion

function convertTokenValue(token, tokens) {
  const original = originalOf(token)

  switch (token.$type) {
    case 'color': {
      const ref = refId(original)
      if (ref) {
        const step = BASE_RAMP_STEP.exec(ref)
        if (step) {
          return {
            type: 'Color',
            value: `Colors.${swiftName(step[1])}[${step[2]}]`,
          }
        }
        if (/^base\.color\.[^.]+$/.test(ref)) {
          return {
            type: 'Color',
            value: `Colors.${swiftName(ref.split('.')[2])}`,
          }
        }
        const palette = PALETTE_SHADE.exec(ref)
        if (palette) {
          return {
            type: 'Color',
            value: `color${capitalize(palette[1])}[${palette[2]}]`,
            references: true,
          }
        }
        return {
          type: 'Color',
          value: tokenIdToVarName(ref),
          references: true,
        }
      }
      return { type: 'Color', value: colorLiteral(token.$value) }
    }

    case 'dimension':
    case 'spacing':
    case 'fontSize':
    case 'lineHeight': {
      const ref = refId(original)
      if (ref && !ref.startsWith('base.')) {
        return {
          type: 'CGFloat',
          value: tokenIdToVarName(ref),
          references: true,
        }
      }
      return { type: 'CGFloat', value: double(dimension(token.$value)) }
    }

    case 'number': {
      const ref = refId(original)
      if (ref && !ref.startsWith('base.')) {
        const referenced = tokens[ref]
        return {
          type: referenced && isIntToken(referenced) ? 'Int' : 'CGFloat',
          value: tokenIdToVarName(ref),
          references: true,
        }
      }
      return isIntToken(token)
        ? { type: 'Int', value: String(token.$value) }
        : { type: 'CGFloat', value: double(token.$value) }
    }

    case 'fontWeight':
      return { type: 'Font.Weight', value: fontWeight(token.$value) }

    case 'fontFamily':
      return { type: '[String]', value: fontFamily(token.$value) }

    case 'duration':
      return { type: 'Double', value: double(seconds(token.$value)) }

    case 'cubicBezier': {
      const [x1, y1, x2, y2] = token.$value
      return {
        type: 'BezierCurve',
        value: `BezierCurve(${double(x1)}, ${double(y1)}, ${double(x2)}, ${double(y2)})`,
      }
    }

    case 'shadow': {
      const layers = Array.isArray(token.$value) ? token.$value : [token.$value]
      const shadows = layers.map(
        layer =>
          `TokenShadow(x: ${double(dimension(layer.offsetX))}, ` +
          `y: ${double(dimension(layer.offsetY))}, ` +
          `blur: ${double(dimension(layer.blur))}, ` +
          `spread: ${double(dimension(layer.spread))}, ` +
          `color: ${colorLiteral(layer.color)})`
      )
      return { type: '[TokenShadow]', value: `[${shadows.join(', ')}]` }
    }

    case 'typography': {
      const ref = refId(original)
      if (ref) {
        return {
          type: 'TypeStyle',
          value: tokenIdToVarName(ref),
          references: true,
        }
      }
      return {
        type: 'TypeStyle',
        value: typeStyle(original ?? token.$value, tokens),
      }
    }

    default:
      return { type: 'CGFloat', value: '0' }
  }
}

/**
 * A `TypeStyle` from a typography token.
 *
 * Every face in the graph writes its size and leading as base references, so
 * they inline to literals here; the family stack is carried whole rather than
 * collapsed to its first entry, because on Apple platforms `-apple-system`
 * is a request for the system face rather than a family that can be looked up
 * by name.
 */
function typeStyle(value, tokens) {
  const resolve = (field, fallback) => {
    const raw = value?.[field]
    const ref = refId(raw)
    const token = ref ? tokens[ref] : null
    return token?.$value ?? (ref ? fallback : (raw ?? fallback))
  }

  const size = dimension(resolve('fontSize', 13))
  const leading = dimension(resolve('lineHeight', size))
  const family = fontFamily(resolve('fontFamily', ['-apple-system']))
  const weight = fontWeight(resolve('fontWeight', 400))

  return (
    `TypeStyle(family: ${family}, size: ${double(size)}, ` +
    `weight: ${weight}, lineHeight: ${double(leading)})`
  )
}

// MARK: - Scalars

/** A `$value` that may be a number, a `12px` string, or `{value, unit}`. */
function dimension(value) {
  if (typeof value === 'number') return value
  if (typeof value === 'string') {
    const match = value.match(/^([\d.]+)(rem|em|px)?$/)
    if (match) {
      const num = parseFloat(match[1])
      return match[2] === 'rem' || match[2] === 'em' ? num * 16 : num
    }
    return 0
  }
  if (value && typeof value === 'object' && value.value !== undefined) {
    return value.unit === 'rem' || value.unit === 'em'
      ? value.value * 16
      : value.value
  }
  return 0
}

function seconds(value) {
  if (typeof value === 'object' && value?.value !== undefined) {
    return value.unit === 's' ? value.value : value.value / 1000
  }
  if (typeof value === 'string') {
    const match = value.match(/^([\d.]+)(ms|s)$/)
    if (match) {
      return match[2] === 's'
        ? parseFloat(match[1])
        : parseFloat(match[1]) / 1000
    }
  }
  return 0
}

/** Swift infers `Int` from `1`, so a `CGFloat` literal keeps its point. */
function double(value) {
  const num = Number(value)
  return Number.isInteger(num) ? `${num}.0` : String(num)
}

/**
 * A shade is an index into a ramp; an alpha named `alpha` never is. A token
 * is only an `Int` if it is one under every theme: a scale that reads `1` in
 * the base and `1.15` under Omarchy has to be stored as a `CGFloat`, or the
 * theme that moves it cannot be written down.
 */
function isIntToken(token) {
  if (typeof token.id === 'string' && token.id.toLowerCase().includes('alpha'))
    return false
  const values = [
    token.$value,
    ...Object.values(token.mode ?? {}).map(m => m?.$value ?? m),
  ]
  return values.every(
    value => value === undefined || Number.isInteger(Number(value))
  )
}

function fontWeight(value) {
  const weights = {
    100: '.ultraLight',
    200: '.thin',
    300: '.light',
    400: '.regular',
    500: '.medium',
    600: '.semibold',
    700: '.bold',
    800: '.heavy',
    900: '.black',
  }
  return weights[value] ?? '.regular'
}

function fontFamily(value) {
  const families = Array.isArray(value) ? value : [value]
  return `[${families.map(family => `"${family}"`).join(', ')}]`
}

/**
 * `Color(argb: 0xAARRGGBB)`.
 *
 * CSS writes the alpha last and Swift's literal puts it first, so the two
 * halves are swapped rather than passed through — reading the red channel as
 * the alpha turns a 7%-black hairline into a near-opaque slab.
 */
function colorLiteral(value) {
  if (typeof value === 'string' && value.startsWith('#')) {
    const hex = value.slice(1)
    if (hex.length === 3) {
      const [r, g, b] = hex
      return argb(`FF${r}${r}${g}${g}${b}${b}`)
    }
    if (hex.length === 6) return argb(`FF${hex}`)
    if (hex.length === 8) return argb(`${hex.slice(6, 8)}${hex.slice(0, 6)}`)
  }

  if (value && typeof value === 'object' && value.colorSpace) {
    // Terrazzo normalises a colour into whichever space it was written in, so
    // the space is read rather than assumed: a hex literal arrives as sRGB
    // and its components are already the channels, where running those
    // through the OKLCH conversion would read lightness off the red channel.
    const rgb =
      value.colorSpace === 'srgb'
        ? {
            r: value.components[0],
            g: value.components[1],
            b: value.components[2],
          }
        : oklchToRgb(value)

    const bytes = [
      Math.round((value.alpha ?? 1) * 255),
      Math.round(rgb.r * 255),
      Math.round(rgb.g * 255),
      Math.round(rgb.b * 255),
    ]
    return argb(
      bytes
        .map(byte => byte.toString(16).padStart(2, '0'))
        .join('')
        .toUpperCase()
    )
  }

  return argb('FF000000')
}

/** `0xAARRGGBB`, grouped the way Swift reads long hex literals. */
function argb(hex) {
  const upper = hex.toUpperCase()
  return `Color(argb: 0x${upper.slice(0, 4)}_${upper.slice(4)})`
}

function oklchToRgb(oklch) {
  const [L, C, H] = oklch.components
  const hRad = (H * Math.PI) / 180
  const a = C * Math.cos(hRad)
  const b = C * Math.sin(hRad)

  const l_ = L + 0.3963377774 * a + 0.2158037573 * b
  const m_ = L - 0.1055613458 * a - 0.0638541728 * b
  const s_ = L - 0.0894841775 * a - 1.291485548 * b

  const l = l_ * l_ * l_
  const m = m_ * m_ * m_
  const s = s_ * s_ * s_

  return {
    r: clamp(srgbGamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s)),
    g: clamp(
      srgbGamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s)
    ),
    b: clamp(srgbGamma(-0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s)),
  }
}

function srgbGamma(value) {
  return value <= 0.0031308
    ? 12.92 * value
    : 1.055 * Math.pow(value, 1 / 2.4) - 0.055
}

function clamp(value) {
  return Math.max(0, Math.min(1, value))
}

// MARK: - Names

/** `"{color.surface}"` -> `color.surface`, or null when it is not a reference. */
function refId(value) {
  if (typeof value !== 'string') return null
  const match = value.match(/^\{(.+)\}$/)
  return match ? match[1] : null
}

/**
 * What a token was *written* as, before the graph resolved it.
 *
 * Terrazzo hands this back two ways: the parsed node (`{$value, $extensions}`)
 * on a token, and the bare value on one of its modes. Both are unwrapped
 * here, because every caller wants the reference the author typed rather than
 * the colour it resolved to.
 */
function originalOf(token) {
  const original = token?.$originalValue ?? token?.originalValue
  if (original && typeof original === 'object' && '$value' in original) {
    return original.$value
  }
  return original ?? token?.$value
}

/** `control.color.filled.surface` -> `controlColorFilledSurface`. */
function tokenIdToVarName(id) {
  const words = id.split(/[.\-_\s:]+/).filter(Boolean)
  const name = words
    .map((word, index) => {
      const clean = word.replace(/[^a-zA-Z0-9]/g, '')
      if (!clean) return ''
      return index === 0
        ? clean.charAt(0).toLowerCase() + clean.slice(1)
        : capitalize(clean)
    })
    .join('')

  if (!name) return 'token'
  return /^\d/.test(name) ? `n${name}` : name
}

/** `lime-dark` -> `limeDark`, for a ramp or theme constant. */
function swiftName(name) {
  const words = name.split(/[-_\s]+/).filter(Boolean)
  return words
    .map((word, index) => (index === 0 ? word : capitalize(word)))
    .join('')
}

function capitalize(value) {
  return value.charAt(0).toUpperCase() + value.slice(1)
}

function docComment(token) {
  return token.$description ? `  /// ${token.$description}\n` : ''
}

// MARK: - Source ordering

/**
 * Group tokens by the file they were written in, so the generated struct
 * reads in the same order as `tokens/` does rather than alphabetically.
 */
function categorizeTokensBySource(tokens, sources) {
  const categories = {}
  const origin = {}

  for (const source of sources ?? []) {
    const path = String(source.filename ?? '')
      .replace(/\\/g, '/')
      .replace('file://', '')
    const index = path.lastIndexOf('/tokens/')
    if (index === -1) continue

    const parts = path.slice(index + '/tokens/'.length).split('/')
    const subcategory = parts[parts.length - 1].replace(/\.ya?ml$/, '')
    const categoryPath = parts.slice(0, -1).join('/')
    if (!categoryPath) continue

    try {
      collect(YAML.parse(source.src), '', id => {
        origin[id] = { categoryPath, subcategory }
      })
    } catch (error) {
      console.warn(`Failed to parse ${path}`, error.message)
    }
  }

  for (const [id, token] of Object.entries(tokens)) {
    const { categoryPath, subcategory } = origin[id] ?? {
      categoryPath: 'other',
      subcategory: 'uncategorized',
    }

    categories[categoryPath] ??= { subcategories: {} }
    categories[categoryPath].subcategories[subcategory] ??= { tokens: [] }
    categories[categoryPath].subcategories[subcategory].tokens.push({
      id,
      ...token,
      $originalValue: token.$originalValue ?? token.originalValue,
    })
  }

  return categories
}

function collect(node, prefix, visit) {
  for (const [key, value] of Object.entries(node ?? {})) {
    if (key.startsWith('$')) continue
    if (!value || typeof value !== 'object') continue

    const id = prefix ? `${prefix}.${key}` : key
    if (value.$value !== undefined) visit(id)
    else collect(value, id, visit)
  }
}

function orderedCategories(categories) {
  const order = ['global', 'component']
  const keys = [
    ...order.filter(key => categories[key]),
    ...Object.keys(categories).filter(
      key => !order.includes(key) && key !== 'other'
    ),
  ]
  if (categories.other) keys.push('other')
  return keys.map(key => categories[key])
}

const escapeSwift = value =>
  String(value).replace(/\\/g, '\\\\').replace(/"/g, '\\"')

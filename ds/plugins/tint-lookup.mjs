import { tintSources } from '../scripts/tints.mjs'

// Swift and Dart allow hosts to replace a ramp or role on a theme instance.
// Keep those references live. Share one lookup for themes with the same
// exceptions, retaining the unspecialized descriptor for custom controls.
export function tintLookup(names, swift, mobile = false) {
  const profiles = new Map()
  const ids = new Map()
  for (const name of names) {
    const sources = tintSources(name)
    if (!sources) continue
    if (mobile) {
      for (const key of Object.keys(sources)) {
        if (
          !/^(filled[.](surface|content)|tinted[.]content)[.]normal[.]/.test(
            key
          )
        )
          delete sources[key]
      }
    }
    const signature = JSON.stringify(sources)
    if (!profiles.has(signature)) profiles.set(signature, profiles.size + 1)
    ids.set(name, profiles.get(signature))
  }
  const lines = [
    swift
      ? '  func tintColor(_ key: String) -> Color? {'
      : '  Color? tintColor(String key) {',
    '    switch ' + (swift ? 'tintProfile' : '(tintProfile)') + ' {',
  ]
  for (const [signature, id] of profiles) {
    lines.push(
      `    case ${id}:`,
      swift ? '      switch key {' : '      switch (key) {'
    )
    for (const [key, ref] of Object.entries(JSON.parse(signature))) {
      const primitive = ref.startsWith('base.')
      const [role, shade] = ref.replace(/^(base\.)?color\./, '').split('.')
      const field = primitive
        ? 'Colors.' + role
        : 'color' + role[0].toUpperCase() + role.slice(1)
      const value = shade ? `${field}[${shade}]` : field
      lines.push(
        swift
          ? `      case "${key}": return ${value}`
          : `      case '${key}': return ${value};`
      )
    }
    lines.push(
      swift ? '      default: return nil' : '      default: return null;',
      '      }'
    )
  }
  lines.push(
    swift ? '    default: return nil' : '    default: return null;',
    '    }',
    '  }'
  )
  return { id: name => ids.get(name) ?? 0, method: lines.join('\n') }
}

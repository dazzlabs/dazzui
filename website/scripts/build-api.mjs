import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import ts from 'typescript'

const websiteDir = fileURLToPath(new URL('..', import.meta.url))
const dazzuiSrcDir = path.resolve(websiteDir, '../packages/js/dazzui/src')
const componentsDir = path.join(dazzuiSrcDir, 'components')
const outputDir = path.join(websiteDir, 'src/generated')
const outputFile = path.join(outputDir, 'component-api.json')

/** Clean JSDoc text into a single readable description string. */
function getJsDocDescription(node, sourceFile) {
  const fullText = sourceFile.getFullText()
  const ranges = ts.getLeadingCommentRanges(fullText, node.getFullStart())
  if (!ranges || ranges.length === 0) return ''
  // Find the nearest /** ... */ JSDoc comment immediately preceding the node.
  for (let i = ranges.length - 1; i >= 0; i--) {
    const range = ranges[i]
    const raw = fullText.slice(range.pos, range.end)
    if (!raw.startsWith('/**')) continue
    const cleaned = raw
      .replace(/^\/\*\*/, '')
      .replace(/\*\/$/, '')
      .split('\n')
      .map(line => line.replace(/^\s*\*\s?/, '').trim())
      .filter(line => !line.startsWith('@'))
      .join(' ')
      .replaceAll(/\s+/g, ' ')
      .trim()
    return cleaned
  }
  return ''
}

function isExported(node) {
  return Boolean(
    ts.canHaveModifiers(node) &&
    ts.getModifiers(node)?.some(mod => mod.kind === ts.SyntaxKind.ExportKeyword)
  )
}

/** Collect default values from exported React component function destructuring. */
function collectFunctionDefaults(sourceFile) {
  const defaultsByComponent = new Map()

  for (const stmt of sourceFile.statements) {
    if (!ts.isFunctionDeclaration(stmt) || !stmt.name || !isExported(stmt)) {
      continue
    }
    const compName = stmt.name.text
    const firstParam = stmt.parameters[0]
    if (!firstParam || !ts.isObjectBindingPattern(firstParam.name)) continue

    const map = new Map()
    for (const element of firstParam.name.elements) {
      if (!element.initializer) continue
      const propName = element.propertyName
        ? element.propertyName.getText(sourceFile).replaceAll(/['"]/g, '')
        : element.name.getText(sourceFile)
      const val = element.initializer
        .getText(sourceFile)
        .replaceAll(/\s+/g, ' ')
        .trim()
      if (val.length <= 48) {
        map.set(propName, val)
      }
    }
    defaultsByComponent.set(compName, map)
  }

  return defaultsByComponent
}

/** Collect exported type aliases for resolving simple union types like ButtonSize. */
function collectLocalTypeAliases(sourceFile) {
  const aliases = new Map()
  for (const stmt of sourceFile.statements) {
    if (!ts.isTypeAliasDeclaration(stmt)) continue
    const text = stmt.type.getText(sourceFile).replaceAll(/\s+/g, ' ').trim()
    if (text.length <= 120) {
      aliases.set(stmt.name.text, text)
    }
  }
  return aliases
}

function parseSourceFile(filePath, relSourcePath) {
  const content = fs.readFileSync(filePath, 'utf8')
  const sourceFile = ts.createSourceFile(
    filePath,
    content,
    ts.ScriptTarget.Latest,
    true,
    ts.ScriptKind.TSX
  )

  const defaultsByComp = collectFunctionDefaults(sourceFile)
  const localAliases = collectLocalTypeAliases(sourceFile)
  const tables = []

  for (const stmt of sourceFile.statements) {
    if (!ts.isInterfaceDeclaration(stmt) || !isExported(stmt)) continue
    const ifaceName = stmt.name.text
    if (!ifaceName.endsWith('Props')) continue

    const componentName = ifaceName.replace(/Props$/, '')
    const defaults = defaultsByComp.get(componentName) ?? new Map()
    const props = []

    for (const member of stmt.members) {
      if (!ts.isPropertySignature(member) || !member.name) continue
      const rawName = member.name.getText(sourceFile).replaceAll(/['"]/g, '')
      if (rawName === 'className' || rawName === 'style') continue

      let typeText = member.type
        ? member.type.getText(sourceFile).replaceAll(/\s+/g, ' ').trim()
        : 'unknown'

      // Expand local string-literal union aliases for instant readability.
      if (localAliases.has(typeText)) {
        const expanded = localAliases.get(typeText)
        if (expanded && !expanded.includes('import(')) {
          typeText = expanded
        }
      }

      const description = getJsDocDescription(member, sourceFile)
      const defaultValue = defaults.get(rawName) ?? null

      props.push({
        name: rawName,
        type: typeText,
        required: !member.questionToken,
        defaultValue,
        description,
      })
    }

    if (props.length > 0) {
      tables.push({
        component: componentName,
        interfaceName: ifaceName,
        sourceFile: relSourcePath,
        props,
      })
    }
  }

  return tables
}

function main() {
  const byFileId = {}

  // 1. Parse all packages/js/dazzui/src/components/*.tsx
  for (const entry of fs.readdirSync(componentsDir).sort()) {
    if (!entry.endsWith('.tsx') || entry === 'index.ts') continue
    const id = entry.replace(/\.tsx$/, '')
    const fullPath = path.join(componentsDir, entry)
    const relPath = `packages/js/dazzui/src/components/${entry}`
    const tables = parseSourceFile(fullPath, relPath)
    if (tables.length > 0) {
      byFileId[id] = tables
    }
  }

  // 2. Parse top-level optional entrypoints (dock.tsx, extras.tsx)
  for (const [storyId, fileName] of [
    ['dock-area', 'dock.tsx'],
    ['extras', 'extras.tsx'],
  ]) {
    const fullPath = path.join(dazzuiSrcDir, fileName)
    if (fs.existsSync(fullPath)) {
      const tables = parseSourceFile(
        fullPath,
        `packages/js/dazzui/src/${fileName}`
      )
      if (tables.length > 0) {
        byFileId[storyId] = tables
      }
    }
  }

  // 3. Map story IDs that share or aggregate source files
  if (byFileId['text-field']) {
    const selectTables = byFileId['text-field'].filter(t =>
      t.component.startsWith('Select')
    )
    if (selectTables.length > 0) {
      byFileId['select'] = selectTables
    }
    byFileId['text-field'] = byFileId['text-field'].filter(
      t => !t.component.startsWith('Select')
    )
  }

  if (byFileId['editable-text'] && byFileId['input-group']) {
    byFileId['editable-text'] = [
      ...byFileId['editable-text'],
      ...byFileId['input-group'],
    ]
  }

  fs.mkdirSync(outputDir, { recursive: true })
  fs.writeFileSync(outputFile, JSON.stringify(byFileId, null, 2) + '\n')

  const totalStories = Object.keys(byFileId).length
  const totalTables = Object.values(byFileId).reduce(
    (sum, list) => sum + list.length,
    0
  )
  const totalProps = Object.values(byFileId).reduce(
    (sum, list) => sum + list.reduce((acc, t) => acc + t.props.length, 0),
    0
  )
  console.log(
    `✔ Extracted component API: ${totalStories} story groups, ${totalTables} Props interfaces, ${totalProps} props`
  )
}

main()

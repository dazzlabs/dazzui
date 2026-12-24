import { spawn } from 'node:child_process'
import { createHash } from 'node:crypto'
import fsSync from 'node:fs'
import fs from 'node:fs/promises'
import os from 'node:os'
import path from 'node:path'

const CACHE_FILE = path.join(os.tmpdir(), 'dazzui-codegen-format-cache-v1.json')
const sha256 = text => createHash('sha256').update(text).digest('hex')

/**
 * Resolve a tool on PATH in Windows PATHEXT order so e.g. an FVM `dart.bat`
 * earlier in PATH wins over an older `dart.exe` later in PATH.
 */
function resolveCommand(envKey, fallback) {
  const configured = process.env[envKey]
  if (configured) return configured
  if (process.platform !== 'win32') return fallback
  const dirs = (process.env.PATH ?? '').split(path.delimiter).filter(Boolean)
  const exts = (process.env.PATHEXT ?? '.EXE;.BAT;.CMD;.COM')
    .split(';')
    .filter(Boolean)
  for (const dir of dirs) {
    for (const ext of exts) {
      const candidate = path.join(dir, fallback + ext.toLowerCase())
      if (fsSync.existsSync(candidate)) return candidate
    }
    const bare = path.join(dir, fallback)
    if (fsSync.existsSync(bare)) return bare
  }
  return fallback
}

function fingerprint(command) {
  try {
    const stat = fsSync.statSync(command)
    return `${command}:${stat.size}:${stat.mtimeMs}`
  } catch {
    return command
  }
}

function runBatch(command, args, cwd) {
  return new Promise((resolve, reject) => {
    const isBatch =
      process.platform === 'win32' && /\.(bat|cmd)$/i.test(command)
    const bin = isBatch ? (process.env.ComSpec ?? 'cmd.exe') : command
    const finalArgs = isBatch ? ['/d', '/s', '/c', command, ...args] : args
    const child = spawn(bin, finalArgs, {
      cwd,
      stdio: ['ignore', 'pipe', 'pipe'],
    })
    let stderr = ''
    child.stderr.setEncoding('utf8')
    child.stderr.on('data', chunk => {
      stderr += chunk
    })
    child.on('error', error =>
      reject(
        new Error(
          `Generated-source formatter failed: ${command}\n${error.message}`
        )
      )
    )
    child.on('close', status => {
      if (status !== 0)
        reject(
          new Error(`Generated-source formatter failed: ${command}\n${stderr}`)
        )
      else resolve()
    })
  })
}

async function readCache() {
  try {
    const raw = await fs.readFile(CACHE_FILE, 'utf8')
    const parsed = JSON.parse(raw)
    return parsed && typeof parsed === 'object' ? parsed : {}
  } catch {
    return {}
  }
}

async function writeCache(cache) {
  const temp = `${CACHE_FILE}.${process.pid}.tmp`
  try {
    await fs.writeFile(temp, JSON.stringify(cache), 'utf8')
    await fs.rename(temp, CACHE_FILE)
  } catch {
    await fs.rm(temp, { force: true }).catch(() => {})
  }
}

/**
 * Format all `.dart` files in a single `dart format` call and all `.rs` files
 * in a single `rustfmt` call (run concurrently), skipping files whose
 * pre-format content already matches the cached formatter output.
 */
export async function formatOutputs(outputs) {
  const dartItems = []
  const rustItems = []
  for (const [file, content] of outputs) {
    if (file.endsWith('.dart')) dartItems.push([file, content])
    else if (file.endsWith('.rs')) rustItems.push([file, content])
  }
  if (!dartItems.length && !rustItems.length) return

  const dartCmd = resolveCommand('DART', 'dart')
  const rustCmd = resolveCommand('RUSTFMT', 'rustfmt')
  const dartKey = `dart:${fingerprint(dartCmd)}`
  const rustKey = `rust:${fingerprint(rustCmd)}`
  const cache = await readCache()
  const dartCache = (cache[dartKey] ??= {})
  const rustCache = (cache[rustKey] ??= {})

  const dartMissed = []
  for (const [file, content] of dartItems) {
    const key = sha256(content)
    if (key in dartCache) outputs.set(file, dartCache[key])
    else dartMissed.push({ file, content, key })
  }
  const rustMissed = []
  for (const [file, content] of rustItems) {
    const key = sha256(content)
    if (key in rustCache) outputs.set(file, rustCache[key])
    else rustMissed.push({ file, content, key })
  }

  const tasks = []
  if (dartMissed.length) {
    tasks.push(
      (async () => {
        const dir = await fs.mkdtemp(path.join(os.tmpdir(), 'dazzui-dart-fmt-'))
        try {
          await Promise.all(
            dartMissed.map((item, index) =>
              fs.writeFile(
                path.join(dir, `${index}.dart`),
                item.content,
                'utf8'
              )
            )
          )
          await runBatch(
            dartCmd,
            ['format', '--output=write', '--summary=none', dir],
            dir
          )
          const formatted = await Promise.all(
            dartMissed.map((_, index) =>
              fs.readFile(path.join(dir, `${index}.dart`), 'utf8')
            )
          )
          dartMissed.forEach((item, index) => {
            const text = formatted[index].replaceAll('\r\n', '\n')
            dartCache[item.key] = text
            outputs.set(item.file, text)
          })
        } finally {
          await fs.rm(dir, { recursive: true, force: true })
        }
      })()
    )
  }

  if (rustMissed.length) {
    tasks.push(
      (async () => {
        const dir = await fs.mkdtemp(path.join(os.tmpdir(), 'dazzui-rust-fmt-'))
        try {
          // Preserve relative directory layout so `rustfmt` resolves sibling
          // `mod <story>;` declarations in `stories/mod.rs` on stable rustfmt.
          const rels = rustMissed.map(item => item.file)
          const missedSet = new Set(rels)
          const modDirs = new Set(
            rels
              .filter(rel => path.basename(rel) === 'mod.rs')
              .map(rel => path.dirname(rel))
          )
          const extraSiblings = modDirs.size
            ? rustItems.filter(
                ([file]) =>
                  !missedSet.has(file) && modDirs.has(path.dirname(file))
              )
            : []
          const allStaged = [
            ...rustMissed.map(item => [item.file, item.content]),
            ...extraSiblings,
          ]
          const dirs = new Set(
            allStaged.map(([rel]) => path.dirname(path.join(dir, rel)))
          )
          await Promise.all(
            [...dirs].map(d => fs.mkdir(d, { recursive: true }))
          )
          await Promise.all(
            allStaged.map(([rel, content]) =>
              fs.writeFile(path.join(dir, rel), content, 'utf8')
            )
          )
          // Format in bounded chunks to stay well under Windows' 32KB cmdline cap.
          const CHUNK = 150
          for (let offset = 0; offset < rels.length; offset += CHUNK) {
            await runBatch(
              rustCmd,
              [
                '--edition',
                '2024',
                '--config',
                'newline_style=Unix',
                ...rels.slice(offset, offset + CHUNK),
              ],
              dir
            )
          }
          const formatted = await Promise.all(
            rels.map(rel => fs.readFile(path.join(dir, rel), 'utf8'))
          )
          rustMissed.forEach((item, index) => {
            const text = formatted[index].replaceAll('\r\n', '\n')
            rustCache[item.key] = text
            outputs.set(item.file, text)
          })
        } finally {
          await fs.rm(dir, { recursive: true, force: true })
        }
      })()
    )
  }

  if (tasks.length) {
    await Promise.all(tasks)
    await writeCache(cache)
  }
}

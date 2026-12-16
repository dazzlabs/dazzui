export type Edge = 'left' | 'right' | 'top' | 'bottom' | 'center'
export type TabGroupNode = { tabs: string[]; active: string }
export type SplitNode = {
  axis: 'horizontal' | 'vertical'
  percent: number
  first: DockNode
  second: DockNode
}
export type DockNode = TabGroupNode | SplitNode
export interface DockLayout {
  version: 1
  root: DockNode
  bottomOpen: boolean
  bottomPercent: number
}

export function restoreDock(
  json: string,
  panels: readonly string[]
): DockLayout | null {
  const pending = new Set(panels)
  const validShare = (x: unknown) => typeof x === 'number' && x >= 15 && x <= 85
  function valid(node: unknown, depth = 0): boolean {
    if (!node || typeof node !== 'object' || depth > 32) return false
    if ('tabs' in node)
      return (
        !('axis' in node) &&
        Array.isArray(node.tabs) &&
        'active' in node &&
        node.tabs.includes(node.active) &&
        node.tabs.every(id => pending.delete(id))
      )
    return (
      'axis' in node &&
      (node.axis === 'horizontal' || node.axis === 'vertical') &&
      'percent' in node &&
      validShare(node.percent) &&
      'first' in node &&
      valid(node.first, depth + 1) &&
      'second' in node &&
      valid(node.second, depth + 1)
    )
  }
  try {
    const data = JSON.parse(json)
    return data?.version === 1 &&
      typeof data.bottomOpen === 'boolean' &&
      validShare(data.bottomPercent) &&
      valid(data.root) &&
      !pending.size
      ? data
      : null
  } catch {
    return null
  }
}

export function groups(root: DockNode): TabGroupNode[] {
  return 'tabs' in root
    ? [root]
    : [...groups(root.first), ...groups(root.second)]
}

export function dockPanel(
  root: DockNode,
  id: string,
  target: string,
  edge: Edge
): DockNode {
  const leaves = groups(root)
  if (
    id === target ||
    !leaves.some(g => g.tabs.includes(id)) ||
    !leaves.some(g => g.tabs.includes(target))
  )
    return root
  function visit(node: DockNode): DockNode | null {
    if ('axis' in node) {
      const first = visit(node.first),
        second = visit(node.second)
      return first && second ? { ...node, first, second } : (first ?? second)
    }
    const tabs = node.tabs.filter(tab => tab !== id)
    if (!tabs.length) return null
    const rest = { tabs, active: node.active === id ? tabs[0]! : node.active }
    if (!tabs.includes(target)) return rest
    if (edge === 'center') return { tabs: [...tabs, id], active: id }
    const before = edge === 'top' || edge === 'left'
    const panel = { tabs: [id], active: id }
    return {
      axis: edge === 'top' || edge === 'bottom' ? 'vertical' : 'horizontal',
      percent: 50,
      first: before ? panel : rest,
      second: before ? rest : panel,
    }
  }
  return visit(root) ?? root
}

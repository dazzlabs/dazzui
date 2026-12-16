import { useId, useState, type ReactNode } from 'react'
import { Tabs } from './components/tabs'
import { Splitter, SplitterPanel } from './components/splitter'
import {
  dockPanel,
  groups,
  type DockLayout,
  type DockNode,
  type Edge,
} from './dock-layout'
export * from './dock-layout'
export interface DockPanel {
  title: string
  content: ReactNode
}
export interface DockAreaProps {
  layout: DockLayout
  onChange: (next: DockLayout) => void
  panels: Record<string, DockPanel>
  bottom?: DockPanel
}
const edges: Edge[] = ['left', 'right', 'top', 'bottom', 'center']
function zone(x: number, y: number): Edge {
  const nearest = Math.min(x, 1 - x, y, 1 - y)
  return nearest >= 0.25
    ? 'center'
    : nearest === x
      ? 'left'
      : nearest === 1 - x
        ? 'right'
        : nearest === y
          ? 'top'
          : 'bottom'
}
/** Change the React key when replacing a saved layout to reset Splitter shares. */
export function DockArea({ layout, onChange, panels, bottom }: DockAreaProps) {
  const instance = useId()
  const [hint, setHint] = useState<{ tab: string; edge: Edge }>()
  const [source, setSource] = useState<string>()
  const move = (id: string, target: string, edge: Edge) =>
    onChange({ ...layout, root: dockPanel(layout.root, id, target, edge) })
  const targets = groups(layout.root)
  function render(node: DockNode, set: (n: DockNode) => void): ReactNode {
    if ('axis' in node)
      return (
        <Splitter
          orientation={node.axis}
          onSizesChange={s => set({ ...node, percent: s[0]! })}
        >
          <SplitterPanel minSize={15} defaultSize={node.percent}>
            {render(node.first, first => set({ ...node, first }))}
          </SplitterPanel>
          <SplitterPanel minSize={15} defaultSize={100 - node.percent}>
            {render(node.second, second => set({ ...node, second }))}
          </SplitterPanel>
        </Splitter>
      )
    const { active, tabs } = node
    const others = targets.flatMap(g =>
      g.tabs.filter(t => t !== active).slice(0, 1)
    )
    const destination = (id: string) => tabs.find(t => t !== id) ?? id
    return (
      <section
        className="dz-dock-group"
        data-zone={hint?.tab === active ? hint.edge : undefined}
        onDragOver={e => {
          if (!source) return
          e.preventDefault()
          const r = e.currentTarget.getBoundingClientRect()
          setHint({
            tab: active,
            edge: zone(
              (e.clientX - r.x) / r.width,
              (e.clientY - r.y) / r.height
            ),
          })
        }}
        onDragLeave={e => {
          if (!e.currentTarget.contains(e.relatedTarget as Node | null))
            setHint(undefined)
        }}
        onDrop={e => {
          e.preventDefault()
          if (
            source &&
            hint &&
            e.dataTransfer.getData('application/x-dazz-dock') === instance
          )
            move(source, destination(source), hint.edge)
          setHint(undefined)
          setSource(undefined)
        }}
      >
        <div className="dz-dock-head">
          <div
            draggable
            onDragStart={e => {
              e.dataTransfer.setData('application/x-dazz-dock', instance)
              setSource(active)
            }}
            onDragEnd={() => {
              setHint(undefined)
              setSource(undefined)
            }}
            className="dz-dock-strip"
          >
            <Tabs
              items={tabs.map(value => ({
                value,
                label: panels[value]!.title,
              }))}
              value={active}
              onValueChange={active => set({ ...node, active })}
            />
          </div>
          <select
            aria-label={'Move ' + panels[active]!.title}
            value=""
            disabled={!others.length}
            onChange={e => {
              const [id, edge] = JSON.parse(e.target.value)
              move(active, id, edge)
            }}
          >
            <option value="" disabled>
              ⠿
            </option>
            {others.map(id => (
              <optgroup key={id} label={panels[id]!.title}>
                {edges.map(edge => (
                  <option key={edge} value={JSON.stringify([id, edge])}>
                    {edge === 'center' ? 'Merge' : edge} · {panels[id]!.title}
                  </option>
                ))}
              </optgroup>
            ))}
          </select>
        </div>
        <div className="dz-dock-content">{panels[active]!.content}</div>
      </section>
    )
  }
  const workspace = render(layout.root, root => onChange({ ...layout, root }))
  return (
    <div className="dz-dock">
      <div className="dz-dock-main">
        {bottom && layout.bottomOpen ? (
          <Splitter
            orientation="vertical"
            onSizesChange={s => onChange({ ...layout, bottomPercent: s[1]! })}
          >
            <SplitterPanel
              minSize={15}
              defaultSize={100 - layout.bottomPercent}
            >
              {workspace}
            </SplitterPanel>
            <SplitterPanel minSize={15} defaultSize={layout.bottomPercent}>
              <div className="dz-dock-content">{bottom.content}</div>
            </SplitterPanel>
          </Splitter>
        ) : (
          workspace
        )}
      </div>
      {bottom && (
        <button
          type="button"
          aria-expanded={layout.bottomOpen}
          onClick={() =>
            onChange({ ...layout, bottomOpen: !layout.bottomOpen })
          }
        >
          {layout.bottomOpen ? '⌄' : '⌃'} {bottom.title}
        </button>
      )}
    </div>
  )
}

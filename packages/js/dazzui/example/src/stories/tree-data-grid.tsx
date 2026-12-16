import {
  Tree,
  TreeDataGrid,
  type TreeNode,
  type TreeDataGridProps,
  type TreeProps,
} from '@dazzlabs/dazzui'
import { useState } from 'react'
import type { Story } from '../lib/story'
export const portable = false

const files: TreeNode[] = [
  {
    id: 'design',
    label: 'Design',
    children: [
      { id: 'tokens', label: 'Tokens.json', meta: '12 KB' },
      { id: 'colors', label: 'Colors.css', meta: '4 KB' },
    ],
  },
  { id: 'notes', label: 'Notes.md', meta: '8 KB' },
  { id: 'archive', label: 'Archive', children: [] },
]
const many = Array.from({ length: 10000 }, (_, i) => ({
  id: String(i),
  label: 'Document ' + (i + 10001),
  meta: '1 KB',
}))
const columns: TreeDataGridProps['columns'] = [
  {
    id: 'name',
    title: 'Name',
    width: 200,
    compare: (a, b) => String(a.label).localeCompare(String(b.label)),
  },
  {
    id: 'kind',
    title: 'Kind',
    width: 104,
    cell: n => (n.children ? 'Folder' : 'File'),
  },
  {
    id: 'size',
    title: 'Size',
    width: 88,
    align: 'end',
    cell: n => n.meta ?? '—',
    compare: (a, b) =>
      parseInt(String(a.meta ?? 0)) - parseInt(String(b.meta ?? 0)),
  },
]
function Files({
  tree = false,
  large = false,
}: {
  tree?: boolean
  large?: boolean
}) {
  const [items, setItems] = useState<TreeNode[]>(large ? many : files)
  const [checked, setChecked] = useState<string[]>(['tokens'])
  function change(
    nodes: readonly TreeNode[],
    id: string,
    replace: (node: TreeNode) => TreeNode[]
  ): TreeNode[] {
    return nodes.flatMap(node =>
      node.id === id
        ? replace(node)
        : node.children
          ? [{ ...node, children: change(node.children, id, replace) }]
          : [node]
    )
  }
  const props: TreeProps = {
    items,
    defaultExpanded: ['design'],
    height: tree ? 140 : 174,
    multiple: true,
    'aria-label': 'Documents',
    onExpandedChange: ids => {
      const archive = items.find(node => node.id === 'archive')
      if (
        !ids.includes('archive') ||
        archive?.loading ||
        archive?.children?.length
      )
        return
      setItems(old => change(old, 'archive', n => [{ ...n, loading: true }]))
      setTimeout(
        () =>
          setItems(old =>
            change(old, 'archive', n => [
              {
                ...n,
                loading: false,
                children: [
                  ...(n.children ?? []),
                  { id: 'old', label: 'Notes.bak', meta: '3 KB' },
                ],
              },
            ])
          ),
        1500
      )
    },
    onRename: (id, label) =>
      setItems(old => change(old, id, n => [{ ...n, label }])),
    onMove: (id, target, position) => {
      let moved: TreeNode | undefined
      const rest = change(items, id, n => {
        moved = n
        return []
      })
      const node = moved
      if (!node) return
      setItems(
        change(rest, target, n =>
          position === 'inside'
            ? [{ ...n, children: [...(n.children ?? []), node] }]
            : position === 'before'
              ? [node, n]
              : [n, node]
        )
      )
    },
  }
  return (
    <div style={{ width: tree ? 270 : 394, maxWidth: '100%' }}>
      {tree ? (
        <Tree {...props} checked={checked} onCheckedChange={setChecked} />
      ) : (
        <TreeDataGrid {...props} columns={columns} />
      )}
    </div>
  )
}
const story: Story = {
  id: 'tree-data-grid',
  name: 'TreeDataGrid',
  summary: 'Explore a hierarchy while comparing aligned columns.',
  Preview: Files,
  examples: [
    {
      title: 'Outline',
      note: 'Sort a column, drag its divider, or use the arrows to explore. F2 renames a file. Drag onto a folder or between siblings.',
      Demo: Files,
    },
    {
      title: 'Tree with checkboxes',
      note: 'Check a folder to include its children. Expand Archive to fetch a file.',
      Demo: () => <Files tree />,
    },
    { title: '10,000 documents', Demo: () => <Files large /> },
  ],
}
export default story

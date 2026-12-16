import {
  ChevronRight12Regular,
  ChevronUp12Regular,
  ChevronDown12Regular,
  Dismiss12Regular,
} from '@fluentui/react-icons'
import { useState } from 'react'
import { Button } from './button'
import { IconButton } from './icon-button'
import { TextField } from './text-field'
import { Toggle } from './toggle'

export interface FindReplaceState {
  query: string
  replacement: string
  expanded: boolean
  matchCase: boolean
  wholeWord: boolean
  regex: boolean
}

export type FindReplaceAction =
  | 'next'
  | 'previous'
  | 'replace'
  | 'replaceAll'
  | 'close'

export interface FindReplaceBarProps {
  value?: FindReplaceState
  defaultValue?: Partial<FindReplaceState>
  onValueChange?: (value: FindReplaceState) => void
  /** One-based index supplied by the match engine. */
  current?: number
  total?: number
  onAction: (action: FindReplaceAction, value: FindReplaceState) => void
  /** Anchor to the nearest positioned ancestor. */
  contained?: boolean
  autoFocus?: boolean
}

export function FindReplaceBar({
  value,
  defaultValue,
  onValueChange,
  current = 1,
  total = 0,
  onAction,
  contained = false,
  autoFocus = false,
}: FindReplaceBarProps) {
  const [own, setOwn] = useState<FindReplaceState>({
    query: '',
    replacement: '',
    expanded: false,
    matchCase: false,
    wholeWord: false,
    regex: false,
    ...defaultValue,
  })
  const state = value ?? own
  const update = (patch: Partial<FindReplaceState>) => {
    const next = { ...state, ...patch }
    if (!value) setOwn(next)
    onValueChange?.(next)
  }
  const canAct = !!state.query && total > 0
  const option = (
    key: 'matchCase' | 'wholeWord' | 'regex',
    text: string,
    label: string
  ) => (
    <Toggle
      size="small"
      label={label}
      tint="primary"
      pressed={state[key]}
      onPressedChange={pressed => update({ [key]: pressed })}
    >
      {text}
    </Toggle>
  )
  return (
    <div
      className="dz-popup dz-find-replace-bar"
      data-contained={contained || undefined}
      role="search"
      aria-label="Find and replace"
      onKeyDown={e => {
        if (e.nativeEvent.isComposing || e.defaultPrevented) return
        if (e.key === 'Escape') {
          e.preventDefault()
          e.stopPropagation()
          onAction('close', state)
        } else if (e.key === 'Enter' && e.target instanceof HTMLInputElement) {
          e.preventDefault()
          if (canAct)
            onAction(
              e.target.name === 'replacement'
                ? 'replace'
                : e.shiftKey
                  ? 'previous'
                  : 'next',
              state
            )
        }
      }}
    >
      <div>
        <IconButton
          label="Toggle replace"
          size="small"
          aria-expanded={state.expanded}
          onClick={() => update({ expanded: !state.expanded })}
        >
          {state.expanded ? (
            <ChevronDown12Regular />
          ) : (
            <ChevronRight12Regular />
          )}
        </IconButton>
        <TextField
          size="small"
          autoFocus={autoFocus}
          aria-label="Find"
          placeholder="Find"
          value={state.query}
          onChange={e => update({ query: e.target.value })}
        />
        <span role="status">
          {state.query ? (canAct ? current + ' / ' + total : 'No results') : ''}
        </span>
        {option('matchCase', 'Aa', 'Match case')}
        {option('wholeWord', 'ab', 'Whole word')}
        {option('regex', '.*', 'Regular expression')}
        <IconButton
          label="Previous match"
          size="small"
          disabled={!canAct}
          onClick={() => onAction('previous', state)}
        >
          <ChevronUp12Regular />
        </IconButton>
        <IconButton
          label="Next match"
          size="small"
          disabled={!canAct}
          onClick={() => onAction('next', state)}
        >
          <ChevronDown12Regular />
        </IconButton>
        <IconButton
          label="Close"
          size="small"
          onClick={() => onAction('close', state)}
        >
          <Dismiss12Regular />
        </IconButton>
      </div>
      {state.expanded && (
        <div>
          <TextField
            size="small"
            name="replacement"
            aria-label="Replace"
            placeholder="Replace"
            value={state.replacement}
            onChange={e => update({ replacement: e.target.value })}
          />
          <Button
            size="small"
            type="button"
            disabled={!canAct}
            onClick={() => onAction('replace', state)}
          >
            Replace
          </Button>
          <Button
            size="small"
            type="button"
            disabled={!canAct}
            onClick={() => onAction('replaceAll', state)}
          >
            Replace all
          </Button>
        </div>
      )}
    </div>
  )
}

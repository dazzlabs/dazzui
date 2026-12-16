import { ScrollArea as Area } from '@base-ui/react/scroll-area'
import type { ComponentPropsWithoutRef, Ref } from 'react'
import { cx } from '../lib/cx'

export interface ScrollAreaProps extends ComponentPropsWithoutRef<'div'> {
  axis?: 'vertical' | 'horizontal' | 'both'
  /** Keep overflowing tracks visible when the pointer leaves. */
  alwaysShow?: boolean
  fadeEdges?: boolean
  viewportRef?: Ref<HTMLDivElement>
}

/** Give the root a bounded height and/or width. Scroll events belong to the viewport. */
export function ScrollArea({
  axis = 'vertical',
  alwaysShow,
  fadeEdges,
  viewportRef,
  className,
  children,
  onScroll,
  'aria-label': label,
  'aria-labelledby': labelledBy,
  ...props
}: ScrollAreaProps) {
  return (
    <Area.Root
      {...props}
      className={cx('dz-scroll-area', className)}
      data-always-show={alwaysShow || undefined}
      data-fade={fadeEdges || undefined}
    >
      <Area.Viewport
        className="dz-scroll-area__viewport"
        ref={viewportRef}
        role={label || labelledBy ? 'region' : undefined}
        aria-label={label}
        aria-labelledby={labelledBy}
        onScroll={onScroll}
        style={{
          overflowX: axis === 'vertical' ? 'hidden' : 'auto',
          overflowY: axis === 'horizontal' ? 'hidden' : 'auto',
        }}
      >
        <Area.Content style={axis === 'vertical' ? { minWidth: 0 } : undefined}>
          {children}
        </Area.Content>
      </Area.Viewport>
      {(['horizontal', 'vertical'] as const).map(
        direction =>
          (axis === 'both' || axis === direction) && (
            <Area.Scrollbar
              key={direction}
              orientation={direction}
              className="dz-scroll-area__track"
            >
              <Area.Thumb className="dz-scroll-area__thumb" />
            </Area.Scrollbar>
          )
      )}
      {axis === 'both' && <Area.Corner />}
    </Area.Root>
  )
}

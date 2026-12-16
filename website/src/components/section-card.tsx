import { Card, CardHeader, type CardProps } from '@dazzlabs/dazzui'
import type { ReactNode } from 'react'
import { cn } from '@/lib/cn'

export function SectionCard({
  title,
  description,
  icon,
  actions,
  className,
  children,
  ...props
}: Omit<CardProps, 'title'> & {
  title?: ReactNode
  description?: ReactNode
  icon?: ReactNode
  actions?: ReactNode
}) {
  const headingTitle =
    title && icon ? (
      <span className="inline-flex items-center gap-2">
        {icon}
        {title}
      </span>
    ) : (
      title
    )

  return (
    <Card size="large" className={cn('min-w-0', className)} {...props}>
      {(title || description || actions) && (
        <CardHeader
          title={headingTitle}
          description={description}
          actions={actions}
        />
      )}
      {children}
    </Card>
  )
}

import type { ReactNode } from 'react'
import { Container } from './container'

export function SubpageHeader({
  eyebrow,
  title,
  description,
  children,
}: {
  eyebrow: string
  title: string
  description: string
  children?: ReactNode
}) {
  return (
    <section className="py-10 md:pt-16 md:pb-16">
      <Container className="flex max-w-3xl flex-col items-center text-center">
        <p className="text-sm font-semibold tracking-wide text-accent-text uppercase">
          {eyebrow}
        </p>
        <h1 className="mt-3 text-4xl font-bold tracking-tight md:text-5xl">
          {title}
        </h1>
        <p className="mt-5 max-w-2xl text-lg text-fg-tertiary md:text-xl">
          {description}
        </p>
        {children && (
          <div className="mt-5 text-sm text-fg-tertiary">{children}</div>
        )}
      </Container>
    </section>
  )
}

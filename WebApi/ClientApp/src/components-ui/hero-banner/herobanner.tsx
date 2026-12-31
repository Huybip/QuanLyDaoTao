import type { ReactNode } from 'react'

export function HeroBanner({
  tieuDe,
  moTa,
  children,
}: {
  tieuDe: string
  moTa?: string
  children?: ReactNode
}) {
  return (
    <section className="ui-hero">
      <div>
        <h1>{tieuDe}</h1>
        {moTa && <p>{moTa}</p>}
      </div>
      {children && <div className="ui-hero-actions">{children}</div>}
    </section>
  )
}

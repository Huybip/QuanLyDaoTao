import type { ReactNode } from 'react'

export function BieuDo({
  tieuDe,
  moTa,
  children,
}: {
  tieuDe: string
  moTa?: string
  children: ReactNode
}) {
  return (
    <figure className="ui-chart">
      <figcaption>
        <strong>{tieuDe}</strong>
        {moTa && <span>{moTa}</span>}
      </figcaption>
      <div className="ui-chart-content">{children}</div>
    </figure>
  )
}

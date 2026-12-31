import type { ReactNode } from 'react'

export function PageCaption({
  tieuDe,
  moTa,
  breadcrumb,
  children,
}: {
  tieuDe: string
  moTa?: string
  breadcrumb?: ReactNode
  children?: ReactNode
}) {
  return (
    <header className="ui-page-caption">
      <div className="ui-page-caption-main">
        {breadcrumb && <div className="ui-page-breadcrumb">{breadcrumb}</div>}
        <h1>{tieuDe}</h1>
        {moTa && <p>{moTa}</p>}
      </div>
      {children && <div className="ui-page-caption-actions">{children}</div>}
    </header>
  )
}

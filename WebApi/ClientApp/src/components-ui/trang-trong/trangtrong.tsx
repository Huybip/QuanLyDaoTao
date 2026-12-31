import type { ReactNode } from 'react'

export function TrangTrong({
  tieuDe = 'Chưa có dữ liệu',
  moTa,
  children,
}: {
  tieuDe?: string
  moTa?: string
  children?: ReactNode
}) {
  return (
    <section className="ui-empty" role="status">
      <span className="ui-empty-mark" aria-hidden="true">—</span>
      <h2>{tieuDe}</h2>
      {moTa && <p>{moTa}</p>}
      {children && <div className="ui-empty-actions">{children}</div>}
    </section>
  )
}

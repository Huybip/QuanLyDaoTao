import type { ReactNode } from 'react'

export function HuongDanTuongTac({
  tieuDe = 'Hướng dẫn',
  children,
}: {
  tieuDe?: string
  children: ReactNode
}) {
  return (
    <aside className="ui-guide">
      <strong>{tieuDe}</strong>
      <div>{children}</div>
    </aside>
  )
}

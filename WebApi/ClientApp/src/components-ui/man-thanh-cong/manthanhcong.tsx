import type { ReactNode } from 'react'

export function ManThanhCong({
  children,
  onDong,
}: {
  children: ReactNode
  onDong?: () => void
}) {
  return (
    <div className="ui-success" role="status" aria-live="polite">
      <span>{children}</span>
      {onDong && <button type="button" className="ui-success-dismiss" aria-label="Đóng thông báo" onClick={onDong}>×</button>}
    </div>
  )
}

import type { ReactNode } from 'react'

export function KhoiLoi({
  tieuDe = 'Không thể tải dữ liệu',
  noiDung,
  onThuLai,
  dangThuLai = false,
}: {
  tieuDe?: string
  noiDung: ReactNode
  onThuLai?: () => void
  dangThuLai?: boolean
}) {
  return (
    <section className="ui-error-panel" role="alert">
      <strong>{tieuDe}</strong>
      <div>{noiDung}</div>
      {onThuLai && <button type="button" className="ui-button ui-button-vien ui-button-nho" disabled={dangThuLai} onClick={onThuLai}>
        {dangThuLai ? 'Đang thử lại...' : 'Thử lại'}
      </button>}
    </section>
  )
}

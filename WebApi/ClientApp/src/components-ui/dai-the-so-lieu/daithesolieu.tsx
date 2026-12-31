import type { ReactNode } from 'react'

export function DaiTheSoLieu({
  nhan,
  giaTri,
  chiTiet,
  bieuTuong,
  bienThe = 'xanh',
}: {
  nhan: string
  giaTri: ReactNode
  chiTiet?: string
  bieuTuong?: ReactNode
  bienThe?: 'xanh' | 'tim' | 'xanh-la' | 'cam' | 'do'
}) {
  return (
    <section className={`ui-stat-card ui-stat-${bienThe}`} aria-label={nhan}>
      <div className="ui-stat-top">
        <span>{nhan}</span>
        {bieuTuong && <span className="ui-stat-icon" aria-hidden="true">{bieuTuong}</span>}
      </div>
      <strong className="ui-stat-value">{giaTri}</strong>
      {chiTiet && <span className="ui-stat-detail">{chiTiet}</span>}
    </section>
  )
}

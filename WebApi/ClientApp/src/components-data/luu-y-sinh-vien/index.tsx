import type { ReactNode } from 'react'

export function LuuYSinhVien({
  noiDung,
  tieuDe = 'Lưu ý',
  loai = 'thong-tin',
}: {
  noiDung: ReactNode
  tieuDe?: string
  loai?: 'thong-tin' | 'can-chu-y'
}) {
  return (
    <aside className={`cd-luu-y${loai === 'can-chu-y' ? ' cd-luu-y-can-chu-y' : ''}`} aria-label={tieuDe}>
      <span className="cd-luu-y-tieu-de">{tieuDe}</span>
      <div>{noiDung}</div>
    </aside>
  )
}

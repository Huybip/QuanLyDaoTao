import { useEffect, useId, useRef, type ReactNode } from 'react'
import type { SinhVien } from '../../api/sinhVienApi'
import { TRANG_THAI_SINH_VIEN } from '../types'

export function ModalDrilldownSinhVien({
  mo,
  sinhVien,
  onDong,
  children,
}: {
  mo: boolean
  sinhVien: SinhVien | null
  onDong: () => void
  children?: ReactNode
}) {
  const tieuDeId = useId()
  const khungRef = useRef<HTMLElement>(null)

  useEffect(() => {
    if (!mo || !sinhVien) return

    const overflowCu = document.body.style.overflow
    document.body.style.overflow = 'hidden'
    khungRef.current?.focus()
    function dongBangEscape(e: KeyboardEvent) {
      if (e.key === 'Escape') onDong()
    }
    document.addEventListener('keydown', dongBangEscape)
    return () => {
      document.body.style.overflow = overflowCu
      document.removeEventListener('keydown', dongBangEscape)
    }
  }, [mo, sinhVien, onDong])

  if (!mo || !sinhVien) return null

  return (
    <div
      className="cd-modal-phu"
      onMouseDown={e => {
        if (e.target === e.currentTarget) onDong()
      }}
    >
      <section
        ref={khungRef}
        className="cd-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby={tieuDeId}
        tabIndex={-1}
      >
        <header className="cd-modal-dau">
          <h2 id={tieuDeId}>Thông tin sinh viên</h2>
          <button type="button" className="cd-modal-dong" onClick={onDong}>Đóng</button>
        </header>
        <dl className="cd-modal-thong-tin">
          <div><dt>Họ tên</dt><dd>{sinhVien.ho_ten}</dd></div>
          <div><dt>Mã sinh viên</dt><dd>{sinhVien.ma_sv}</dd></div>
          <div><dt>Lớp hành chính</dt><dd>{sinhVien.ma_lop}</dd></div>
          <div><dt>Ngành</dt><dd>{sinhVien.ten_nganh}</dd></div>
          <div><dt>Khóa</dt><dd>K{sinhVien.khoa_hoc}</dd></div>
          <div><dt>Cố vấn học tập</dt><dd>{sinhVien.ten_co_van ?? 'Chưa có'}</dd></div>
          <div><dt>Trạng thái</dt><dd>{TRANG_THAI_SINH_VIEN[sinhVien.trang_thai] ?? sinhVien.trang_thai}</dd></div>
        </dl>
        {children}
      </section>
    </div>
  )
}

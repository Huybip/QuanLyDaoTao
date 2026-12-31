import type { Lop } from '../../api/sinhVienApi'

export function DuongDanLop({ lop }: { lop: Pick<Lop, 'ma' | 'ten' | 'ten_nganh' | 'khoa_hoc'> }) {
  const cacMuc = [`Khóa ${lop.khoa_hoc}`, lop.ten_nganh, lop.ma].filter(Boolean)

  return (
    <nav className="cd-duong-dan-lop" aria-label={`Lớp ${lop.ma} - ${lop.ten}`}>
      {cacMuc.map((muc, index) => (
        <span
          key={`${muc}-${index}`}
          className={index === cacMuc.length - 1 ? 'cd-duong-dan-lop-hien-tai' : undefined}
        >
          {index > 0 && <span aria-hidden="true">›</span>}
          {muc}
        </span>
      ))}
    </nav>
  )
}

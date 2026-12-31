import type { SinhVien } from '../../api/sinhVienApi'
import { NhanDuLieu } from '../NhanDuLieu'
import { TRANG_THAI_SINH_VIEN, type DoUuTienNhan } from '../types'

const doUuTienTheoTrangThai: Record<string, DoUuTienNhan> = {
  DANG_HOC: 'thong-tin',
  BAO_LUU: 'luu-y',
  THOI_HOC: 'nguy-hiem',
  TOT_NGHIEP: 'thanh-cong',
} as const

export function OSinhVien({
  sinhVien,
  onClick,
}: {
  sinhVien: SinhVien
  onClick?: () => void
}) {
  const trangThai = TRANG_THAI_SINH_VIEN[sinhVien.trang_thai] ?? sinhVien.trang_thai
  const doUuTien = doUuTienTheoTrangThai[sinhVien.trang_thai] ?? 'trung-tinh'
  const noiDung = (
    <>
      <span className="cd-o-sinh-vien-dau">
        <span>
          <h3>{sinhVien.ho_ten}</h3>
          <p>{sinhVien.ma_sv}</p>
        </span>
        <NhanDuLieu doUuTien={doUuTien}>{trangThai}</NhanDuLieu>
      </span>
      <span className="cd-o-sinh-vien-chi-tiet">
        <span>{sinhVien.ma_lop}</span>
        <span>{sinhVien.ten_nganh}</span>
        <span>Khóa {sinhVien.khoa_hoc}</span>
        <span>Cố vấn: {sinhVien.ten_co_van ?? 'Chưa có'}</span>
      </span>
    </>
  )

  return onClick
    ? <button type="button" className="cd-o-sinh-vien" onClick={onClick}>{noiDung}</button>
    : <article className="cd-o-sinh-vien">{noiDung}</article>
}

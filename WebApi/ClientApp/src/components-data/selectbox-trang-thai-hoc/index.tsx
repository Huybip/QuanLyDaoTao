import { ChonDuLieu } from '../ChonDuLieu'
import { TRANG_THAI_SINH_VIEN } from '../types'

export function SelectboxTrangThaiHoc({
  giaTri,
  onChange,
  nhan = 'Trạng thái học',
  disabled = false,
}: {
  giaTri: string
  onChange: (trangThai: string) => void
  nhan?: string
  disabled?: boolean
}) {
  const danhSach = Object.entries(TRANG_THAI_SINH_VIEN)
    .map(([value, label]) => ({ value, label }))

  return (
    <ChonDuLieu
      ariaLabel={nhan}
      nhan={nhan}
      giaTri={giaTri}
      danhSach={danhSach}
      onChange={onChange}
      placeholder="Chọn trạng thái"
      disabled={disabled}
    />
  )
}

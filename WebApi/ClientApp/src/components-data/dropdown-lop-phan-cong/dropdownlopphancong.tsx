import { ChonDuLieu } from '../ChonDuLieu'
import type { Lop } from '../../api/sinhVienApi'

export function DropdownLopPhanCong({
  danhSach,
  giaTri,
  onChange,
  disabled = false,
}: {
  danhSach: readonly Pick<Lop, 'id' | 'ma' | 'ten'>[]
  giaTri: string
  onChange: (lopId: string) => void
  disabled?: boolean
}) {
  return (
    <ChonDuLieu
      ariaLabel="Lớp phân công"
      nhan="Lớp phân công"
      giaTri={giaTri}
      danhSach={danhSach.map(lop => ({ value: String(lop.id), label: `${lop.ma} - ${lop.ten}` }))}
      onChange={onChange}
      placeholder="Chọn lớp"
      disabled={disabled}
    />
  )
}

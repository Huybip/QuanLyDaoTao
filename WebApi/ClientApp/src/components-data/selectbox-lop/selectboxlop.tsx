import { ChonDuLieu } from '../ChonDuLieu'
import type { Lop } from '../../api/sinhVienApi'

export function SelectboxLop({
  danhSach,
  giaTri,
  onChange,
  nhan = 'Lớp',
  disabled = false,
}: {
  danhSach: readonly Pick<Lop, 'id' | 'ma' | 'ten'>[]
  giaTri: string
  onChange: (lopId: string) => void
  nhan?: string
  disabled?: boolean
}) {
  return (
    <ChonDuLieu
      ariaLabel={nhan}
      nhan={nhan}
      giaTri={giaTri}
      danhSach={danhSach.map(lop => ({ value: String(lop.id), label: `${lop.ma} - ${lop.ten}` }))}
      onChange={onChange}
      placeholder="Chọn lớp"
      disabled={disabled}
    />
  )
}

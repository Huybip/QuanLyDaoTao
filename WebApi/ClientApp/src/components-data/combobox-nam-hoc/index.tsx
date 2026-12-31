import { ChonDuLieu } from '../ChonDuLieu'
import type { LuaChonDuLieu } from '../types'

export function ComboboxNamHoc({
  danhSach,
  giaTri,
  onChange,
  nhan = 'Năm học',
  disabled = false,
}: {
  danhSach: readonly LuaChonDuLieu[]
  giaTri: string
  onChange: (namHoc: string) => void
  nhan?: string
  disabled?: boolean
}) {
  return (
    <ChonDuLieu
      ariaLabel={nhan}
      nhan={nhan}
      giaTri={giaTri}
      danhSach={danhSach}
      onChange={onChange}
      placeholder="Chọn năm học"
      disabled={disabled}
    />
  )
}

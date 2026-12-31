import { ChonDuLieu } from '../ChonDuLieu'
import type { LuaChonDuLieu } from '../types'

export function ComboboxKhoa({
  danhSach,
  giaTri,
  onChange,
  nhan = 'Khoa',
  disabled = false,
}: {
  danhSach: readonly LuaChonDuLieu[]
  giaTri: string
  onChange: (khoa: string) => void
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
      placeholder="Chọn khoa"
      disabled={disabled}
    />
  )
}

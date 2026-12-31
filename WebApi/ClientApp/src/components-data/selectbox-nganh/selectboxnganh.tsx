import { ChonDuLieu } from '../ChonDuLieu'
import type { LuaChonDuLieu } from '../types'

export function SelectboxNganh({
  danhSach,
  giaTri,
  onChange,
  nhan = 'Ngành',
  disabled = false,
}: {
  danhSach: readonly LuaChonDuLieu[]
  giaTri: string
  onChange: (nganh: string) => void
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
      placeholder="Chọn ngành"
      disabled={disabled}
    />
  )
}

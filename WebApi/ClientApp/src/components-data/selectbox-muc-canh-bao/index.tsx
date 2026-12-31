import { ChonDuLieu } from '../ChonDuLieu'
import type { LuaChonDuLieu } from '../types'

export function SelectboxMucCanhBao({
  danhSach,
  giaTri,
  onChange,
  nhan = 'Mức cảnh báo',
  disabled = false,
}: {
  danhSach: readonly LuaChonDuLieu[]
  giaTri: string
  onChange: (muc: string) => void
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
      placeholder="Tất cả mức cảnh báo"
      disabled={disabled}
    />
  )
}

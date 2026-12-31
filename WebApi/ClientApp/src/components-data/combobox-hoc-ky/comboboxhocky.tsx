import { ChonDuLieu } from '../ChonDuLieu'

export function ComboboxHocKy({
  danhSach,
  giaTri,
  onChange,
  nhan = 'Học kỳ',
  disabled = false,
}: {
  danhSach: readonly string[]
  giaTri: string
  onChange: (hocKy: string) => void
  nhan?: string
  disabled?: boolean
}) {
  return (
    <ChonDuLieu
      ariaLabel={nhan}
      nhan={nhan}
      giaTri={giaTri}
      danhSach={danhSach.map(hocKy => ({ value: hocKy, label: hocKy }))}
      onChange={onChange}
      placeholder="Chọn học kỳ"
      disabled={disabled}
    />
  )
}

import { ChonDuLieu } from '../ChonDuLieu'

export function SelectboxKhoaHoc({
  danhSach,
  giaTri,
  onChange,
  nhan = 'Khóa học',
  disabled = false,
}: {
  danhSach: readonly number[]
  giaTri: string
  onChange: (khoaHoc: string) => void
  nhan?: string
  disabled?: boolean
}) {
  return (
    <ChonDuLieu
      ariaLabel={nhan}
      nhan={nhan}
      giaTri={giaTri}
      danhSach={danhSach.map(khoaHoc => ({ value: String(khoaHoc), label: `K${khoaHoc}` }))}
      onChange={onChange}
      placeholder="Chọn khóa"
      disabled={disabled}
    />
  )
}

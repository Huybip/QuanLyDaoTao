import { DateInput } from '../date-input/dateinput'

export function ONhapNgay({
  nhan,
  giaTri,
  onChange,
  disabled = false,
}: {
  nhan: string
  giaTri: string
  onChange: (ngay: string) => void
  disabled?: boolean
}) {
  return (
    <DateInput
      nhan={nhan}
      value={giaTri}
      onChange={e => onChange(e.target.value)}
      disabled={disabled}
    />
  )
}

import { DateInput } from '../date-input/dateinput'

export function BoLocNgay({
  tuNgay,
  denNgay,
  onChangeTuNgay,
  onChangeDenNgay,
  nhan = 'Khoảng ngày',
  disabled = false,
}: {
  tuNgay: string
  denNgay: string
  onChangeTuNgay: (value: string) => void
  onChangeDenNgay: (value: string) => void
  nhan?: string
  disabled?: boolean
}) {
  return (
    <fieldset className="ui-date-range" disabled={disabled}>
      <legend>{nhan}</legend>
      <DateInput nhan="Từ ngày" value={tuNgay} onChange={e => onChangeTuNgay(e.target.value)} />
      <DateInput nhan="Đến ngày" value={denNgay} min={tuNgay || undefined} onChange={e => onChangeDenNgay(e.target.value)} />
    </fieldset>
  )
}

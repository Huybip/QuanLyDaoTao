import { useId } from 'react'
import type { LuaChonDuLieu } from './types'

export type ChonDuLieuProps = {
  ariaLabel: string
  danhSach: readonly LuaChonDuLieu[]
  giaTri: string
  onChange: (giaTri: string) => void
  nhan?: string
  placeholder?: string
  disabled?: boolean
  required?: boolean
  name?: string
}

export function ChonDuLieu({
  ariaLabel,
  danhSach,
  giaTri,
  onChange,
  nhan,
  placeholder = 'Chọn...',
  disabled = false,
  required = false,
  name,
}: ChonDuLieuProps) {
  const id = useId()
  const select = (
    <select
      id={id}
      name={name}
      className="cd-select"
      aria-label={nhan ? undefined : ariaLabel}
      value={giaTri}
      onChange={e => onChange(e.target.value)}
      disabled={disabled || danhSach.length === 0}
      required={required}
    >
      <option value="">{danhSach.length ? placeholder : 'Chưa có lựa chọn'}</option>
      {danhSach.map(muc => (
        <option key={muc.value} value={muc.value} disabled={muc.disabled}>
          {muc.label}
        </option>
      ))}
    </select>
  )

  return nhan
    ? <label className="cd-truong" htmlFor={id}>{nhan}{select}</label>
    : select
}

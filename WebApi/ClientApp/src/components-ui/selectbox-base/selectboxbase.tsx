import { useId, type SelectHTMLAttributes } from 'react'
import { classNames } from '../utils/utils'

export type SelectOption = { value: string; label: string; disabled?: boolean }

export function SelectboxBase({
  options,
  nhan,
  placeholder = 'Chọn...',
  loi,
  className,
  id,
  ...props
}: Omit<SelectHTMLAttributes<HTMLSelectElement>, 'children'> & {
  options: readonly SelectOption[]
  nhan?: string
  placeholder?: string
  loi?: string
}) {
  const generatedId = useId()
  const selectId = id ?? generatedId
  const descriptionId = `${selectId}-description`
  const select = (
    <select
      {...props}
      id={selectId}
      className={classNames('ui-select', className)}
      aria-label={nhan ? undefined : props['aria-label']}
      aria-invalid={loi ? true : props['aria-invalid']}
      aria-describedby={loi ? descriptionId : props['aria-describedby']}
    >
      <option value="">{placeholder}</option>
      {options.map(option => (
        <option key={option.value} value={option.value} disabled={option.disabled}>{option.label}</option>
      ))}
    </select>
  )
  return (
    <span className="ui-truong">
      {nhan ? <label htmlFor={selectId}>{nhan}{select}</label> : select}
      {loi && <span id={descriptionId} className="ui-field-error" role="alert">{loi}</span>}
    </span>
  )
}

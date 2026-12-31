import { useId, type InputHTMLAttributes } from 'react'
import { classNames } from '../utils/utils'

export type ComboboxOption = { value: string; label: string; disabled?: boolean }

export function ComboboxBase({
  options,
  value,
  onChange,
  nhan,
  placeholder = 'Nhập hoặc chọn...',
  className,
  ...props
}: Omit<InputHTMLAttributes<HTMLInputElement>, 'list' | 'value' | 'onChange'> & {
  options: readonly ComboboxOption[]
  value: string
  onChange: (value: string) => void
  nhan?: string
  placeholder?: string
}) {
  const id = useId()
  const listId = `${id}-options`
  const input = (
    <>
      <input
        {...props}
        id={id}
        className={classNames('ui-input', className)}
        list={listId}
        value={value}
        placeholder={placeholder}
        aria-label={nhan ? undefined : props['aria-label']}
        onChange={e => onChange(e.target.value)}
      />
      <datalist id={listId}>
        {options.filter(option => !option.disabled).map(option => (
          <option key={option.value} value={option.value}>{option.label}</option>
        ))}
      </datalist>
    </>
  )
  return <span className="ui-truong">{nhan && <label htmlFor={id}>{nhan}</label>}{input}</span>
}

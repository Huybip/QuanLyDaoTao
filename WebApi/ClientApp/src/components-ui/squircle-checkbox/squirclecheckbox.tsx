import { useId, type InputHTMLAttributes } from 'react'
import { classNames } from '../utils/utils'

export function SquircleCheckbox({
  nhan,
  className,
  id,
  ...props
}: Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> & { nhan: string }) {
  const generatedId = useId()
  const inputId = id ?? generatedId
  return (
    <label className={classNames('ui-checkbox', className)} htmlFor={inputId}>
      <input {...props} id={inputId} type="checkbox" />
      <span className="ui-checkbox-mark" aria-hidden="true" />
      <span>{nhan}</span>
    </label>
  )
}

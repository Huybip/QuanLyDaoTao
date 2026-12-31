import { useId, type InputHTMLAttributes } from 'react'
import { classNames } from '../utils/utils'

export function TextInput({
  nhan,
  troGiup,
  loi,
  className,
  id,
  ...props
}: InputHTMLAttributes<HTMLInputElement> & { nhan?: string; troGiup?: string; loi?: string }) {
  const generatedId = useId()
  const inputId = id ?? generatedId
  const descriptionId = `${inputId}-description`

  return (
    <span className="ui-truong">
      {nhan && <label htmlFor={inputId}>{nhan}</label>}
      <input
        {...props}
        id={inputId}
        className={classNames('ui-input', className)}
        aria-label={nhan ? undefined : props['aria-label']}
        aria-invalid={loi ? true : props['aria-invalid']}
        aria-describedby={loi || troGiup ? descriptionId : props['aria-describedby']}
      />
      {(loi || troGiup) && (
        <span id={descriptionId} className={loi ? 'ui-field-error' : 'ui-field-help'} role={loi ? 'alert' : undefined}>
          {loi ?? troGiup}
        </span>
      )}
    </span>
  )
}

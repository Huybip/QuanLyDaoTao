import type { ButtonHTMLAttributes, ReactNode } from 'react'
import { classNames } from '../utils/utils'

export function AppButton({
  children,
  dangTai = false,
  className,
  disabled,
  type = 'button',
  ...props
}: ButtonHTMLAttributes<HTMLButtonElement> & { children: ReactNode; dangTai?: boolean }) {
  return (
    <button
      {...props}
      type={type}
      className={classNames('ui-button', 'ui-button-chinh', 'ui-button-vua', className)}
      disabled={disabled || dangTai}
      aria-busy={dangTai || undefined}
    >
      {dangTai && <span className="ui-button-spinner" aria-hidden="true" />}
      {children}
    </button>
  )
}

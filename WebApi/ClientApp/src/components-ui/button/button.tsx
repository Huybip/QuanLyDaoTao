import type { ButtonHTMLAttributes } from 'react'
import { classNames } from '../utils/utils'

export type ButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & {
  bienThe?: 'chinh' | 'phu' | 'vien' | 'nguy-hiem' | 'trong'
  kichThuoc?: 'nho' | 'vua' | 'lon'
}

export function Button({
  bienThe = 'phu',
  kichThuoc = 'vua',
  className,
  type = 'button',
  ...props
}: ButtonProps) {
  return (
    <button
      {...props}
      type={type}
      className={classNames('ui-button', `ui-button-${bienThe}`, `ui-button-${kichThuoc}`, className)}
    />
  )
}

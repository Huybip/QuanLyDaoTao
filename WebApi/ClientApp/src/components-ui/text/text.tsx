import type { ElementType, HTMLAttributes, ReactNode } from 'react'
import { classNames } from '../utils/utils'

export function Text({
  as: Tag = 'p',
  bienThe = 'noi-dung',
  children,
  className,
  ...props
}: HTMLAttributes<HTMLElement> & {
  as?: ElementType
  bienThe?: 'tieu-de' | 'noi-dung' | 'phu' | 'chu-thich'
  children: ReactNode
}) {
  return <Tag {...props} className={classNames(`ui-text-${bienThe}`, className)}>{children}</Tag>
}

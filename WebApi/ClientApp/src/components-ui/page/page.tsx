import type { ReactNode } from 'react'
import { classNames } from '../utils/utils'

export function Page({
  children,
  className,
  rong = false,
}: {
  children: ReactNode
  className?: string
  rong?: boolean
}) {
  return <div className={classNames('ui-page', rong && 'ui-page-wide', className)}>{children}</div>
}

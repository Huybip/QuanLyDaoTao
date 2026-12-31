import type { ReactNode } from 'react'
import type { DoUuTienNhan } from './types'

export function NhanDuLieu({
  children,
  doUuTien = 'trung-tinh',
  title,
}: {
  children: ReactNode
  doUuTien?: DoUuTienNhan
  title?: string
}) {
  return <span className={`cd-nhan cd-nhan-${doUuTien}`} title={title}>{children}</span>
}

import { NhanDuLieu } from '../NhanDuLieu'
import type { DoUuTienNhan } from '../types'

export function NhanNguonCase({
  nhan,
  doUuTien = 'trung-tinh',
}: {
  nhan: string
  doUuTien?: DoUuTienNhan
}) {
  return <NhanDuLieu doUuTien={doUuTien}>{nhan}</NhanDuLieu>
}

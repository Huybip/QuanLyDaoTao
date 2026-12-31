import { NhanDuLieu } from '../NhanDuLieu'
import type { DoUuTienNhan } from '../types'

export function NhanMucCanhBao({
  nhan,
  doUuTien = 'luu-y',
}: {
  nhan: string
  doUuTien?: DoUuTienNhan
}) {
  return <NhanDuLieu doUuTien={doUuTien}>{nhan}</NhanDuLieu>
}

import { NhanDuLieu } from '../NhanDuLieu'
import type { DoUuTienNhan } from '../types'

export function NhanHinhThucTuVan({
  nhan,
  doUuTien = 'thong-tin',
}: {
  nhan: string
  doUuTien?: DoUuTienNhan
}) {
  return <NhanDuLieu doUuTien={doUuTien}>{nhan}</NhanDuLieu>
}

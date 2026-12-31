import type { ReactNode } from 'react'
import { KhoiLoi } from '../khoi-loi/khoiloi'
import { LoaderPage } from '../loader-page/loaderpage'
import { TrangTrong } from '../trang-trong/trangtrong'

export function Loadable({
  dangTai,
  loi,
  thuLai,
  rong = false,
  children,
  thongBaoRong = 'Chưa có dữ liệu.',
}: {
  dangTai: boolean
  loi?: string | null
  thuLai?: () => void
  rong?: boolean
  children: ReactNode
  thongBaoRong?: string
}) {
  if (dangTai) return <LoaderPage />
  if (loi) return <KhoiLoi noiDung={loi} onThuLai={thuLai} />
  if (rong) return <TrangTrong moTa={thongBaoRong} />
  return <>{children}</>
}

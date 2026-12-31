import { goi } from './http'

export type CauHinhHocVu = {
  khoa_hoc: number
  ma: string
  mo_ta: string
  nhom: 'CANH_BAO' | 'CHAN_DANG_KY' | 'TOT_NGHIEP'
  gia_tri_mac_dinh: number
  gia_tri: number
  ghi_de: boolean
}

export const cauHinhApi = {
  khoaHoc: () => goi<number[]>('/api/cau-hinh/khoa-hoc'),
  hocVu: (khoaHoc: number) => goi<CauHinhHocVu[]>(`/api/cau-hinh/hoc-vu?khoa_hoc=${khoaHoc}`),
  luuHocVu: (cauHinh: Pick<CauHinhHocVu, 'khoa_hoc' | 'ma' | 'gia_tri'>) =>
    goi<void>('/api/cau-hinh/hoc-vu', cauHinh, 'PUT'),
  khoiPhucHocVu: (khoaHoc: number, ma: string) =>
    goi<void>(`/api/cau-hinh/hoc-vu/${khoaHoc}/${encodeURIComponent(ma)}`, undefined, 'DELETE'),
}

import { goi } from './http'
import type { VaiTro } from './taiKhoanApi'

export type ChucNang = { ma: string; ten: string; chi_quan_tri: boolean; bat_buoc: boolean }
export type MaTran = { vai_tro: VaiTro[]; chuc_nang: ChucNang[]; quyen: { vai_tro: string; chuc_nang: string }[] }

export const phanQuyenApi = {
  cuaToi: () => goi<ChucNang[]>('/api/phan-quyen/cua-toi'),
  maTran: () => goi<MaTran>('/api/phan-quyen'),
  luu: (vai_tro: string, chuc_nang: string[]) => goi<void>('/api/phan-quyen', { vai_tro, chuc_nang }),
  themVaiTro: (ma: string, ten: string) => goi<void>('/api/phan-quyen/vai-tro', { ma, ten }),
}

import { goi } from './http'
import type { LuaChon } from './daoTaoApi'

export type Ctdt = { hoc_phan_id: number; ma: string; ten: string; so_tin_chi: number; loai: 'BAT_BUOC' | 'TU_CHON'; hoc_ky_goi_y: number | null; tin_chi_tu_chon_toi_thieu: number; tien_quyet: string | null }
export type TienQuyet = { hoc_phan_id: number; ma: string; ten: string; tien_quyet_id: number; ma_tien_quyet: string; ten_tien_quyet: string }
export type TienDo = { ma: string; ten: string; so_tin_chi: number; loai: 'BAT_BUOC' | 'TU_CHON'; hoc_ky_goi_y: number | null; ten_nganh: string; tin_chi_toi_thieu: number; tin_chi_tu_chon_toi_thieu: number
  tien_quyet: string | null; tong_ket: number | null; chu: string | null; trang_thai: 'DA_DAT' | 'KHONG_DAT' | 'DANG_HOC' | 'CHUA_HOC'; du_tien_quyet: boolean }

export const ctdtApi = {
  luaChon: () => goi<LuaChon[]>('/api/ctdt/lua-chon'),
  chuongTrinh: (nganh: number) => goi<Ctdt[]>(`/api/ctdt/nganh/${nganh}`),
  luu: (nganh_id: number, hoc_phan_id: number, loai: string, hoc_ky_goi_y: number | null) => goi<void>('/api/ctdt', { nganh_id, hoc_phan_id, loai, hoc_ky_goi_y }),
  xoa: (nganh: number, hocPhan: number) => goi<void>(`/api/ctdt/nganh/${nganh}/hoc-phan/${hocPhan}`, undefined, 'DELETE'),
  tuChon: (nganh_id: number, tin_chi: number) => goi<void>('/api/ctdt/tu-chon', { nganh_id, tin_chi }),
  tienQuyet: () => goi<TienQuyet[]>('/api/ctdt/tien-quyet'),
  luuTienQuyet: (hoc_phan_id: number, tien_quyet_id: number) => goi<void>('/api/ctdt/tien-quyet', { hoc_phan_id, tien_quyet_id }),
  xoaTienQuyet: (hocPhan: number, tienQuyet: number) => goi<void>(`/api/ctdt/tien-quyet/${hocPhan}/${tienQuyet}`, undefined, 'DELETE'),
  tienDo: () => goi<TienDo[]>('/api/ctdt/tien-do'),
  tienDoSinhVien: (maSv: string) => goi<TienDo[]>(`/api/ctdt/tien-do/${encodeURIComponent(maSv)}`),
}

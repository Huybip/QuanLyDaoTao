import { goi } from './http'
import type { LuaChon } from './daoTaoApi'

export type Ctdt = { hoc_phan_id: number; ma: string; ten: string; so_tin_chi: number; loai: 'BAT_BUOC' | 'TU_CHON'; hoc_ky_goi_y: number | null; nhom_id: number | null; nhom: string | null; tin_chi_tu_chon_toi_thieu: number; tien_quyet: string | null }
export type TienQuyet = { hoc_phan_id: number; ma: string; ten: string; tien_quyet_id: number; ma_tien_quyet: string; ten_tien_quyet: string; loai: string }
export type Nhom = { id: number; ten: string; so_mon_toi_thieu: number; tin_chi_toi_thieu: number }
export type TienDo = { nhom: string | null; so_mon_toi_thieu: number | null; tin_chi_nhom: number | null; ma: string; ten: string; so_tin_chi: number; loai: 'BAT_BUOC' | 'TU_CHON'; hoc_ky_goi_y: number | null; ten_nganh: string; tin_chi_toi_thieu: number; tin_chi_tu_chon_toi_thieu: number
  tien_quyet: string | null; tong_ket: number | null; chu: string | null; trang_thai: 'DA_DAT' | 'KHONG_DAT' | 'DANG_HOC' | 'CHUA_HOC'; du_tien_quyet: boolean }

export const ctdtApi = {
  luaChon: () => goi<LuaChon[]>('/api/ctdt/lua-chon'),
  chuongTrinh: (nganh: number, khoa: number) => goi<Ctdt[]>(`/api/ctdt/nganh/${nganh}?khoa_hoc=${khoa}`),
  luu: (nganh_id: number, khoa_hoc: number, hoc_phan_id: number, loai: string, hoc_ky_goi_y: number | null, nhom_id: number | null) => goi<void>('/api/ctdt', { nganh_id, khoa_hoc, hoc_phan_id, loai, hoc_ky_goi_y, nhom_id }),
  xoa: (nganh: number, khoa: number, hocPhan: number) => goi<void>(`/api/ctdt/nganh/${nganh}/hoc-phan/${hocPhan}?khoa_hoc=${khoa}`, undefined, 'DELETE'),
  nhom: (nganh: number, khoa: number) => goi<Nhom[]>(`/api/ctdt/nhom?nganh_id=${nganh}&khoa_hoc=${khoa}`),
  luuNhom: (n: { nganh_id: number; khoa_hoc: number; ten: string; so_mon_toi_thieu: number; tin_chi_toi_thieu: number }) => goi<void>('/api/ctdt/nhom', n),
  xoaNhom: (id: number) => goi<void>(`/api/ctdt/nhom/${id}`, undefined, 'DELETE'),
  saoChep: (nganh_id: number, tu_khoa: number, den_khoa: number) => goi<void>('/api/ctdt/sao-chep', { nganh_id, tu_khoa, den_khoa }),
  tuChon: (nganh_id: number, tin_chi: number) => goi<void>('/api/ctdt/tu-chon', { nganh_id, tin_chi }),
  tienQuyet: () => goi<TienQuyet[]>('/api/ctdt/tien-quyet'),
  luuTienQuyet: (hoc_phan_id: number, tien_quyet_id: number, loai: string) => goi<void>('/api/ctdt/tien-quyet', { hoc_phan_id, tien_quyet_id, loai }),
  xoaTienQuyet: (hocPhan: number, tienQuyet: number) => goi<void>(`/api/ctdt/tien-quyet/${hocPhan}/${tienQuyet}`, undefined, 'DELETE'),
  tienDo: () => goi<TienDo[]>('/api/ctdt/tien-do'),
  tienDoSinhVien: (maSv: string) => goi<TienDo[]>(`/api/ctdt/tien-do/${encodeURIComponent(maSv)}`),
}

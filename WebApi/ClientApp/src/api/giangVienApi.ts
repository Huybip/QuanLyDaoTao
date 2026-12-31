import { goi } from './http'
import type { LuaChon } from './daoTaoApi'

export type GiangVien = { id: number; tai_khoan_id: number; ma_gv: string | null; ho_ten: string; ten_bo_mon: string | null; hoc_vi: string | null; trang_thai: string; hoc_ky: string | null; so_lop: number; tong_tin_chi: number }
export type LuuGiangVien = { id: number; tai_khoan_id: number; ma_gv: string; hoc_vi: string | null; trang_thai: string }

export const giangVienApi = {
  danhSach: (k: string, hk: string) => goi<GiangVien[]>(`/api/giang-vien?search_key=${encodeURIComponent(k)}&hoc_ky=${encodeURIComponent(hk)}`),
  luaChon: () => goi<LuaChon[]>('/api/giang-vien/lua-chon'),
  luu: (g: LuuGiangVien) => goi<void>('/api/giang-vien', g),
  cuaToi: () => goi<GiangVien | null>('/api/giang-vien/cua-toi'),
}

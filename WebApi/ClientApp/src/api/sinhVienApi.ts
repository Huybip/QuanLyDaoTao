import { goi } from './http'
import type { LuaChon } from './daoTaoApi'

export type Lop = { id: number; ma: string; ten: string; nganh_id: number; ten_nganh: string | null; khoa_hoc: number; co_van_id: number | null; ten_co_van: string | null; si_so: number }
export type SinhVien = { id: number; tai_khoan_id: number; ma_sv: string; ho_ten: string; lop_id: number; ma_lop: string; ten_nganh: string; khoa_hoc: number; ten_co_van: string | null; trang_thai: string }
export type LuuLop = { id: number; ma: string; ten: string; nganh_id: number; khoa_hoc: number; co_van_id: number | null }
export type LuuSinhVien = { id: number; tai_khoan_id: number; ma_sv: string; lop_id: number; trang_thai: string }

export const sinhVienApi = {
  lop: () => goi<Lop[]>('/api/lop-hanh-chinh'),
  luuLop: (l: LuuLop) => goi<void>('/api/lop-hanh-chinh', l),
  luaChon: () => goi<LuaChon[]>('/api/sinh-vien/lua-chon'),
  danhSach: (k: string) => goi<SinhVien[]>(`/api/sinh-vien?search_key=${encodeURIComponent(k)}`),
  luu: (s: LuuSinhVien) => goi<void>('/api/sinh-vien', s),
  cuaToi: () => goi<SinhVien | null>('/api/sinh-vien/cua-toi'),
}

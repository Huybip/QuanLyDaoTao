import { goi } from './http'
import type { LuaChon } from './daoTaoApi'

export type LichThi = {
  id: number; lop_id: number; ma_lop: string; ten: string; hoc_ky: string; ngay_thi: string; ca_thi: number; gio_bat_dau: string; thoi_luong_phut: number
  hinh_thuc: string; trang_thai: 'NHAP' | 'CONG_BO'; si_so: number; so_phong: number; so_xep: number; phong: string | null; phong_cua_toi: string | null; so_bao_danh: number | null
}
export type ThiSinh = { so_bao_danh: number; ma_sv: string; ho_ten: string; phong: string }
export type LuuLichThi = { id: number; lop_id: number; ngay_thi: string; ca_thi: number; hinh_thuc: string }

const post = (url: string, body?: object) => goi<void>(url, body ?? {}, 'POST')

export const khaoThiApi = {
  lich: () => goi<LichThi[]>('/api/khao-thi/lich'),
  thiSinh: (id: number) => goi<ThiSinh[]>(`/api/khao-thi/lich/${id}/thi-sinh`),
  luaChon: () => goi<LuaChon[]>('/api/khao-thi/lua-chon'),
  luu: (l: LuuLichThi) => post('/api/khao-thi/lich', l),
  xepPhong: (id: number, phong_ids: number[]) => post(`/api/khao-thi/lich/${id}/xep-phong`, { phong_ids }),
  congBo: (id: number) => post(`/api/khao-thi/lich/${id}/cong-bo`),
  huyCongBo: (id: number) => post(`/api/khao-thi/lich/${id}/huy-cong-bo`),
  xoa: (id: number) => goi<void>(`/api/khao-thi/lich/${id}`, undefined, 'DELETE'),
}

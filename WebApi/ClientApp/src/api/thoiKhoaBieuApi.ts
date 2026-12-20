import { goi } from './http'
import type { LuaChon } from './daoTaoApi'

export type Lich = { id: number; lop_id: number; ma_lop: string; ten: string; hoc_ky: string; thu: number; tiet_bat_dau: number; so_tiet: number; phong_id: number; ma_phong: string; giang_vien: string | null }
export type Phong = { id: number; ma: string; ten: string; suc_chua: number }
export type LuuLich = { id: number; lop_id: number; thu: number; tiet_bat_dau: number; so_tiet: number; phong_id: number }

export const thoiKhoaBieuApi = {
  lich: () => goi<Lich[]>('/api/thoi-khoa-bieu'),
  luaChon: () => goi<LuaChon[]>('/api/thoi-khoa-bieu/lua-chon'),
  luu: (l: LuuLich) => goi<void>('/api/thoi-khoa-bieu', l),
  xoa: (id: number) => goi<void>(`/api/thoi-khoa-bieu/${id}`, undefined, 'DELETE'),
  phong: () => goi<Phong[]>('/api/phong-hoc'),
  luuPhong: (p: Phong) => goi<void>('/api/phong-hoc', p),
}

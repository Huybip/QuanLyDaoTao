import { goi } from './http'

export type Dong = { id: number; ma: string; ten: string | null; cha_id: number; ten_cha: string | null; so: number | null; hoc_ky: string | null; giang_vien_id: number | null; ten_giang_vien: string | null; trang_thai: string | null }
export type LuaChon = { nhom: 'CHA' | 'GV'; id: number; ten: string }

export const daoTaoApi = {
  danhSach: (l: string) => goi<Dong[]>(`/api/dao-tao/${l}`),
  luaChon: (l: string) => goi<LuaChon[]>(`/api/dao-tao/${l}/lua-chon`),
  luu: (l: string, d: object) => goi<void>(`/api/dao-tao/${l}`, d),
  duyet: (id: number) => goi<void>(`/api/dao-tao/hoc-phan/${id}/duyet`, undefined, 'POST'),
}

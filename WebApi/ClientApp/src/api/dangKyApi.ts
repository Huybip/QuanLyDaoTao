import { goi } from './http'

export type Dot = { id: number; hoc_ky: string; tu_ngay: string; den_ngay: string; tin_chi_toi_da: number }
export type Lop = { lop_id: number; ma: string; ten: string; so_tin_chi: number; hoc_ky: string; si_so_toi_da: number; da_dang_ky: number; giang_vien: string | null; lich: string | null; da_chon: boolean; dang_mo: boolean; tin_chi_toi_da: number | null }

export const dangKyApi = {
  lop: () => goi<Lop[]>('/api/dang-ky'),
  dangKy: (id: number) => goi<void>(`/api/dang-ky/${id}`, undefined, 'POST'),
  huy: (id: number) => goi<void>(`/api/dang-ky/${id}`, undefined, 'DELETE'),
  dot: () => goi<Dot[]>('/api/dot-dang-ky'),
  luuDot: (d: Dot) => goi<void>('/api/dot-dang-ky', d),
}

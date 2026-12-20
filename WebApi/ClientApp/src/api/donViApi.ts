import { goi } from './http'

export type DonVi = { loai: 'KHOA' | 'BO_MON'; id: number; khoa_id: number; ma: string; ten: string }
export type NhatKy = { id: number; ten_dang_nhap: string | null; hanh_dong: string; doi_tuong_id: number; noi_dung: string | null; created_time: string }

export const donViApi = {
  danhSach: () => goi<DonVi[]>('/api/don-vi'),
  them: (d: { loai: string; khoa_id: number | null; ma: string; ten: string }) => goi<void>('/api/don-vi', d),
  gan: (g: { tai_khoan_id: number; khoa_id: number | null; bo_mon_id: number | null }) => goi<void>('/api/don-vi/gan', g),
  nhatKy: () => goi<NhatKy[]>('/api/nhat-ky'),
}

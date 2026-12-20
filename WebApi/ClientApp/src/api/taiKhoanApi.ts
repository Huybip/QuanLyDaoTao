import { goi } from './http'

export type TaiKhoan = { id: number; ten_dang_nhap: string; ho_ten: string; bi_khoa: boolean; vai_tro: string[]; khoa_id?: number | null; bo_mon_id?: number | null; email?: string | null; so_dien_thoai?: string | null }
export type VaiTro = { ma: string; ten: string }

export const taiKhoanApi = {
  danhSach: (tuKhoa: string, trang: number) =>
    goi<{ total_count: number; data: TaiKhoan[] }>(`/api/tai-khoan?search_key=${encodeURIComponent(tuKhoa)}&page_index=${trang}`),
  vaiTro: () => goi<VaiTro[]>('/api/tai-khoan/vai-tro'),
  luu: (tk: TaiKhoan & { mat_khau?: string }) => goi<void>('/api/tai-khoan', tk),
}

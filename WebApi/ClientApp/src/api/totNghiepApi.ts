import { goi } from './http'

export type Xet = { sinh_vien_id: number; ma_sv: string; ho_ten: string; ma_lop: string; ten_nganh: string; khoa_hoc: number; tc_tl: number; tin_chi_toi_thieu: number
  gpa_tl: number | null; xep_loai: string | null; tong_no: number; ngoai_ngu: boolean; tin_hoc: boolean; du_dieu_kien: boolean; dung_han: boolean; ly_do: string | null }
export type DaCongNhan = { ma_sv: string; ho_ten: string; ma_lop: string; ten_nganh: string; ngay_cong_nhan: string; so_quyet_dinh: string; gpa_tl: number | null; tin_chi_tich_luy: number; xep_loai: string | null; dung_han: boolean }
export type YeuCau = { id: number; ma: string; ten: string; ten_khoa: string; tin_chi_toi_thieu: number; so_nam_chuan: number }

export const totNghiepApi = {
  xet: (k: string) => goi<Xet[]>(`/api/tot-nghiep/xet?search_key=${encodeURIComponent(k)}`),
  daCongNhan: () => goi<DaCongNhan[]>('/api/tot-nghiep/da-cong-nhan'),
  yeuCau: () => goi<YeuCau[]>('/api/tot-nghiep/yeu-cau'),
  luuYeuCau: (id: number, tin_chi_toi_thieu: number, so_nam_chuan: number) => goi<void>('/api/tot-nghiep/yeu-cau', { id, tin_chi_toi_thieu, so_nam_chuan }),
  chuanDauRa: (ma_sv: string, ngoai_ngu: boolean, tin_hoc: boolean) => goi<void>('/api/tot-nghiep/chuan-dau-ra', { ma_sv, ngoai_ngu, tin_hoc, ghi_chu: null }),
  congNhan: (sinh_vien_ids: number[], so_quyet_dinh: string, ngay: string) => goi<{ so_cong_nhan: number; so_bo_qua: number }>('/api/tot-nghiep/cong-nhan', { sinh_vien_ids, so_quyet_dinh, ngay }),
}

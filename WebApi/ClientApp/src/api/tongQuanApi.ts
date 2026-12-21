import { goi } from './http'

export type TongQuan = {
  hoc_ky: string | null; danh_sach_hoc_ky?: { hoc_ky: string }[]
  tong_sv: number; dang_hoc: number; da_tot_nghiep: number; ty_le_dung_han?: number | null; so_sv_xet: number; canh_bao: number
  dang_ky_theo_khoa_hoc?: { khoa_hoc: number; da_dang_ky: number; chua_dang_ky: number }[]
  ket_qua?: { dat: number; khong_dat: number } | null
  theo_khoa?: { ten: string; tong_sv: number; dang_hoc: number; da_tot_nghiep: number; canh_bao: number }[]
  xu_huong?: { hoc_ky: string; ty_le_dat: number | null; ty_le_canh_bao: number | null }[]
  hoc_phan_truot?: { ten: string; don_vi: string; so_sv: number; so_truot: number; ty_le_truot: number }[]
  hoat_dong?: { ten_dang_nhap: string | null; hanh_dong: string; created_time: string }[]
}

export const tongQuanApi = {
  lay: (hocKy?: string) => goi<TongQuan>(`/api/tong-quan${hocKy ? `?hoc_ky=${encodeURIComponent(hocKy)}` : ''}`),
}

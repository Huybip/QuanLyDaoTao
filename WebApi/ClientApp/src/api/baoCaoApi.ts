import { goi } from './http'

export type BaoCaoHocVu = {
  hoc_ky: string
  tong_sv: number
  dang_hoc: number
  da_tot_nghiep: number
  so_sv_dang_ky: number
  canh_bao_hoc_vu: number
  luot_dat: number
  luot_truot: number
  ty_le_dat: number | null
  theo_khoa_hoc: { khoa_hoc: number; tong_sv: number; dang_hoc: number; da_tot_nghiep: number }[]
  theo_khoa: { khoa_id: number; ten_khoa: string; tong_sv: number; dang_hoc: number; da_tot_nghiep: number }[]
}

export type BaoCaoGiangVien = {
  hoc_ky: string
  tong_giang_vien: number
  tong_lop: number
  tong_tin_chi: number
  danh_sach: {
    ma_gv: string
    ho_ten: string
    ten_bo_mon: string
    hoc_vi: string | null
    trang_thai: string
    so_lop: number
    tong_tin_chi: number
  }[]
}

export type BaoCaoTaiChinh = {
  hoc_ky: string
  so_phieu: number
  phai_dong: number
  da_dong: number
  con_no: number
  da_thanh_toan: number
  qua_han: number
  dong_mot_phan: number
  chua_dong: number
}

export type BaoCaoKhaoThi = {
  hoc_ky: string
  tong_lich: number
  da_cong_bo: number
  ban_nhap: number
  lop_chua_co_lich: number
  tong_thi_sinh: number
  da_xep_cho: number
  theo_ngay: { ngay_thi: string; so_lich: number; so_thi_sinh: number }[]
}

export type BaoCao = {
  hoc_ky: string | null
  danh_sach_hoc_ky: { hoc_ky: string }[]
  hoc_vu?: BaoCaoHocVu | null
  giang_vien?: BaoCaoGiangVien | null
  tai_chinh?: BaoCaoTaiChinh | null
  khao_thi?: BaoCaoKhaoThi | null
}

export const baoCaoApi = {
  lay: (hocKy?: string) => goi<BaoCao>(`/api/bao-cao${hocKy ? `?hoc_ky=${encodeURIComponent(hocKy)}` : ''}`),
}

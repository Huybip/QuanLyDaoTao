import { goi } from './http'

export type HocVu = {
  ma_sv: string | null; ho_ten: string | null; ma_lop: string | null; ten_co_van: string | null; hoc_ky: string
  gpa_hk: number | null; tc_dk: number; tc_truot: number; gpa_tl: number | null; tc_tl: number; tc_f_ton: number
  xep_loai_hk: string | null; xep_loai_tl: string | null; canh_bao: boolean; ly_do: string | null; so_lan_lien_tiep: number
}

export const hocVuApi = {
  cuaToi: () => goi<HocVu[]>('/api/hoc-vu/cua-toi'),
  hocKy: () => goi<string[]>('/api/hoc-vu/hoc-ky'),
  canhBao: (hocKy: string) => goi<HocVu[]>(`/api/hoc-vu/canh-bao?hoc_ky=${encodeURIComponent(hocKy)}`),
}

import { goi } from './http'

export type DiemLop = { id: number; ma: string; ten: string; hoc_ky: string; so_tin_chi: number; trong_so_cc: number; trong_so_gk: number; trong_so_ck: number; trang_thai_diem: 'NHAP' | 'CHO_DUYET' | 'DA_DUYET'; si_so: number; la_giang_vien: boolean }
export type DiemDong = { dang_ky_id: number; ten_dang_nhap: string | null; ho_ten: string | null; ma_lop: string | null; ten: string | null; hoc_ky: string | null; so_tin_chi: number | null; diem_cc: number | null; diem_gk: number | null; diem_ck: number | null; tong_ket: number | null; chu: string | null; he4: number | null }
export type DiemNhap = { id: number; cc: number | null; gk: number | null; ck: number | null }

const post = (url: string, body?: object) => goi<void>(url, body ?? {}, 'POST')

export const diemApi = {
  lop: () => goi<DiemLop[]>('/api/diem/lop'),
  chiTiet: (lop: number) => goi<DiemDong[]>(`/api/diem/lop/${lop}`),
  cuaToi: () => goi<DiemDong[]>('/api/diem/cua-toi'),
  luu: (lop: number, ds: DiemNhap[]) => post(`/api/diem/lop/${lop}`, ds),
  trongSo: (lop: number, cc: number, gk: number, ck: number) => post(`/api/diem/lop/${lop}/trong-so`, { cc, gk, ck }),
  guiDuyet: (lop: number) => post(`/api/diem/lop/${lop}/gui-duyet`),
  duyet: (lop: number) => post(`/api/diem/lop/${lop}/duyet`),
  traLai: (lop: number) => post(`/api/diem/lop/${lop}/tra-lai`),
}

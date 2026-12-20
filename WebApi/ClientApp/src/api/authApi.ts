import { goi } from './http'

export type NguoiDung = { ho_ten: string; vai_tro: string[] }

export const authApi = {
  toi: () => goi<NguoiDung>('/api/auth/toi'),
  dangNhap: (ten_dang_nhap: string, mat_khau: string) => goi<NguoiDung>('/api/auth/dang-nhap', { ten_dang_nhap, mat_khau }),
  dangXuat: () => goi<void>('/api/auth/dang-xuat', undefined, 'POST'),
}

import { goi } from './http'
import type { LuaChon } from './daoTaoApi'

export type Phieu = { id: number; ma_sv: string | null; ho_ten: string | null; ma_lop: string | null; hoc_ky: string; tong_tin_chi: number; don_gia: number; mien_giam: number
  phai_dong: number; da_dong: number; con_no: number; han_dong: string | null; trang_thai: 'CHUA_DONG' | 'DONG_MOT_PHAN' | 'DA_DONG' | 'QUA_HAN' }
export type KetQuaLap = { so_moi: number; so_cap_nhat: number; so_bo_qua: number; so_thieu_don_gia: number }
export type DonGia = { id: number; nganh_id: number | null; ten_nganh: string | null; khoa_hoc: number | null; don_gia: number }
export type MienGiam = { id: number; ma_sv: string; ho_ten: string; hoc_ky: string | null; phan_tram: number; ly_do: string; loai: string }

export type GiaoDichOnline = { id: number; ma_giao_dich: string; ma_sv: string | null; ho_ten: string | null; hoc_ky: string; so_tien: number; nha_cung_cap: string
  trang_thai: 'CHO' | 'THANH_CONG' | 'THAT_BAI' | 'HET_HAN' | 'CAN_XU_LY'; ma_giao_dich_ncc: string | null; created_time: string; hoan_tat_time: string | null }
export type GiaoDichMoi = { ma_giao_dich: string; so_tien: number; gia_lap: boolean }
export type PhuongThucThanhToan = { vnpay_kha_dung: boolean; gia_lap_kha_dung: boolean }

export type Chan = { hoc_ky: string; so_tien_no: number; so_ngay_qua_han: number; chan_dang_ky: boolean; chan_bang_diem: boolean }
export type BiChan = { ma_sv: string; ho_ten: string; ma_lop: string | null; hoc_ky: string; so_tien_no: number; so_ngay_qua_han: number }
export type MienTru = { id: number; ma_sv: string; ho_ten: string; den_ngay: string; ly_do: string }

export const taiChinhApi = {
  chanCuaToi: () => goi<Chan | null>('/api/tai-chinh/chan-cua-toi'),
  biChan: () => goi<BiChan[]>('/api/tai-chinh/cong-no-bi-chan'),
  mienTru: () => goi<MienTru[]>('/api/tai-chinh/mien-tru'),
  luuMienTru: (m: { ma_sv: string; den_ngay: string; ly_do: string }) => goi<void>('/api/tai-chinh/mien-tru', m),
  xoaMienTru: (id: number) => goi<void>(`/api/tai-chinh/mien-tru/${id}`, undefined, 'DELETE'),
  phuongThucThanhToan: () => goi<PhuongThucThanhToan>('/api/thanh-toan/phuong-thuc'),
  taoGiaoDich: (phieu_id: number) => goi<GiaoDichMoi>('/api/thanh-toan/tao', { phieu_id }),
  taoVnPay: (phieu_id: number) => goi<{ ma_giao_dich: string; url: string }>('/api/thanh-toan/tao/vnpay', { phieu_id }),
  giaLap: (ma: string, thanhCong: boolean) => goi<void>(`/api/thanh-toan/gia-lap/${ma}/${thanhCong ? 'thanh-cong' : 'that-bai'}`, {}, 'POST'),
  giaoDich: (trangThai: string) => goi<GiaoDichOnline[]>(`/api/thanh-toan/giao-dich${trangThai ? `?trang_thai=${trangThai}` : ''}`),
  hetHan: () => goi<{ so_giao_dich: number }>('/api/thanh-toan/giao-dich/het-han', {}, 'POST'),
  cuaToi: () => goi<Phieu[]>('/api/tai-chinh/cua-toi'),
  hocKy: () => goi<string[]>('/api/tai-chinh/hoc-ky'),
  phieu: (hocKy: string, k: string) => goi<Phieu[]>(`/api/tai-chinh/phieu?hoc_ky=${encodeURIComponent(hocKy)}&search_key=${encodeURIComponent(k)}`),
  lap: (hoc_ky: string, han_dong: string | null) => goi<KetQuaLap>('/api/tai-chinh/lap', { hoc_ky, han_dong }),
  thanhToan: (id: number, so_tien: number, hinh_thuc: string, ma_giao_dich: string | null) => goi<void>(`/api/tai-chinh/phieu/${id}/thanh-toan`, { so_tien, hinh_thuc, ma_giao_dich }),
  donGia: () => goi<DonGia[]>('/api/tai-chinh/don-gia'),
  luuDonGia: (d: { id: number; nganh_id: number | null; khoa_hoc: number | null; don_gia: number }) => goi<void>('/api/tai-chinh/don-gia', d),
  mienGiam: () => goi<MienGiam[]>('/api/tai-chinh/mien-giam'),
  luuMienGiam: (m: { loai: string; ma_sv: string; hoc_ky: string | null; phan_tram: number; ly_do: string }) => goi<void>('/api/tai-chinh/mien-giam', m),
  xoaMienGiam: (id: number) => goi<void>(`/api/tai-chinh/mien-giam/${id}`, undefined, 'DELETE'),
  luaChon: () => goi<LuaChon[]>('/api/tai-chinh/lua-chon'),
}

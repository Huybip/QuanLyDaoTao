import { goi } from './http'

export type ThongBao = { id: number; loai: string; kenh: 'EMAIL' | 'SMS'; nguoi_nhan: string; dia_chi: string; tieu_de: string; noi_dung: string
  trang_thai: 'CHO' | 'DANG_GUI' | 'DA_GUI' | 'LOI' | 'BO_QUA'; so_lan_thu: number; loi: string | null; created_time: string; gui_luc: string | null }
export type TrangThaiGui = { email_cau_hinh: boolean; sms_cau_hinh: boolean; tu_dong: boolean; dem: { kenh: string; trang_thai: string; so: number }[] }

export const thongBaoApi = {
  danhSach: (trangThai: string, kenh: string) => goi<ThongBao[]>(`/api/thong-bao?trang_thai=${trangThai}&kenh=${kenh}`),
  trangThai: () => goi<TrangThaiGui>('/api/thong-bao/trang-thai'),
  quet: () => goi<{ so_moi: number }>('/api/thong-bao/quet', {}, 'POST'),
  guiNgay: () => goi<{ so_da_xu_ly: number }>('/api/thong-bao/gui-ngay', {}, 'POST'),
  guiLai: (id: number) => goi<void>(`/api/thong-bao/${id}/gui-lai`, {}, 'POST'),
}

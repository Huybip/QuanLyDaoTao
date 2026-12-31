export type LuaChonDuLieu = {
  value: string
  label: string
  disabled?: boolean
}

export type CayLopNode = {
  id: number | string
  ma?: string
  ten: string
  children?: CayLopNode[]
}

export type DoUuTienNhan = 'trung-tinh' | 'thong-tin' | 'luu-y' | 'nguy-hiem' | 'thanh-cong'

export const TRANG_THAI_SINH_VIEN: Record<string, string> = {
  DANG_HOC: 'Đang học',
  BAO_LUU: 'Bảo lưu',
  THOI_HOC: 'Thôi học',
  TOT_NGHIEP: 'Đã tốt nghiệp',
}

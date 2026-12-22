import * as I from '@primer/octicons-react'

// Tên và quyền lấy từ database; ở đây chỉ gắn icon. Mã không có icon thì không hiện trên menu.
export const ICON: Record<string, typeof I.HomeIcon> = {
  TONG_QUAN: I.HomeIcon, NGUOI_DUNG: I.PeopleIcon, DAO_TAO: I.MortarBoardIcon, SINH_VIEN: I.PersonIcon,
  GIANG_VIEN: I.BriefcaseIcon, HOC_PHAN: I.BookIcon, THOI_KHOA_BIEU: I.CalendarIcon, KET_QUA: I.ChecklistIcon,
  TAI_CHINH: I.CreditCardIcon, KHAO_THI: I.PencilIcon, BAO_CAO: I.GraphIcon, CAU_HINH: I.GearIcon,
  DON_VI: I.OrganizationIcon, LOP_HP: I.PeopleIcon, DANG_KY: I.PlusCircleIcon, CTDT: I.ListOrderedIcon, TIEN_DO: I.TasklistIcon, TOT_NGHIEP: I.ShieldCheckIcon, THONG_BAO: I.MailIcon, CANH_BAO: I.AlertIcon, HO_SO: I.PersonFillIcon, DOT_DK: I.ClockIcon, NHAT_KY: I.HistoryIcon, PHAN_QUYEN: I.ShieldLockIcon,
}

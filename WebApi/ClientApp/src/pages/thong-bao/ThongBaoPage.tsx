import { Fragment, useEffect, useState } from 'react'
import { thongBaoApi as api, type ThongBao, type TrangThaiGui } from '../../api/thongBaoApi'

const TT = { CHO: 'Chờ gửi', DANG_GUI: 'Đang gửi', DA_GUI: 'Đã gửi', LOI: 'Lỗi', BO_QUA: 'Bỏ qua' }
const LOAI: Record<string, string> = { HOC_PHI_SAP_HAN: 'Học phí sắp hạn', HOC_PHI_QUA_HAN: 'Học phí quá hạn', LICH_THI: 'Lịch thi', CANH_BAO_HOC_VU: 'Cảnh báo học vụ' }

export default function ThongBaoPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<ThongBao[]>([])
  const [tt, setTt] = useState<TrangThaiGui>()
  const [trangThai, setTrangThai] = useState('')
  const [kenh, setKenh] = useState('')
  const [mo, setMo] = useState<number | null>(null)
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => Promise.all([api.danhSach(trangThai, kenh).then(setDs), api.trangThai().then(setTt)]).then(() => setLoi(''), baoLoi)
  useEffect(() => { void tai() }, [trangThai, kenh])
  const xong = async (thongDiep: string) => {
    setLoi('')
    await tai()
    setTin(thongDiep)
  }
  const dem = (kenh: string, k: string) => tt?.dem.find(d => d.kenh === kenh && d.trang_thai === k)?.so ?? 0

  return <>
    <h1>Thông báo email và SMS</h1>
    <p>Hệ thống quét sự kiện (học phí sắp hạn và quá hạn, lịch thi, cảnh báo học vụ), đưa vào hàng đợi rồi gửi. Mỗi sự kiện chỉ gửi một lần cho mỗi người và mỗi kênh. Người chưa có email hoặc số điện thoại sẽ không nhận được.</p>
    {tt && <ul>
      <li>Email: <strong>{tt.email_cau_hinh ? 'đã cấu hình SMTP' : 'chưa cấu hình SMTP (đặt ESSOFT_SMTP_HOST và ESSOFT_SMTP_FROM rồi chạy lại backend)'}</strong>. Chờ gửi {dem('EMAIL', 'CHO')}, đã gửi {dem('EMAIL', 'DA_GUI')}, lỗi {dem('EMAIL', 'LOI')}, bỏ qua {dem('EMAIL', 'BO_QUA')}</li>
      <li>SMS: <strong>chưa có nhà cung cấp</strong>. Chờ gửi {dem('SMS', 'CHO')}, đã gửi {dem('SMS', 'DA_GUI')}, lỗi {dem('SMS', 'LOI')}, bỏ qua {dem('SMS', 'BO_QUA')}</li>
      <li>Tự động quét và gửi: <strong>{tt.tu_dong ? 'đang bật' : 'đang tắt (đặt ESSOFT_THONG_BAO_TU_DONG=1)'}</strong></li>
    </ul>}
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <p className="cong-cu">
      <label>Trạng thái <select value={trangThai} onChange={e => setTrangThai(e.target.value)}><option value="">Tất cả</option>{Object.entries(TT).map(([k, v]) => <option key={k} value={k}>{v}</option>)}</select></label>
      <label>Kênh <select value={kenh} onChange={e => setKenh(e.target.value)}><option value="">Tất cả</option><option value="EMAIL">Email</option><option value="SMS">SMS</option></select></label>
      {suaDuoc && <>
        <button onClick={() => api.quet().then(r => xong(`Quét thông báo thành công, tạo ${r.so_moi} thông báo mới.`), baoLoi)}>Quét tạo thông báo ngay</button>
        <button disabled={!tt?.email_cau_hinh} onClick={() => api.guiNgay().then(r => xong(`Xử lý lô thông báo thành công (${r.so_da_xu_ly} thông báo).`), baoLoi)}>Gửi ngay một lô</button></>}
    </p>
    <div className="khoi cuon"><table>
      <thead><tr><th>Tạo lúc</th><th>Loại</th><th>Kênh</th><th>Người nhận</th><th>Địa chỉ</th><th>Trạng thái</th><th>Thử</th><th>Lỗi</th><th /></tr></thead>
      <tbody>{ds.map(b => <Fragment key={b.id}>
        <tr><td>{new Date(b.created_time).toLocaleString('vi-VN')}</td><td>{LOAI[b.loai] ?? b.loai}</td><td>{b.kenh}</td><td>{b.nguoi_nhan}</td><td>{b.dia_chi}</td>
          <td>{TT[b.trang_thai]}</td><td>{b.so_lan_thu}</td><td>{b.loi}</td>
          <td><button onClick={() => setMo(mo === b.id ? null : b.id)}>Nội dung</button>
            {suaDuoc && (b.trang_thai === 'LOI' || b.trang_thai === 'BO_QUA') && <button onClick={() => api.guiLai(b.id).then(() => xong('Đưa thông báo trở lại hàng đợi thành công.'), baoLoi)}>Gửi lại</button>}</td></tr>
        {mo === b.id && <tr><td colSpan={9}><strong>{b.tieu_de}</strong><br />{b.noi_dung}</td></tr>}</Fragment>)}
        {!ds.length && <tr><td colSpan={9}>Chưa có thông báo.</td></tr>}</tbody></table></div>
  </>
}

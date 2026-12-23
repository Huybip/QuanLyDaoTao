import { useEffect, useState } from 'react'
import { hocVuApi, type HocVu } from '../../api/hocVuApi'

export default function CanhBaoPage() {
  const [hocKy, setHocKy] = useState<string[]>([])
  const [chon, setChon] = useState('')
  const [ds, setDs] = useState<HocVu[]>([])
  const [chiCanhBao, setChiCanhBao] = useState(true)
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => setLoi(e.message)
  useEffect(() => { hocVuApi.hocKy().then(k => { setHocKy(k); setChon(k[0] ?? '') }, baoLoi) }, [])
  useEffect(() => { if (chon) hocVuApi.canhBao(chon).then(d => { setLoi(''); setDs(d) }, baoLoi) }, [chon])
  const hien = chiCanhBao ? ds.filter(d => d.canh_bao) : ds

  return <>
    <h1>Cảnh báo học vụ</h1>
    <p>Tính trên điểm đã được phê duyệt công bố. Ngưỡng cảnh báo lấy từ bảng cấu hình học vụ trong database.</p>
    {loi && <p role="alert">{loi}</p>}
    <p className="cong-cu">
      <label>Học kỳ <select value={chon} onChange={e => setChon(e.target.value)}>{hocKy.map(k => <option key={k}>{k}</option>)}</select></label>
      <label className="chon-o"><input type="checkbox" checked={chiCanhBao} onChange={e => setChiCanhBao(e.target.checked)} /> Chỉ sinh viên bị cảnh báo</label>
      <span>{ds.filter(d => d.canh_bao).length} / {ds.length} sinh viên bị cảnh báo</span>
    </p>
    <div className="khoi cuon"><table>
      <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Lớp</th><th>Cố vấn</th><th>TB học kỳ</th><th>TB tích lũy</th><th>Xếp loại</th><th>Tín chỉ tích lũy</th><th>Tín chỉ F tồn đọng</th><th>Lý do</th></tr></thead>
      <tbody>{hien.map(d => <tr key={d.ma_sv}><td>{d.ma_sv}</td><td>{d.ho_ten}</td><td>{d.ma_lop}</td><td>{d.ten_co_van ?? 'Chưa có'}</td>
        <td>{d.gpa_hk}</td><td>{d.gpa_tl}</td><td>{d.xep_loai_tl}</td><td>{d.tc_tl}</td><td>{d.tc_f_ton}</td><td>{d.canh_bao ? d.ly_do : ''}{d.so_lan_lien_tiep > 2 ? ' Quá 2 lần liên tiếp: thuộc diện xét buộc thôi học.' : ''}</td></tr>)}
        {!hien.length && <tr><td colSpan={10}>Không có sinh viên nào trong phạm vi của bạn.</td></tr>}</tbody></table></div>
  </>
}

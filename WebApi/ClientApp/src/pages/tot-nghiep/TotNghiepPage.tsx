import { useEffect, useState, type FormEvent } from 'react'
import { totNghiepApi as api, type DaCongNhan, type Xet, type YeuCau } from '../../api/totNghiepApi'

const tien = (n: number) => `${n.toLocaleString('vi-VN')} đ`
const ngay = (s: string) => new Date(s).toLocaleDateString('vi-VN')

export default function TotNghiepPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [tab, setTab] = useState<'xet' | 'da' | 'yeu_cau'>('xet')
  const [xet, setXet] = useState<Xet[]>([])
  const [da, setDa] = useState<DaCongNhan[]>([])
  const [yc, setYc] = useState<YeuCau[]>([])
  const [tuKhoa, setTuKhoa] = useState('')
  const [chon, setChon] = useState<number[]>([])
  const [chiDu, setChiDu] = useState(false)
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const taiXet = () => api.xet(tuKhoa).then(setXet, baoLoi)
  const taiKhac = () => Promise.all([api.daCongNhan().then(setDa), api.yeuCau().then(setYc)]).catch(baoLoi)
  useEffect(() => { void taiXet() }, [tuKhoa])
  useEffect(() => { void taiKhac() }, [])
  const xong = async (thongDiep: string) => {
    setLoi('')
    setChon([])
    await Promise.all([taiXet(), taiKhac()])
    setTin(thongDiep)
  }
  const luuChuanDauRa = (x: Xet, ngoaiNgu: boolean, tinHoc: boolean) =>
    api.chuanDauRa(x.ma_sv, ngoaiNgu, tinHoc).then(async () => {
      setLoi('')
      await taiXet()
      setTin('Cập nhật chuẩn đầu ra thành công.')
    }, baoLoi)
  const hien = chiDu ? xet.filter(x => x.du_dieu_kien) : xet

  function congNhan(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.congNhan(chon, String(f.get('qd')), String(f.get('ngay'))).then(k => xong(`Công nhận tốt nghiệp thành công: ${k.so_cong_nhan} sinh viên${k.so_bo_qua ? `, bỏ qua ${k.so_bo_qua} (không còn đủ điều kiện)` : ''}.`), baoLoi)
  }

  return <>
    <h1>Xét tốt nghiệp</h1>
    <p className="cong-cu">
      <button onClick={() => setTab('xet')} disabled={tab === 'xet'}>Xét điều kiện</button>
      <button onClick={() => setTab('da')} disabled={tab === 'da'}>Đã công nhận ({da.length})</button>
      <button onClick={() => setTab('yeu_cau')} disabled={tab === 'yeu_cau'}>Yêu cầu theo ngành</button>
    </p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {tab === 'xet' && <>
      <p>Đủ điều kiện: đủ tín chỉ tối thiểu của ngành, điểm TB tích lũy từ 2,00, không còn tín chỉ F, hết nợ học phí, đạt chuẩn đầu ra ngoại ngữ và tin học (tick xác nhận ở bảng). Tính trên điểm đã công bố.</p>
      <p className="cong-cu">
        <input aria-label="Tìm sinh viên" placeholder="Tìm theo mã hoặc họ tên" value={tuKhoa} onChange={e => setTuKhoa(e.target.value)} />
        <label className="chon-o"><input type="checkbox" checked={chiDu} onChange={e => setChiDu(e.target.checked)} /> Chỉ sinh viên đủ điều kiện</label>
        <span>{xet.filter(x => x.du_dieu_kien).length} / {xet.length} đủ điều kiện</span>
      </p>
      {suaDuoc && <form className="khoi cong-cu" onSubmit={congNhan}>
        <label>Số quyết định<input name="qd" required maxLength={50} /></label>
        <label>Ngày công nhận<input name="ngay" type="date" required /></label>
        <button disabled={!chon.length}>Công nhận tốt nghiệp ({chon.length} sinh viên)</button>
      </form>}
      <div className="khoi cuon"><table>
        <thead><tr>{suaDuoc && <th />}<th>Mã SV</th><th>Họ tên</th><th>Lớp</th><th>Ngành</th><th>Tín chỉ</th><th>TB tích lũy</th><th>Xếp loại</th><th>Còn nợ</th><th>Ngoại ngữ</th><th>Tin học</th><th>Đúng hạn</th><th>Kết quả</th></tr></thead>
        <tbody>{hien.map(x => <tr key={x.sinh_vien_id}>
          {suaDuoc && <td><input type="checkbox" disabled={!x.du_dieu_kien} checked={chon.includes(x.sinh_vien_id)} onChange={e => setChon(e.target.checked ? [...chon, x.sinh_vien_id] : chon.filter(i => i !== x.sinh_vien_id))} /></td>}
          <td>{x.ma_sv}</td><td>{x.ho_ten}</td><td>{x.ma_lop}</td><td>{x.ten_nganh}</td><td>{x.tc_tl}/{x.tin_chi_toi_thieu}</td><td>{x.gpa_tl}</td><td>{x.xep_loai}</td><td>{x.tong_no > 0 ? tien(x.tong_no) : ''}</td>
          <td><input type="checkbox" aria-label={`Ngoại ngữ ${x.ma_sv}`} disabled={!suaDuoc} checked={x.ngoai_ngu} onChange={e => luuChuanDauRa(x, e.target.checked, x.tin_hoc)} /></td>
          <td><input type="checkbox" aria-label={`Tin học ${x.ma_sv}`} disabled={!suaDuoc} checked={x.tin_hoc} onChange={e => luuChuanDauRa(x, x.ngoai_ngu, e.target.checked)} /></td>
          <td>{x.dung_han ? 'Có' : 'Không'}</td><td>{x.du_dieu_kien ? 'Đủ điều kiện' : x.ly_do}</td></tr>)}
          {!hien.length && <tr><td colSpan={13}>Không có sinh viên nào trong phạm vi của bạn.</td></tr>}</tbody></table></div>
    </>}
    {tab === 'da' && <div className="khoi cuon"><table>
      <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Lớp</th><th>Ngành</th><th>Ngày công nhận</th><th>Số quyết định</th><th>Tín chỉ</th><th>TB tích lũy</th><th>Xếp loại</th><th>Đúng hạn</th></tr></thead>
      <tbody>{da.map(d => <tr key={d.ma_sv}><td>{d.ma_sv}</td><td>{d.ho_ten}</td><td>{d.ma_lop}</td><td>{d.ten_nganh}</td><td>{ngay(d.ngay_cong_nhan)}</td><td>{d.so_quyet_dinh}</td>
        <td>{d.tin_chi_tich_luy}</td><td>{d.gpa_tl}</td><td>{d.xep_loai}</td><td>{d.dung_han ? 'Có' : 'Không'}</td></tr>)}
        {!da.length && <tr><td colSpan={10}>Chưa công nhận sinh viên nào.</td></tr>}</tbody></table></div>}
    {tab === 'yeu_cau' && <>
      <p>Tín chỉ tối thiểu và thời gian đào tạo chuẩn của từng ngành. "Đúng hạn" nghĩa là số học kỳ đã có điểm không quá 2 lần số năm chuẩn.</p>
      <div className="khoi cuon"><table>
        <thead><tr><th>Khoa</th><th>Mã</th><th>Ngành</th><th>Tín chỉ tối thiểu</th><th>Số năm chuẩn</th>{suaDuoc && <th />}</tr></thead>
        <tbody>{yc.map(y => <YeuCauDong key={y.id} y={y} suaDuoc={suaDuoc} luu={(tc, nam) => api.luuYeuCau(y.id, tc, nam).then(() => xong('Cập nhật yêu cầu tốt nghiệp của ngành thành công.'), baoLoi)} />)}</tbody></table></div>
    </>}
  </>
}

function YeuCauDong({ y, suaDuoc, luu }: { y: YeuCau; suaDuoc: boolean; luu: (tc: number, nam: number) => void }) {
  const [tc, setTc] = useState(y.tin_chi_toi_thieu)
  const [nam, setNam] = useState(y.so_nam_chuan)
  return <tr><td>{y.ten_khoa}</td><td>{y.ma}</td><td>{y.ten}</td>
    <td>{suaDuoc ? <input type="number" min={1} max={400} value={tc} onChange={e => setTc(Number(e.target.value))} style={{ width: 80 }} /> : y.tin_chi_toi_thieu}</td>
    <td>{suaDuoc ? <input type="number" min={1} max={8} step={0.5} value={nam} onChange={e => setNam(Number(e.target.value))} style={{ width: 70 }} /> : y.so_nam_chuan}</td>
    {suaDuoc && <td><button onClick={() => luu(tc, nam)}>Lưu</button></td>}</tr>
}

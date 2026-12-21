import { useEffect, useState } from 'react'
import { hocVuApi, type HocVu } from '../../api/hocVuApi'
import { diemApi, type DiemDong, type DiemLop } from '../../api/diemApi'

const TRANG_THAI = { NHAP: 'Đang nhập', CHO_DUYET: 'Chờ duyệt', DA_DUYET: 'Đã công bố' }
const KIEU = [[10, 30, 60], [10, 40, 50]]
const so = (v: number | null) => (v === null ? '' : String(v))

export default function KetQuaPage({ quyen }: { quyen: string[] }) {
  const [lop, setLop] = useState<DiemLop[]>([])
  const [cuaToi, setCuaToi] = useState<DiemDong[]>([])
  const [hocVu, setHocVu] = useState<HocVu[]>([])
  const [mo, setMo] = useState<DiemLop | null>(null)
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => setLoi(e.message)
  async function taiBangDiem() {
    const r = await fetch('/api/hoc-vu/bang-diem')
    if (!r.ok) { setLoi((await r.json().catch(() => null))?.message ?? 'Không tải được bảng điểm.'); return }
    setLoi('')
    const url = URL.createObjectURL(await r.blob())
    const a = document.createElement('a')
    a.href = url
    a.download = 'bang-diem.csv'
    a.click()
    URL.revokeObjectURL(url)
  }
  const tai = () => Promise.all([diemApi.lop().then(setLop), diemApi.cuaToi().then(setCuaToi), hocVuApi.cuaToi().then(setHocVu)]).catch(baoLoi)
  useEffect(() => { void tai() }, [])

  if (mo) return <ChiTiet lop={lop.find(l => l.id === mo.id) ?? mo} quyen={quyen} dong={() => { setMo(null); void tai() }} lamMoi={tai} />
  return <>
    <h1>Kết quả học tập</h1>
    {loi && <p role="alert">{loi}</p>}
    {cuaToi.length > 0 && <p><button onClick={() => void taiBangDiem()}>Tải bảng điểm (CSV)</button></p>}
    {hocVu.length > 0 && <div className="khoi cuon"><h2>Điểm trung bình (hệ 4)</h2><table>
      <thead><tr><th>Học kỳ</th><th>TB học kỳ</th><th>Xếp loại kỳ</th><th>TB tích lũy</th><th>Xếp loại tích lũy</th><th>Tín chỉ tích lũy</th><th>Cảnh báo</th></tr></thead>
      <tbody>{hocVu.map(h => <tr key={h.hoc_ky}><td>{h.hoc_ky}</td><td>{h.gpa_hk}</td><td>{h.xep_loai_hk}</td><td>{h.gpa_tl}</td><td>{h.xep_loai_tl}</td><td>{h.tc_tl}</td>
        <td>{h.canh_bao ? `Có: ${h.ly_do ?? ''}` : 'Không'}</td></tr>)}</tbody></table></div>}
    {cuaToi.length > 0 && <div className="khoi cuon"><h2>Điểm của tôi</h2><table>
      <thead><tr><th>Học kỳ</th><th>Lớp</th><th>Học phần</th><th>Tín chỉ</th><th>CC</th><th>GK</th><th>CK</th><th>Tổng kết (10)</th><th>Điểm chữ</th><th>Hệ 4</th></tr></thead>
      <tbody>{cuaToi.map(d => <tr key={d.dang_ky_id}><td>{d.hoc_ky}</td><td>{d.ma_lop}</td><td>{d.ten}</td><td>{d.so_tin_chi}</td>
        <td>{d.diem_cc}</td><td>{d.diem_gk}</td><td>{d.diem_ck}</td><td>{d.tong_ket}</td><td>{d.chu}</td><td>{d.he4}</td></tr>)}</tbody></table></div>}
    {lop.length > 0 && <div className="khoi cuon"><h2>Điểm theo lớp học phần</h2><table>
      <thead><tr><th>Học kỳ</th><th>Lớp</th><th>Học phần</th><th>Sĩ số</th><th>Trọng số CC-GK-CK</th><th>Trạng thái</th><th /></tr></thead>
      <tbody>{lop.map(l => <tr key={l.id}><td>{l.hoc_ky}</td><td>{l.ma}</td><td>{l.ten}</td><td>{l.si_so}</td>
        <td>{l.trong_so_cc}-{l.trong_so_gk}-{l.trong_so_ck}</td><td>{TRANG_THAI[l.trang_thai_diem]}</td><td><button onClick={() => setMo(l)}>Mở</button></td></tr>)}</tbody></table></div>}
    {!cuaToi.length && !lop.length && !loi && <p>Chưa có điểm nào để hiển thị.</p>}
  </>
}

function ChiTiet({ lop, quyen, dong, lamMoi }: { lop: DiemLop; quyen: string[]; dong: () => void; lamMoi: () => Promise<unknown> }) {
  const [ds, setDs] = useState<DiemDong[]>([])
  const [loi, setLoi] = useState('')
  const nhap = lop.la_giang_vien && lop.trang_thai_diem === 'NHAP' && quyen.includes('DIEM_NHAP')
  const duyet = lop.trang_thai_diem === 'CHO_DUYET' && quyen.includes('DIEM_DUYET')
  const baoLoi = (e: Error) => setLoi(e.message)
  const tai = () => diemApi.chiTiet(lop.id).then(setDs, baoLoi)
  useEffect(() => { void tai() }, [])
  const sua = (id: number, k: 'diem_cc' | 'diem_gk' | 'diem_ck', v: string) =>
    setDs(ds.map(d => d.dang_ky_id === id ? { ...d, [k]: v === '' ? null : Number(v) } : d))
  const luu = () => diemApi.luu(lop.id, ds.map(d => ({ id: d.dang_ky_id, cc: d.diem_cc, gk: d.diem_gk, ck: d.diem_ck })))
  const chay = (viec: () => Promise<void>, ve = false) => viec().then(async () => { setLoi(''); if (ve) { dong(); return }
    await Promise.all([lamMoi(), tai()]) }, baoLoi)

  return <>
    <h1>{lop.ma} - {lop.ten}</h1>
    <p>Học kỳ {lop.hoc_ky}. Trạng thái: <strong>{TRANG_THAI[lop.trang_thai_diem]}</strong>. Trọng số chuyên cần - giữa kỳ - cuối kỳ: {lop.trong_so_cc}-{lop.trong_so_gk}-{lop.trong_so_ck}.</p>
    {loi && <p role="alert">{loi}</p>}
    <p className="cong-cu">
      <button onClick={dong}>Quay lại</button>
      {nhap && KIEU.map(([a, b, c]) => <button key={`${a}${b}`} onClick={() => chay(() => diemApi.trongSo(lop.id, a, b, c))}>Trọng số {a}-{b}-{c}</button>)}
      {nhap && <button onClick={() => chay(luu)}>Lưu điểm</button>}
      {nhap && <button onClick={() => confirm('Gửi duyệt sẽ khóa việc sửa điểm. Tiếp tục?') && chay(async () => { await luu(); await diemApi.guiDuyet(lop.id) })}>Lưu và gửi duyệt</button>}
      {duyet && <button onClick={() => chay(() => diemApi.duyet(lop.id), true)}>Phê duyệt và công bố</button>}
      {duyet && <button onClick={() => chay(() => diemApi.traLai(lop.id), true)}>Trả lại</button>}
    </p>
    <div className="khoi cuon"><table>
      <thead><tr><th>Mã sinh viên</th><th>Họ tên</th><th>Chuyên cần</th><th>Giữa kỳ</th><th>Cuối kỳ</th><th>Tổng kết (10)</th><th>Điểm chữ</th><th>Hệ 4</th></tr></thead>
      <tbody>{ds.map(d => <tr key={d.dang_ky_id}><td>{d.ten_dang_nhap}</td><td>{d.ho_ten}</td>
        {(['diem_cc', 'diem_gk', 'diem_ck'] as const).map(k => <td key={k}>{nhap
          ? <input type="number" min={0} max={10} step={0.1} style={{ width: 70 }} value={so(d[k])} onChange={e => sua(d.dang_ky_id, k, e.target.value)} />
          : d[k]}</td>)}
        <td>{d.tong_ket}</td><td>{d.chu}</td><td>{d.he4}</td></tr>)}
        {!ds.length && <tr><td colSpan={8}>Lớp chưa có sinh viên đăng ký.</td></tr>}</tbody></table></div>
    {nhap && <p>Tổng kết chỉ hiện sau khi lưu và đủ ba điểm. Điểm làm tròn một chữ số thập phân.</p>}
  </>
}

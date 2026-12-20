import { useEffect, useState, type FormEvent } from 'react'
import { thoiKhoaBieuApi as api, type Lich, type Phong } from '../../api/thoiKhoaBieuApi'
import type { LuaChon } from '../../api/daoTaoApi'

const THU = [2, 3, 4, 5, 6, 7, 8]
const tenThu = (t: number) => (t === 8 ? 'CN' : `Thứ ${t}`)

export default function ThoiKhoaBieuPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<Lich[]>([])
  const [lop, setLop] = useState<LuaChon[]>([])
  const [phong, setPhong] = useState<Phong[]>([])
  const [loi, setLoi] = useState('')
  const [tab, setTab] = useState<'lich' | 'phong'>('lich')
  const [suaPhong, setSuaPhong] = useState<Partial<Phong> | null>(null)
  const baoLoi = (e: Error) => setLoi(e.message)
  const tai = () => Promise.all([api.lich().then(setDs), suaDuoc ? api.phong().then(setPhong) : 0, suaDuoc ? api.luaChon().then(setLop) : 0]).catch(baoLoi)
  useEffect(() => { void tai() }, [])
  const xong = () => { setLoi(''); return tai() }

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    const so = (k: string) => Number(f.get(k))
    api.luu({ id: 0, lop_id: so('lop'), thu: so('thu'), tiet_bat_dau: so('tiet'), so_tiet: so('so_tiet'), phong_id: so('phong') }).then(xong, baoLoi)
  }

  function luuPhong(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luuPhong({ id: suaPhong?.id ?? 0, ma: String(f.get('ma')), ten: String(f.get('ten')), suc_chua: Number(f.get('suc_chua')) })
      .then(() => { setSuaPhong(null); return xong() }, baoLoi)
  }

  return <>
    <h1>Thời khóa biểu</h1>
    <p>Lịch lặp hằng tuần trong học kỳ. Tiết 1–14, mỗi buổi tối đa 6 tiết.</p>
    {loi && <p role="alert">{loi}</p>}
    {suaDuoc && <p className="cong-cu">
      <button onClick={() => setTab('lich')} disabled={tab === 'lich'}>Lịch học</button>
      <button onClick={() => setTab('phong')} disabled={tab === 'phong'}>Phòng học ({phong.length})</button>
    </p>}
    {suaDuoc && tab === 'lich' && <form className="khoi bieu-mau" onSubmit={luu}>
      <h2>Thêm buổi học</h2>
      <label>Lớp học phần<select name="lop" required><option value="">Chọn</option>{lop.map(l => <option key={l.id} value={l.id}>{l.ten}</option>)}</select></label>
      <label>Thứ<select name="thu">{THU.map(t => <option key={t} value={t}>{tenThu(t)}</option>)}</select></label>
      <label>Tiết bắt đầu<input name="tiet" type="number" min={1} max={14} required /></label>
      <label>Số tiết<input name="so_tiet" type="number" min={1} max={6} required /></label>
      <label>Phòng<select name="phong" required><option value="">Chọn</option>{phong.map(p => <option key={p.id} value={p.id}>{p.ma} ({p.suc_chua} chỗ)</option>)}</select></label>
      {!phong.length && <p role="alert">Chưa có phòng nào. Mở thẻ "Phòng học" để thêm phòng trước.</p>}
      <p><button>Lưu</button></p>
    </form>}
    {tab === 'lich' && <div className="khoi cuon"><table>
      <thead><tr><th>Học kỳ</th><th>Lớp</th><th>Học phần</th><th>Thứ</th><th>Tiết</th><th>Phòng</th><th>Giảng viên</th>{suaDuoc && <th />}</tr></thead>
      <tbody>
        {ds.map(d => <tr key={d.id}><td>{d.hoc_ky}</td><td>{d.ma_lop}</td><td>{d.ten}</td><td>{tenThu(d.thu)}</td>
          <td>{d.tiet_bat_dau}–{d.tiet_bat_dau + d.so_tiet - 1}</td><td>{d.ma_phong}</td><td>{d.giang_vien ?? 'Chưa phân công'}</td>
          {suaDuoc && <td><button onClick={() => confirm('Xóa buổi học này?') && api.xoa(d.id).then(xong, baoLoi)}>Xóa</button></td>}</tr>)}
        {!ds.length && <tr><td colSpan={8}>Chưa có lịch học.</td></tr>}
      </tbody>
    </table></div>}
    {suaDuoc && tab === 'phong' && <>
      <h2>Phòng học</h2>
      <p><button onClick={() => setSuaPhong({})}>Thêm phòng</button></p>
      {suaPhong && <form key={suaPhong.id ?? 0} className="khoi bieu-mau" onSubmit={luuPhong}>
        <label>Mã<input name="ma" required maxLength={20} defaultValue={suaPhong.ma} /></label>
        <label>Tên<input name="ten" required maxLength={200} defaultValue={suaPhong.ten} /></label>
        <label>Sức chứa<input name="suc_chua" type="number" min={1} max={1000} required defaultValue={suaPhong.suc_chua} /></label>
        <p><button>Lưu</button> <button type="button" onClick={() => setSuaPhong(null)}>Hủy</button></p>
      </form>}
      <div className="khoi cuon"><table><thead><tr><th>Mã</th><th>Tên</th><th>Sức chứa</th><th /></tr></thead>
        <tbody>{phong.map(p => <tr key={p.id}><td>{p.ma}</td><td>{p.ten}</td><td>{p.suc_chua}</td><td><button onClick={() => setSuaPhong(p)}>Sửa</button></td></tr>)}</tbody></table></div>
    </>}
  </>
}

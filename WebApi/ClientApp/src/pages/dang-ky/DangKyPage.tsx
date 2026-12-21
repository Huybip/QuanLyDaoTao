import { useEffect, useState, type FormEvent } from 'react'
import { taiChinhApi, type Chan } from '../../api/taiChinhApi'
import { dangKyApi, type Dot, type Lop } from '../../api/dangKyApi'

export function DangKyPage() {
  const [ds, setDs] = useState<Lop[]>([])
  const [loi, setLoi] = useState('')
  const [dangGui, setDangGui] = useState(false)
  const [chan, setChan] = useState<Chan | null>(null)
  const tai = () => dangKyApi.lop().then(setDs, (e: Error) => setLoi(e.message))
  useEffect(() => { void tai(); taiChinhApi.chanCuaToi().then(setChan, () => undefined) }, [])

  async function lam(viec: () => Promise<void>) {
    setDangGui(true)
    setLoi('')
    try { await viec() } catch (e) { setLoi((e as Error).message) }
    await tai()
    setDangGui(false)
  }

  const ky = [...new Set(ds.map(l => l.hoc_ky))]
  return <>
    <h1>Đăng ký tín chỉ</h1>
    {loi && <p role="alert">{loi}</p>}
    {chan?.chan_dang_ky && <p role="alert">Bạn còn nợ học phí quá hạn {chan.so_ngay_qua_han} ngày ({chan.so_tien_no.toLocaleString('vi-VN')} đ) nên chưa đăng ký được. Hãy đóng học phí hoặc liên hệ Phòng Tài chính.</p>}
    {!ds.length && <p>Hiện không có đợt đăng ký đang mở.</p>}
    {ky.map(k => {
      const lop = ds.filter(l => l.hoc_ky === k)
      const tong = lop.filter(l => l.da_chon).reduce((t, l) => t + l.so_tin_chi, 0)
      const max = lop.find(l => l.tin_chi_toi_da)?.tin_chi_toi_da
      return <div key={k} className="khoi cuon bieu-mau-rong">
        <h2>Học kỳ {k}: {tong}{max ? ` / ${max}` : ''} tín chỉ</h2>
        <table><thead><tr><th>Mã lớp</th><th>Học phần</th><th>Tín chỉ</th><th>Giảng viên</th><th>Lịch học</th><th>Sĩ số</th><th /></tr></thead>
          <tbody>{lop.map(l => <tr key={l.lop_id}><td>{l.ma}</td><td>{l.ten}</td><td>{l.so_tin_chi}</td><td>{l.giang_vien ?? 'Chưa phân công'}</td><td>{l.lich ?? 'Chưa xếp lịch'}</td>
            <td>{l.da_dang_ky}/{l.si_so_toi_da}</td>
            <td>{!l.dang_mo ? 'Đã đăng ký' : l.da_chon
              ? <button disabled={dangGui} onClick={() => confirm(`Hủy lớp ${l.ma}?`) && lam(() => dangKyApi.huy(l.lop_id))}>Hủy</button>
              : <button disabled={dangGui || !!chan?.chan_dang_ky || l.da_dang_ky >= l.si_so_toi_da} onClick={() => lam(() => dangKyApi.dangKy(l.lop_id))}>Đăng ký</button>}</td></tr>)}
          </tbody></table>
      </div>
    })}
  </>
}

export function DotDangKyPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<Dot[]>([])
  const [sua, setSua] = useState<Partial<Dot> | null>(null)
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => setLoi(e.message)
  const tai = () => dangKyApi.dot().then(setDs, baoLoi)
  useEffect(() => { void tai() }, [])
  const gio = (s: string) => new Date(s).toLocaleString('vi-VN')

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    dangKyApi.luuDot({
      id: sua?.id ?? 0, hoc_ky: String(f.get('hoc_ky')), tu_ngay: String(f.get('tu_ngay')),
      den_ngay: String(f.get('den_ngay')), tin_chi_toi_da: Number(f.get('max')),
    }).then(() => { setSua(null); setLoi(''); return tai() }, baoLoi)
  }

  return <>
    <h1>Đợt đăng ký</h1>
    {suaDuoc && <p><button onClick={() => setSua({})}>Thêm đợt</button></p>}
    {loi && <p role="alert">{loi}</p>}
    {sua && <form key={sua.id ?? 0} className="khoi bieu-mau" onSubmit={luu}>
      <label>Học kỳ (đúng như ở lớp học phần)<input name="hoc_ky" required maxLength={20} placeholder="2026-2027.1" defaultValue={sua.hoc_ky} /></label>
      <label>Mở từ<input name="tu_ngay" type="datetime-local" required defaultValue={sua.tu_ngay?.slice(0, 16)} /></label>
      <label>Đóng lúc<input name="den_ngay" type="datetime-local" required defaultValue={sua.den_ngay?.slice(0, 16)} /></label>
      <label>Tín chỉ tối đa<input name="max" type="number" min={1} max={50} required defaultValue={sua.tin_chi_toi_da ?? 25} /></label>
      <p><button>Lưu</button> <button type="button" onClick={() => setSua(null)}>Hủy</button></p>
    </form>}
    <div className="khoi cuon"><table><thead><tr><th>Học kỳ</th><th>Mở từ</th><th>Đóng lúc</th><th>Tín chỉ tối đa</th><th /></tr></thead>
      <tbody>{ds.map(d => <tr key={d.id}><td>{d.hoc_ky}</td><td>{gio(d.tu_ngay)}</td><td>{gio(d.den_ngay)}</td><td>{d.tin_chi_toi_da}</td>
        <td>{suaDuoc && <button onClick={() => setSua(d)}>Sửa</button>}</td></tr>)}</tbody></table></div>
  </>
}

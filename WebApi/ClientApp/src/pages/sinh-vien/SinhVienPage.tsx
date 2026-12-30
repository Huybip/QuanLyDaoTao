import { useEffect, useState, type FormEvent } from 'react'
import { sinhVienApi as api, type Lop, type SinhVien } from '../../api/sinhVienApi'
import type { LuaChon } from '../../api/daoTaoApi'

export const TRANG_THAI: Record<string, string> = { DANG_HOC: 'Đang học', BAO_LUU: 'Bảo lưu', THOI_HOC: 'Thôi học', TOT_NGHIEP: 'Đã tốt nghiệp' }

export function SinhVienPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [tab, setTab] = useState<'sv' | 'lop'>('sv')
  const [sv, setSv] = useState<SinhVien[]>([])
  const [lop, setLop] = useState<Lop[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [tuKhoa, setTuKhoa] = useState('')
  const [suaSv, setSuaSv] = useState<Partial<SinhVien> | null>(null)
  const [suaLop, setSuaLop] = useState<Partial<Lop> | null>(null)
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const taiLop = () => api.lop().then(setLop, baoLoi)
  const taiSv = () => api.danhSach(tuKhoa).then(setSv, baoLoi)
  const taiLc = () => suaDuoc ? api.luaChon().then(setLc, baoLoi) : Promise.resolve()
  useEffect(() => { void taiLop(); void taiLc() }, [])
  useEffect(() => { void taiSv() }, [tuKhoa])
  const nhom = (n: string) => lc.filter(x => x.nhom === n)
  const xong = async (thongDiep: string) => {
    setLoi('')
    setSuaSv(null)
    setSuaLop(null)
    await Promise.all([taiLop(), taiSv(), taiLc()])
    setTin(thongDiep)
  }

  function luuSv(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luu({ id: suaSv?.id ?? 0, tai_khoan_id: Number(f.get('tk') ?? suaSv?.tai_khoan_id), ma_sv: String(f.get('ma_sv')), lop_id: Number(f.get('lop')), trang_thai: String(f.get('tt')) })
      .then(() => xong(suaSv?.id ? 'Cập nhật hồ sơ sinh viên thành công.' : 'Tạo hồ sơ sinh viên thành công.'), baoLoi)
  }

  function luuLop(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luuLop({ id: suaLop?.id ?? 0, ma: String(f.get('ma')), ten: String(f.get('ten')), nganh_id: Number(f.get('nganh')), khoa_hoc: Number(f.get('khoa')), co_van_id: Number(f.get('cv')) || null })
      .then(() => xong(suaLop?.id ? 'Cập nhật lớp hành chính thành công.' : 'Tạo lớp hành chính thành công.'), baoLoi)
  }

  return <>
    <h1>Quản lý sinh viên</h1>
    <p className="cong-cu">
      <button onClick={() => setTab('sv')} disabled={tab === 'sv'}>Sinh viên</button>
      <button onClick={() => setTab('lop')} disabled={tab === 'lop'}>Lớp hành chính</button>
    </p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {tab === 'sv' && <>
      <p className="cong-cu">
        <input aria-label="Tìm sinh viên" placeholder="Tìm theo mã hoặc họ tên" value={tuKhoa} onChange={e => setTuKhoa(e.target.value)} />
        {suaDuoc && <button onClick={() => setSuaSv({})}>Thêm hồ sơ</button>}
      </p>
      {suaSv && <form key={suaSv.id ?? 0} className="khoi bieu-mau" onSubmit={luuSv}>
        {!suaSv.id && <label>Tài khoản sinh viên<select name="tk" required><option value="">Chọn</option>{nhom('TK').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>}
        {!suaSv.id && !nhom('TK').length && <p role="alert">Chưa có tài khoản vai trò Sinh viên nào chưa có hồ sơ. Tạo tài khoản ở Quản lý người dùng trước.</p>}
        <label>Mã sinh viên<input name="ma_sv" required maxLength={20} defaultValue={suaSv.ma_sv} /></label>
        <label>Lớp hành chính<select name="lop" required defaultValue={suaSv.lop_id ?? ''}><option value="">Chọn</option>{nhom('LOP').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
        <label>Trạng thái<select name="tt" defaultValue={suaSv.trang_thai ?? 'DANG_HOC'}>{Object.entries(TRANG_THAI).map(([k, v]) => <option key={k} value={k}>{v}</option>)}</select></label>
        <p><button>Lưu</button> <button type="button" onClick={() => setSuaSv(null)}>Hủy</button></p>
      </form>}
      <div className="khoi cuon"><table>
        <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Ngành</th><th>Khóa</th><th>Lớp</th><th>Cố vấn học tập</th><th>Trạng thái</th>{suaDuoc && <th />}</tr></thead>
        <tbody>{sv.map(s => <tr key={s.id}><td>{s.ma_sv}</td><td>{s.ho_ten}</td><td>{s.ten_nganh}</td><td>K{s.khoa_hoc}</td><td>{s.ma_lop}</td><td>{s.ten_co_van ?? 'Chưa có'}</td><td>{TRANG_THAI[s.trang_thai]}</td>
          {suaDuoc && <td><button onClick={() => setSuaSv(s)}>Sửa</button></td>}</tr>)}
          {!sv.length && <tr><td colSpan={8}>Chưa có sinh viên trong phạm vi của bạn.</td></tr>}</tbody></table></div>
    </>}
    {tab === 'lop' && <>
      {suaDuoc && <p><button onClick={() => setSuaLop({})}>Thêm lớp</button></p>}
      {suaLop && <form key={suaLop.id ?? 0} className="khoi bieu-mau" onSubmit={luuLop}>
        <label>Mã lớp<input name="ma" required maxLength={20} defaultValue={suaLop.ma} /></label>
        <label>Tên lớp<input name="ten" required maxLength={200} defaultValue={suaLop.ten} /></label>
        <label>Ngành<select name="nganh" required defaultValue={suaLop.nganh_id ?? ''}><option value="">Chọn</option>{nhom('NGANH').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
        <label>Khóa (số, ví dụ 62)<input name="khoa" type="number" min={1} max={99} required defaultValue={suaLop.khoa_hoc} /></label>
        <label>Cố vấn học tập<select name="cv" defaultValue={suaLop.co_van_id ?? ''}><option value="">Chưa có</option>{nhom('CVHT').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
        <p><button>Lưu</button> <button type="button" onClick={() => setSuaLop(null)}>Hủy</button></p>
      </form>}
      <div className="khoi cuon"><table>
        <thead><tr><th>Mã lớp</th><th>Tên</th><th>Ngành</th><th>Khóa</th><th>Cố vấn học tập</th><th>Sĩ số</th>{suaDuoc && <th />}</tr></thead>
        <tbody>{lop.map(l => <tr key={l.id}><td>{l.ma}</td><td>{l.ten}</td><td>{l.ten_nganh}</td><td>K{l.khoa_hoc}</td><td>{l.ten_co_van ?? 'Chưa có'}</td><td>{l.si_so}</td>
          {suaDuoc && <td><button onClick={() => setSuaLop(l)}>Sửa</button></td>}</tr>)}
          {!lop.length && <tr><td colSpan={7}>Chưa có lớp hành chính trong phạm vi của bạn.</td></tr>}</tbody></table></div>
    </>}
  </>
}

export function HoSoPage() {
  const [sv, setSv] = useState<SinhVien | null>()
  const [loi, setLoi] = useState('')
  useEffect(() => { api.cuaToi().then(setSv, (e: Error) => setLoi(e.message)) }, [])
  return <>
    <h1>Hồ sơ của tôi</h1>
    {loi && <p role="alert">{loi}</p>}
    {sv === null && <p>Chưa có hồ sơ sinh viên. Hãy liên hệ Phòng Đào tạo.</p>}
    {sv && <div className="khoi"><table><tbody>
      {([['Họ tên', sv.ho_ten], ['Mã sinh viên', sv.ma_sv], ['Ngành', sv.ten_nganh], ['Khóa', `K${sv.khoa_hoc}`], ['Lớp hành chính', sv.ma_lop],
        ['Cố vấn học tập', sv.ten_co_van ?? 'Chưa có'], ['Trạng thái', TRANG_THAI[sv.trang_thai]]] as const).map(([k, v]) => <tr key={k}><th>{k}</th><td>{v}</td></tr>)}
    </tbody></table></div>}
  </>
}

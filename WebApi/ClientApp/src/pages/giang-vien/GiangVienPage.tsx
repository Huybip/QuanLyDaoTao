import { useEffect, useState, type FormEvent } from 'react'
import { giangVienApi as api, type GiangVien } from '../../api/giangVienApi'
import type { LuaChon } from '../../api/daoTaoApi'

export const TRANG_THAI_GV: Record<string, string> = { DANG_DAY: 'Đang dạy', NGHI_PHEP: 'Nghỉ phép', NGHI_VIEC: 'Nghỉ việc' }

export default function GiangVienPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<GiangVien[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [tuKhoa, setTuKhoa] = useState('')
  const [hocKy, setHocKy] = useState('')
  const [sua, setSua] = useState<Partial<GiangVien> | null>(null)
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => api.danhSach(tuKhoa, hocKy).then(setDs, baoLoi)
  const taiLc = () => suaDuoc ? api.luaChon().then(setLc, baoLoi) : Promise.resolve()
  useEffect(() => { void taiLc() }, [])
  useEffect(() => { void tai() }, [tuKhoa, hocKy])
  const xong = async (thongDiep: string) => {
    setLoi('')
    setSua(null)
    await Promise.all([tai(), taiLc()])
    setTin(thongDiep)
  }

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luu({ id: sua?.id ?? 0, tai_khoan_id: Number(f.get('tk') ?? sua?.tai_khoan_id), ma_gv: String(f.get('ma_gv')), hoc_vi: String(f.get('hoc_vi')) || null, trang_thai: String(f.get('tt')) })
      .then(() => xong(sua?.id ? 'Cập nhật hồ sơ giảng viên thành công.' : 'Tạo hồ sơ giảng viên thành công.'), baoLoi)
  }

  return <>
    <h1>Quản lý giảng viên</h1>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <p className="cong-cu">
      <input aria-label="Tìm giảng viên" placeholder="Tìm theo mã hoặc họ tên" value={tuKhoa} onChange={e => setTuKhoa(e.target.value)} />
      <input aria-label="Học kỳ" placeholder="Học kỳ (trống: mới nhất)" maxLength={20} value={hocKy} onChange={e => setHocKy(e.target.value)} />
      {suaDuoc && <button onClick={() => setSua({})}>Thêm hồ sơ</button>}
    </p>
    {sua && <form key={sua.id ?? 0} className="khoi bieu-mau" onSubmit={luu}>
      {!sua.id && <label>Tài khoản giảng viên<select name="tk" required><option value="">Chọn</option>{lc.map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>}
      {!sua.id && !lc.length && <p role="alert">Chưa có tài khoản vai trò Giảng viên, đã gán bộ môn, mà chưa có hồ sơ. Tạo tài khoản ở Quản lý người dùng rồi gán bộ môn ở Khoa &amp; Bộ môn.</p>}
      <label>Mã giảng viên<input name="ma_gv" required maxLength={20} defaultValue={sua.ma_gv} /></label>
      <label>Học vị<input name="hoc_vi" maxLength={50} defaultValue={sua.hoc_vi ?? ''} /></label>
      <label>Trạng thái<select name="tt" defaultValue={sua.trang_thai ?? 'DANG_DAY'}>{Object.entries(TRANG_THAI_GV).map(([k, v]) => <option key={k} value={k}>{v}</option>)}</select></label>
      <p><button>Lưu</button> <button type="button" onClick={() => setSua(null)}>Hủy</button></p>
    </form>}
    <div className="khoi cuon"><table>
      <thead><tr><th>Mã GV</th><th>Họ tên</th><th>Bộ môn</th><th>Học vị</th><th>Học kỳ</th><th>Số lớp</th><th>Tín chỉ</th><th>Trạng thái</th>{suaDuoc && <th />}</tr></thead>
      <tbody>{ds.map(g => <tr key={g.id}><td>{g.ma_gv}</td><td>{g.ho_ten}</td><td>{g.ten_bo_mon}</td><td>{g.hoc_vi}</td><td>{g.hoc_ky}</td><td>{g.so_lop}</td><td>{g.tong_tin_chi}</td><td>{TRANG_THAI_GV[g.trang_thai]}</td>
        {suaDuoc && <td><button onClick={() => setSua(g)}>Sửa</button></td>}</tr>)}
        {!ds.length && <tr><td colSpan={9}>Chưa có giảng viên trong phạm vi của bạn.</td></tr>}</tbody></table></div>
  </>
}

import { useEffect, useState, type FormEvent } from 'react'
import { PlusIcon } from '@primer/octicons-react'
import { sinhVienApi as api, type Lop, type SinhVien } from '../../api/sinhVienApi'
import type { LuaChon } from '../../api/daoTaoApi'
import { HopThoai, NutLuu } from '../tong-quan/HopThoai'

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
    <div className="dt-dau">
      <div>
        <h1>Quản lý sinh viên</h1>
        <p>Quản lý hồ sơ sinh viên và danh sách lớp hành chính</p>
      </div>
      {suaDuoc && (
        <button type="button" className="dt-nut-chinh" onClick={() => tab === 'sv' ? setSuaSv({}) : setSuaLop({})}>
          <PlusIcon size={14} /> {tab === 'sv' ? 'Thêm hồ sơ mới' : 'Thêm lớp mới'}
        </button>
      )}
    </div>

    <p className="cong-cu">
      <button onClick={() => setTab('sv')} disabled={tab === 'sv'}>Sinh viên</button>
      <button onClick={() => setTab('lop')} disabled={tab === 'lop'}>Lớp hành chính</button>
      {tab === 'sv' && (
        <input aria-label="Tìm sinh viên" placeholder="Tìm theo mã hoặc họ tên" value={tuKhoa} onChange={e => setTuKhoa(e.target.value)} />
      )}
    </p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}

    {tab === 'sv' && (
      <div className="khoi cuon"><table className="tq-bang">
        <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Ngành</th><th>Khóa</th><th>Lớp</th><th>Cố vấn học tập</th><th>Trạng thái</th>{suaDuoc && <th>Thao tác</th>}</tr></thead>
        <tbody>{sv.map(s => <tr key={s.id}><td><strong>{s.ma_sv}</strong></td><td>{s.ho_ten}</td><td>{s.ten_nganh}</td><td>K{s.khoa_hoc}</td><td>{s.ma_lop}</td><td>{s.ten_co_van ?? 'Chưa có'}</td><td>{TRANG_THAI[s.trang_thai]}</td>
          {suaDuoc && <td><button type="button" className="dt-nut-sua" onClick={() => setSuaSv(s)}>Sửa</button></td>}</tr>)}
          {!sv.length && <tr><td colSpan={8}>Chưa có sinh viên trong phạm vi của bạn.</td></tr>}</tbody></table></div>
    )}

    {tab === 'lop' && (
      <div className="khoi cuon"><table className="tq-bang">
        <thead><tr><th>Mã lớp</th><th>Tên</th><th>Ngành</th><th>Khóa</th><th>Cố vấn học tập</th><th>Sĩ số</th>{suaDuoc && <th>Thao tác</th>}</tr></thead>
        <tbody>{lop.map(l => <tr key={l.id}><td><strong>{l.ma}</strong></td><td>{l.ten}</td><td>{l.ten_nganh}</td><td>K{l.khoa_hoc}</td><td>{l.ten_co_van ?? 'Chưa có'}</td><td>{l.si_so}</td>
          {suaDuoc && <td><button type="button" className="dt-nut-sua" onClick={() => setSuaLop(l)}>Sửa</button></td>}</tr>)}
          {!lop.length && <tr><td colSpan={7}>Chưa có lớp hành chính trong phạm vi của bạn.</td></tr>}</tbody></table></div>
    )}

    <HopThoai
      mo={suaSv !== null}
      loai={suaSv?.id ? 'sua' : 'them'}
      tieuDe={suaSv?.id ? 'Chỉnh sửa hồ sơ sinh viên' : 'Thêm mới hồ sơ sinh viên'}
      moTa="Khai báo mã sinh viên, lớp hành chính và trạng thái học tập"
      nho
      onDong={() => setSuaSv(null)}
    >
      {suaSv && (
        <form key={suaSv.id ?? 0} onSubmit={luuSv}>
          <div className="ht-than">
            {suaSv.id && (
              <div className="ht-tom-tat">
                <div className="ht-tom-tat-trai">
                  <span className="ht-ma-tag">{suaSv.ma_sv}</span>
                  <span className="ht-tom-tat-ten">{suaSv.ho_ten}</span>
                </div>
                <span className="ht-tom-tat-phu">{suaSv.ma_lop}</span>
              </div>
            )}
            <div className="ht-luoi-2">
              {!suaSv.id && (
                <div className="ht-truong ht-truong-rong">
                  <label className="ht-nhan" htmlFor="sv-tk">Tài khoản sinh viên<span className="ht-bat-buoc">*</span></label>
                  <select id="sv-tk" name="tk" className="ht-o-chon" required>
                    <option value="">Chọn tài khoản</option>
                    {nhom('TK').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                  </select>
                  {!nhom('TK').length && <p role="alert" style={{ margin: '4px 0 0', fontSize: 12 }}>Chưa có tài khoản vai trò Sinh viên nào chưa có hồ sơ.</p>}
                </div>
              )}
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="sv-ma">Mã sinh viên<span className="ht-bat-buoc">*</span></label>
                <input id="sv-ma" name="ma_sv" className="ht-o-nhap" required maxLength={20} defaultValue={suaSv.ma_sv} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="sv-tt">Trạng thái</label>
                <select id="sv-tt" name="tt" className="ht-o-chon" defaultValue={suaSv.trang_thai ?? 'DANG_HOC'}>
                  {Object.entries(TRANG_THAI).map(([k, v]) => <option key={k} value={k}>{v}</option>)}
                </select>
              </div>
              <div className="ht-truong ht-truong-rong">
                <label className="ht-nhan" htmlFor="sv-lop">Lớp hành chính<span className="ht-bat-buoc">*</span></label>
                <select id="sv-lop" name="lop" className="ht-o-chon" required defaultValue={suaSv.lop_id ?? ''}>
                  <option value="">Chọn lớp hành chính</option>
                  {nhom('LOP').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                </select>
              </div>
            </div>
          </div>
          <footer className="ht-chan">
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => setSuaSv(null)}>Hủy bỏ</button>
              <NutLuu nhan={suaSv.id ? 'Lưu thay đổi' : 'Lưu hồ sơ mới'} />
            </div>
          </footer>
        </form>
      )}
    </HopThoai>

    <HopThoai
      mo={suaLop !== null}
      loai={suaLop?.id ? 'sua' : 'them'}
      tieuDe={suaLop?.id ? 'Chỉnh sửa lớp hành chính' : 'Thêm mới lớp hành chính'}
      moTa="Khai báo mã lớp, ngành đào tạo, khóa và cố vấn học tập"
      onDong={() => setSuaLop(null)}
    >
      {suaLop && (
        <form key={suaLop.id ?? 0} onSubmit={luuLop}>
          <div className="ht-than">
            <div className="ht-luoi-2">
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="lhc-ma">Mã lớp<span className="ht-bat-buoc">*</span></label>
                <input id="lhc-ma" name="ma" className="ht-o-nhap" required maxLength={20} defaultValue={suaLop.ma} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="lhc-khoa">Khóa (VD: 62)<span className="ht-bat-buoc">*</span></label>
                <input id="lhc-khoa" name="khoa" type="number" min={1} max={99} className="ht-o-nhap" required defaultValue={suaLop.khoa_hoc} />
              </div>
              <div className="ht-truong ht-truong-rong">
                <label className="ht-nhan" htmlFor="lhc-ten">Tên lớp<span className="ht-bat-buoc">*</span></label>
                <input id="lhc-ten" name="ten" className="ht-o-nhap" required maxLength={200} defaultValue={suaLop.ten} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="lhc-nganh">Ngành<span className="ht-bat-buoc">*</span></label>
                <select id="lhc-nganh" name="nganh" className="ht-o-chon" required defaultValue={suaLop.nganh_id ?? ''}>
                  <option value="">Chọn ngành</option>
                  {nhom('NGANH').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                </select>
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="lhc-cv">Cố vấn học tập</label>
                <select id="lhc-cv" name="cv" className="ht-o-chon" defaultValue={suaLop.co_van_id ?? ''}>
                  <option value="">Chưa có</option>
                  {nhom('CVHT').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                </select>
              </div>
            </div>
          </div>
          <footer className="ht-chan">
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => setSuaLop(null)}>Hủy bỏ</button>
              <NutLuu nhan={suaLop.id ? 'Lưu thay đổi' : 'Lưu lớp mới'} />
            </div>
          </footer>
        </form>
      )}
    </HopThoai>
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

import { useEffect, useState, type FormEvent } from 'react'
import { ctdtApi as api, type Ctdt, type Nhom, type TienDo, type TienQuyet } from '../../api/ctdtApi'
import type { LuaChon } from '../../api/daoTaoApi'

const LOAI = { BAT_BUOC: 'Bắt buộc', TU_CHON: 'Tự chọn' }
const TT = { DA_DAT: 'Đã đạt', KHONG_DAT: 'Chưa đạt (F)', DANG_HOC: 'Đang học', CHUA_HOC: 'Chưa học' }

function BangTienDo({ ds }: { ds: TienDo[] }) {
  if (!ds.length) return <p>Chưa có chương trình đào tạo cho ngành này, hoặc không tìm thấy sinh viên trong phạm vi của bạn.</p>
  const bb = ds.filter(d => d.loai === 'BAT_BUOC')
  const bbDat = bb.filter(d => d.trang_thai === 'DA_DAT')
  const tcTuChon = ds.filter(d => d.loai === 'TU_CHON' && d.trang_thai === 'DA_DAT').reduce((t, d) => t + d.so_tin_chi, 0)
  const tcDat = ds.filter(d => d.trang_thai === 'DA_DAT').reduce((t, d) => t + d.so_tin_chi, 0)
  const yeuCau = ds[0].tin_chi_tu_chon_toi_thieu
  const thieu = bb.filter(d => d.trang_thai !== 'DA_DAT')
  return <>
    <p>Ngành {ds[0].ten_nganh}. Bắt buộc đạt <strong>{bbDat.length}/{bb.length}</strong> học phần. Tự chọn đạt <strong>{tcTuChon}/{yeuCau}</strong> tín chỉ. Tín chỉ đạt trong chương trình: <strong>{tcDat}</strong>. Tổng tín chỉ tốt nghiệp tối thiểu: {ds[0].tin_chi_toi_thieu}.</p>
    {thieu.length > 0 && <p>Còn thiếu học phần bắt buộc: {thieu.map(d => d.ma).join(', ')}.</p>}
    {[...new Map(ds.filter(d => d.nhom).map(d => [d.nhom, d])).values()].map(n => {
      const dat = ds.filter(d => d.nhom === n.nhom && d.trang_thai === 'DA_DAT')
      return <p key={n.nhom}>Nhóm {n.nhom}: đạt {dat.length}/{n.so_mon_toi_thieu} môn, {dat.reduce((t, d) => t + d.so_tin_chi, 0)}/{n.tin_chi_nhom} tín chỉ.</p>
    })}
    <div className="khoi cuon"><table>
      <thead><tr><th>Kỳ gợi ý</th><th>Mã</th><th>Học phần</th><th>Tín chỉ</th><th>Loại</th><th>Tiên quyết</th><th>Trạng thái</th><th>Điểm</th></tr></thead>
      <tbody>{ds.map(d => <tr key={d.ma}><td>{d.hoc_ky_goi_y}</td><td>{d.ma}</td><td>{d.ten}</td><td>{d.so_tin_chi}</td><td>{LOAI[d.loai]}{d.nhom ? ` (${d.nhom})` : ''}</td>
        <td>{d.tien_quyet}{d.tien_quyet && !d.du_tien_quyet && d.trang_thai !== 'DA_DAT' ? ' (chưa đạt tiên quyết)' : ''}</td><td>{TT[d.trang_thai]}</td><td>{d.tong_ket !== null ? `${d.tong_ket} (${d.chu})` : ''}</td></tr>)}</tbody></table></div>
  </>
}

export function TienDoPage() {
  const [ds, setDs] = useState<TienDo[]>([])
  const [loi, setLoi] = useState('')
  useEffect(() => { api.tienDo().then(setDs, (e: Error) => setLoi(e.message)) }, [])
  return <>
    <h1>Tiến độ học tập</h1>
    {loi && <p role="alert">{loi}</p>}
    <p>Tính trên điểm đã được công bố. Muốn đăng ký một học phần có tiên quyết, bạn cần đạt học phần tiên quyết trước.</p>
    <BangTienDo ds={ds} />
  </>
}

export default function CtdtPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [tab, setTab] = useState<'ct' | 'tq' | 'sv'>('ct')
  const [lc, setLc] = useState<LuaChon[]>([])
  const [nganh, setNganh] = useState(0)
  const [ct, setCt] = useState<Ctdt[]>([])
  const [khoa, setKhoa] = useState(0)
  const [nhom, setNhom] = useState<Nhom[]>([])
  const [tq, setTq] = useState<TienQuyet[]>([])
  const [maSv, setMaSv] = useState('')
  const [tienDo, setTienDo] = useState<TienDo[] | null>(null)
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const taiCt = () => (nganh ? Promise.all([api.chuongTrinh(nganh, khoa).then(setCt), api.nhom(nganh, khoa).then(setNhom)]).catch(baoLoi) : Promise.resolve())
  const taiTq = () => api.tienQuyet().then(setTq, baoLoi)
  useEffect(() => { api.luaChon().then(l => { setLc(l); setNganh(l.find(x => x.nhom === 'NGANH')?.id ?? 0) }, baoLoi); void taiTq() }, [])
  useEffect(() => { void taiCt() }, [nganh, khoa])
  const xong = async (thongDiep: string) => {
    setLoi('')
    await Promise.all([taiCt(), taiTq()])
    setTin(thongDiep)
  }
  const ds = (n: string) => lc.filter(x => x.nhom === n)

  function them(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luu(nganh, khoa, Number(f.get('hp')), String(f.get('loai')), Number(f.get('ky')) || null, Number(f.get('nhom')) || null).then(() => { form.reset(); return xong('Lưu học phần vào chương trình thành công.') }, baoLoi)
  }
  function themNhom(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luuNhom({ nganh_id: nganh, khoa_hoc: khoa, ten: String(f.get('ten')), so_mon_toi_thieu: Number(f.get('mon')), tin_chi_toi_thieu: Number(f.get('tc')) }).then(() => { form.reset(); return xong('Lưu nhóm tự chọn thành công.') }, baoLoi)
  }
  function saoChep(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const tu = Number(new FormData(e.currentTarget).get('tu'))
    api.saoChep(nganh, tu, khoa).then(() => xong('Sao chép chương trình đào tạo thành công.'), baoLoi)
  }
  function themTq(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luuTienQuyet(Number(f.get('hp')), Number(f.get('tq')), String(f.get('loai'))).then(() => xong('Thêm học phần tiên quyết thành công.'), baoLoi)
  }

  return <>
    <h1>Chương trình đào tạo</h1>
    <p className="cong-cu">
      <button onClick={() => setTab('ct')} disabled={tab === 'ct'}>Chương trình theo ngành</button>
      <button onClick={() => setTab('tq')} disabled={tab === 'tq'}>Học phần tiên quyết</button>
      <button onClick={() => setTab('sv')} disabled={tab === 'sv'}>Tiến độ sinh viên</button>
    </p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {tab === 'ct' && <>
      <p className="cong-cu"><label>Ngành <select value={nganh} onChange={e => setNganh(Number(e.target.value))}>{ds('NGANH').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
        {suaDuoc && nganh > 0 && <label>Tín chỉ tự chọn tối thiểu <input type="number" min={0} max={200} defaultValue={ct[0]?.tin_chi_tu_chon_toi_thieu ?? 0} key={`${nganh}-${ct[0]?.tin_chi_tu_chon_toi_thieu}`} style={{ width: 70 }}
          onBlur={e => api.tuChon(nganh, Number(e.target.value)).then(() => xong('Cập nhật tín chỉ tự chọn tối thiểu thành công.'), baoLoi)} /></label>}</p>
      <p className="cong-cu"><label>Khóa (0 = dùng chung cho khóa chưa có chương trình riêng) <input type="number" min={0} max={99} value={khoa} onChange={e => setKhoa(Number(e.target.value))} style={{ width: 70 }} /></label></p>
      {suaDuoc && !ct.length && khoa > 0 && <form className="cong-cu" onSubmit={saoChep}><label>Sao chép từ khóa <input name="tu" type="number" min={0} max={99} defaultValue={0} style={{ width: 70 }} /></label><button>Sao chép sang K{khoa}</button></form>}
      <div className="khoi cuon"><h2>Nhóm tự chọn</h2><table><thead><tr><th>Nhóm</th><th>Số môn tối thiểu</th><th>Tín chỉ tối thiểu</th>{suaDuoc && <th />}</tr></thead>
        <tbody>{nhom.map(n => <tr key={n.id}><td>{n.ten}</td><td>{n.so_mon_toi_thieu}</td><td>{n.tin_chi_toi_thieu}</td>
          {suaDuoc && <td><button onClick={() => confirm('Xóa nhóm này?') && api.xoaNhom(n.id).then(() => xong('Xóa nhóm tự chọn thành công.'), baoLoi)}>Xóa</button></td>}</tr>)}
          {!nhom.length && <tr><td colSpan={4}>Chưa có nhóm.</td></tr>}</tbody></table></div>
      {suaDuoc && <form className="khoi bieu-mau" onSubmit={themNhom}>
        <label>Tên nhóm (trùng tên thì cập nhật)<input name="ten" required maxLength={100} /></label>
        <label>Số môn tối thiểu<input name="mon" type="number" min={0} max={50} defaultValue={0} required /></label>
        <label>Tín chỉ tối thiểu<input name="tc" type="number" min={0} max={200} defaultValue={0} required /></label>
        <p><button>Lưu nhóm</button></p>
      </form>}
      {suaDuoc && <form className="khoi bieu-mau" onSubmit={them}>
        <h2>Thêm hoặc đổi học phần trong chương trình</h2>
        <label>Học phần (đã được duyệt)<select name="hp" required><option value="">Chọn</option>{ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
        <label>Loại<select name="loai"><option value="BAT_BUOC">Bắt buộc</option><option value="TU_CHON">Tự chọn</option></select></label>
        <label>Nhóm (chỉ cho tự chọn)<select name="nhom"><option value="">Không thuộc nhóm</option>{nhom.map(n => <option key={n.id} value={n.id}>{n.ten}</option>)}</select></label>
        <label>Học kỳ gợi ý (1 đến 16)<input name="ky" type="number" min={1} max={16} /></label>
        <p><button>Lưu</button></p>
      </form>}
      <div className="khoi cuon"><table>
        <thead><tr><th>Kỳ gợi ý</th><th>Mã</th><th>Học phần</th><th>Tín chỉ</th><th>Loại</th><th>Tiên quyết</th>{suaDuoc && <th />}</tr></thead>
        <tbody>{ct.map(c => <tr key={c.hoc_phan_id}><td>{c.hoc_ky_goi_y}</td><td>{c.ma}</td><td>{c.ten}</td><td>{c.so_tin_chi}</td><td>{LOAI[c.loai]}{c.nhom ? ` (${c.nhom})` : ''}</td><td>{c.tien_quyet}</td>
          {suaDuoc && <td><button onClick={() => confirm('Bỏ học phần này khỏi chương trình?') && api.xoa(nganh, khoa, c.hoc_phan_id).then(() => xong('Bỏ học phần khỏi chương trình thành công.'), baoLoi)}>Bỏ</button></td>}</tr>)}
          {!ct.length && <tr><td colSpan={7}>Ngành này chưa có chương trình đào tạo.</td></tr>}</tbody></table></div>
    </>}
    {tab === 'tq' && <>
      <p>Tiên quyết dùng chung cho mọi ngành. Sinh viên chưa đạt (điểm D trở lên, đã công bố) học phần tiên quyết thì chưa đăng ký được học phần này.</p>
      {suaDuoc && <form className="khoi bieu-mau" onSubmit={themTq}>
        <label>Học phần<select name="hp" required><option value="">Chọn</option>{ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
        <label>Phải đạt trước<select name="tq" required><option value="">Chọn</option>{ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
        <label>Điều kiện<select name="loai"><option value="DAT">Phải đạt</option><option value="HOC_TRUOC">Chỉ cần đã học trước</option></select></label>
        <p><button>Thêm tiên quyết</button></p>
      </form>}
      <div className="khoi cuon"><table><thead><tr><th>Học phần</th><th>Phải đạt trước</th>{suaDuoc && <th />}</tr></thead>
        <tbody>{tq.map(t => <tr key={`${t.hoc_phan_id}-${t.tien_quyet_id}`}><td>{t.ma} - {t.ten}</td><td>{t.ma_tien_quyet} - {t.ten_tien_quyet} ({t.loai === 'DAT' ? 'phải đạt' : 'học trước'})</td>
          {suaDuoc && <td><button onClick={() => api.xoaTienQuyet(t.hoc_phan_id, t.tien_quyet_id).then(() => xong('Bỏ học phần tiên quyết thành công.'), baoLoi)}>Bỏ</button></td>}</tr>)}
          {!tq.length && <tr><td colSpan={3}>Chưa có học phần tiên quyết.</td></tr>}</tbody></table></div>
    </>}
    {tab === 'sv' && <>
      <form className="cong-cu" onSubmit={e => { e.preventDefault(); api.tienDoSinhVien(maSv).then(d => { setLoi(''); setTienDo(d) }, baoLoi) }}>
        <input aria-label="Mã sinh viên" placeholder="Mã sinh viên" value={maSv} onChange={e => setMaSv(e.target.value)} required maxLength={20} /><button>Xem tiến độ</button>
      </form>
      {tienDo && <BangTienDo ds={tienDo} />}
    </>}
  </>
}

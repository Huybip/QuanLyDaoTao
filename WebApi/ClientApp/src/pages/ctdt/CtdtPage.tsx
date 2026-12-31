import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { ArrowLeftIcon, BookIcon, CheckCircleIcon, ClockIcon, DownloadIcon, MortarBoardIcon, PlusIcon, SearchIcon, ShieldCheckIcon, StackIcon } from '@primer/octicons-react'
import { ctdtApi as api, type Ctdt, type Nhom, type TienDo, type TienQuyet } from '../../api/ctdtApi'
import { daoTaoApi, type Dong, type LuaChon } from '../../api/daoTaoApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import '../dao-tao/DaoTaoPage.css'
import './CtdtPage.css'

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
    <p>Ngành <strong>{ds[0].ten_nganh}</strong>. Bắt buộc đạt <strong>{bbDat.length}/{bb.length}</strong> học phần. Tự chọn đạt <strong>{tcTuChon}/{yeuCau}</strong> tín chỉ. Tín chỉ đạt trong chương trình: <strong>{tcDat}</strong>. Tổng tín chỉ tốt nghiệp tối thiểu: {ds[0].tin_chi_toi_thieu}.</p>
    {thieu.length > 0 && <p>Còn thiếu học phần bắt buộc: {thieu.map(d => d.ma).join(', ')}.</p>}
    {[...new Map(ds.filter(d => d.nhom).map(d => [d.nhom, d])).values()].map(n => {
      const dat = ds.filter(d => d.nhom === n.nhom && d.trang_thai === 'DA_DAT')
      return <p key={n.nhom}>Nhóm {n.nhom}: đạt {dat.length}/{n.so_mon_toi_thieu} môn, {dat.reduce((t, d) => t + d.so_tin_chi, 0)}/{n.tin_chi_nhom} tín chỉ.</p>
    })}
    <div className="cuon"><table className="tq-bang">
      <thead><tr><th>Kỳ gợi ý</th><th>Mã</th><th>Học phần</th><th>Tín chỉ</th><th>Loại</th><th>Tiên quyết</th><th>Trạng thái</th><th>Điểm</th></tr></thead>
      <tbody>{ds.map(d => <tr key={d.ma}><td>{d.hoc_ky_goi_y}</td><td><strong>{d.ma}</strong></td><td>{d.ten}</td><td>{d.so_tin_chi}</td><td>{LOAI[d.loai]}{d.nhom ? ` (${d.nhom})` : ''}</td>
        <td>{d.tien_quyet}{d.tien_quyet && !d.du_tien_quyet && d.trang_thai !== 'DA_DAT' ? ' (chưa đạt tiên quyết)' : ''}</td><td>{TT[d.trang_thai]}</td><td>{d.tong_ket !== null ? `${d.tong_ket} (${d.chu})` : '—'}</td></tr>)}</tbody></table></div>
  </>
}

export function TienDoPage() {
  const [ds, setDs] = useState<TienDo[]>([])
  const [loi, setLoi] = useState('')
  useEffect(() => { api.tienDo().then(setDs, (e: Error) => setLoi(e.message)) }, [])
  return <>
    <div className="dt-dau">
      <div>
        <h1>Tiến độ học tập</h1>
        <p>Tính trên điểm đã được công bố. Muốn đăng ký một học phần có tiên quyết, bạn cần đạt học phần tiên quyết trước.</p>
      </div>
    </div>
    {loi && <p role="alert">{loi}</p>}
    <div className="khoi"><BangTienDo ds={ds} /></div>
  </>
}

export default function CtdtPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [cheDo, setCheDo] = useState<'danh_sach' | 'khung' | 'tq' | 'sv'>('danh_sach')
  const [nganhList, setNganhList] = useState<Dong[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [nganh, setNganh] = useState(0)
  const [ct, setCt] = useState<Ctdt[]>([])
  const [khoa, setKhoa] = useState(0)
  const [nhom, setNhom] = useState<Nhom[]>([])
  const [tq, setTq] = useState<TienQuyet[]>([])
  const [maSv, setMaSv] = useState('')
  const [tienDo, setTienDo] = useState<TienDo[] | null>(null)
  const [khoaLoc, setKhoaLoc] = useState('ALL')
  const [tuKhoa, setTuKhoa] = useState('')
  const [loaiLoc, setLoaiLoc] = useState<'ALL' | 'BAT_BUOC' | 'TU_CHON'>('ALL')
  const [moThemHp, setMoThemHp] = useState(false)
  const [moThemNhom, setMoThemNhom] = useState(false)
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')

  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const taiCt = () => (nganh ? Promise.all([api.chuongTrinh(nganh, khoa).then(setCt), api.nhom(nganh, khoa).then(setNhom)]).catch(baoLoi) : Promise.resolve())
  const taiTq = () => api.tienQuyet().then(setTq, baoLoi)

  useEffect(() => {
    void Promise.all([
      api.luaChon().then(l => {
        setLc(l)
        setNganh(prev => prev || (l.find(x => x.nhom === 'NGANH')?.id ?? 0))
      }),
      daoTaoApi.danhSach('nganh').then(setNganhList).catch(() => [] as Dong[]),
      taiTq(),
    ]).catch(baoLoi)
  }, [])

  useEffect(() => { void taiCt() }, [nganh, khoa])

  const xong = async (thongDiep: string) => {
    setLoi('')
    await Promise.all([taiCt(), taiTq()])
    setTin(thongDiep)
  }

  const ds = (n: string) => lc.filter(x => x.nhom === n)
  const nganhHienTai = nganhList.find(n => n.id === nganh) ?? ds('NGANH').find(n => n.id === nganh)

  function them(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luu(nganh, khoa, Number(f.get('hp')), String(f.get('loai')), Number(f.get('ky')) || null, Number(f.get('nhom')) || null).then(() => {
      form.reset()
      setMoThemHp(false)
      return xong('Lưu học phần vào chương trình thành công.')
    }, baoLoi)
  }

  function themNhom(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luuNhom({ nganh_id: nganh, khoa_hoc: khoa, ten: String(f.get('ten')), so_mon_toi_thieu: Number(f.get('mon')), tin_chi_toi_thieu: Number(f.get('tc')) }).then(() => {
      form.reset()
      setMoThemNhom(false)
      return xong('Lưu nhóm tự chọn thành công.')
    }, baoLoi)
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

  function xuatKhungCsv() {
    const dong = [
      ['Hoc ky goi y', 'Ma HP', 'Ten hoc phan', 'So tin chi', 'Loai', 'Nhom', 'Tien quyet'],
      ...ct.map(c => [String(c.hoc_ky_goi_y ?? ''), c.ma, c.ten, String(c.so_tin_chi), LOAI[c.loai], c.nhom ?? '', c.tien_quyet ?? '']),
    ]
    const csv = dong.map(r => r.map(o => `"${o.replace(/"/g, '""')}"`).join(',')).join('\n')
    const url = URL.createObjectURL(new Blob(['\ufeff' + csv], { type: 'text/csv;charset=utf-8' }))
    const a = document.createElement('a')
    a.href = url
    a.download = `khung-ctdt-${nganhHienTai?.ten ?? nganh}.csv`
    a.click()
    URL.revokeObjectURL(url)
  }

  const dsKhoa = useMemo(
    () => [...new Set(nganhList.map(n => n.ten_cha).filter((x): x is string => Boolean(x)))],
    [nganhList],
  )

  const nganhLoc = useMemo(() => {
    const q = tuKhoa.trim().toLowerCase()
    return nganhList.filter(n => {
      if (khoaLoc !== 'ALL' && n.ten_cha !== khoaLoc) return false
      if (q && !n.ma.toLowerCase().includes(q) && !(n.ten ?? '').toLowerCase().includes(q) && !(n.ten_cha ?? '').toLowerCase().includes(q)) return false
      return true
    })
  }, [nganhList, khoaLoc, tuKhoa])

  const ctLoc = useMemo(() => {
    const q = tuKhoa.trim().toLowerCase()
    return ct.filter(c => {
      if (loaiLoc !== 'ALL' && c.loai !== loaiLoc) return false
      if (q && !c.ma.toLowerCase().includes(q) && !c.ten.toLowerCase().includes(q)) return false
      return true
    })
  }, [ct, loaiLoc, tuKhoa])

  const tongTc = ct.reduce((s, c) => s + c.so_tin_chi, 0)
  const tcBatBuoc = ct.filter(c => c.loai === 'BAT_BUOC').reduce((s, c) => s + c.so_tin_chi, 0)
  const tcTuChon = ct.filter(c => c.loai === 'TU_CHON').reduce((s, c) => s + c.so_tin_chi, 0)

  return (
    <>
      {cheDo === 'danh_sach' && (
        <>
          <div className="dt-dau">
            <div>
              <h1>Quản lý chương trình đào tạo</h1>
              <p>Thiết kế khung chương trình, định mức tín chỉ và học phần tiên quyết theo ngành và khóa tuyển sinh</p>
            </div>
            <div className="dt-cong-cu">
              {dsKhoa.length > 0 && (
                <ChonMuc
                  ariaLabel="Lọc theo khoa"
                  giaTri={khoaLoc}
                  danhSach={[
                    { giaTri: 'ALL', nhan: `Tất cả Khoa / Viện (${nganhList.length} CTĐT)` },
                    ...dsKhoa.map(k => ({ giaTri: k, nhan: k })),
                  ]}
                  onChange={setKhoaLoc}
                />
              )}
              <button type="button" className="dt-nut-phu" onClick={() => setCheDo('tq')}>Học phần tiên quyết ({tq.length})</button>
              <button type="button" className="dt-nut-phu" onClick={() => setCheDo('sv')}>Tiến độ sinh viên</button>
            </div>
          </div>

          <div className="dt-kpi-luoi">
            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Tổng chương trình ĐT</span>
                <span className="dt-kpi-so">{nganhList.length || ds('NGANH').length} CTĐT</span>
                <span className="dt-kpi-phu">Thuộc {dsKhoa.length || 1} khoa quản lý</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
                <MortarBoardIcon size={17} />
              </span>
            </div>

            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Đang áp dụng</span>
                <span className="dt-kpi-so" style={{ color: '#15803d' }}>{nganhList.length || ds('NGANH').length} CTĐT</span>
                <span className="dt-kpi-phu">Theo danh mục ngành hiện hành</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
                <CheckCircleIcon size={17} />
              </span>
            </div>

            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Học phần tiên quyết</span>
                <span className="dt-kpi-so">{tq.length} cặp</span>
                <span className="dt-kpi-phu">Áp dụng kiểm tra đăng ký</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#ede9fe', color: '#4f46e5' }}>
                <BookIcon size={17} />
              </span>
            </div>

            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Quyền cập nhật</span>
                <span className="dt-kpi-so" style={{ fontSize: 18 }}>{suaDuoc ? 'Được phép sửa' : 'Chỉ xem'}</span>
                <span className="dt-kpi-phu">Phòng đào tạo / Khoa</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
                <ClockIcon size={17} />
              </span>
            </div>
          </div>

          {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
          {loi && <p role="alert">{loi}</p>}

          <section className="khoi">
            <div className="dt-thanh-loc">
              <div className="dt-loc-trai">
                <div className="dt-o-tim">
                  <SearchIcon size={14} />
                  <input
                    placeholder="Tìm mã ngành hoặc tên chương trình..."
                    value={tuKhoa}
                    onChange={e => setTuKhoa(e.target.value)}
                  />
                </div>
              </div>
              <span style={{ fontSize: 12.5, color: '#64748b' }}>Hiển thị {nganhLoc.length} chương trình</span>
            </div>

            <div className="cuon">
              <table className="tq-bang">
                <thead>
                  <tr>
                    <th>Mã CTĐT / Ngành</th>
                    <th>Tên chương trình & Ngành</th>
                    <th>Khoa quản lý</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                  </tr>
                </thead>
                <tbody>
                  {nganhLoc.map(n => (
                    <tr key={n.id}>
                      <td><strong>{n.ma}</strong></td>
                      <td>
                        <strong>{n.ten}</strong>
                        <span className="dt-ten-phu">Mã ngành: {n.ma}</span>
                      </td>
                      <td>{n.ten_cha ?? '—'}</td>
                      <td><span className="dt-tag-xanh">Đang áp dụng</span></td>
                      <td>
                        <button
                          type="button"
                          className="tq-link"
                          onClick={() => {
                            setNganh(n.id)
                            setTuKhoa('')
                            setCheDo('khung')
                          }}
                        >
                          Xem khung CT →
                        </button>
                      </td>
                    </tr>
                  ))}
                  {!nganhLoc.length && (
                    <tr><td colSpan={5}>Chưa có ngành đào tạo nào trong phạm vi của bạn.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          </section>
        </>
      )}

      {cheDo === 'khung' && (
        <>
          <div className="dt-dau">
            <div>
              <button type="button" className="ctdt-quay-lai" onClick={() => { setTuKhoa(''); setCheDo('danh_sach') }}>
                <ArrowLeftIcon size={13} /> Quay lại danh sách chương trình đào tạo
              </button>
              <div className="ctdt-dau-chi-tiet">
                <h1>{'ma' in (nganhHienTai ?? {}) ? `${(nganhHienTai as Dong).ma} · ${nganhHienTai?.ten}` : (nganhHienTai?.ten ?? 'Khung chương trình đào tạo')}</h1>
                <span className="dt-tag-xanh">Đang áp dụng</span>
              </div>
              <p>
                {nganhHienTai && 'ten_cha' in nganhHienTai && nganhHienTai.ten_cha ? `Khoa ${nganhHienTai.ten_cha} · ` : ''}
                {khoa === 0 ? 'Khung dùng chung (Khóa 0)' : `Khóa K${khoa}`}
              </p>
            </div>
            <div className="dt-cong-cu">
              <label className="ctdt-khoa-nhap">
                <span>Khóa:</span>
                <input type="number" min={0} max={99} value={khoa} onChange={e => setKhoa(Number(e.target.value))} title="0 = dùng chung" />
              </label>
              <button type="button" className="dt-nut-phu" onClick={xuatKhungCsv}>
                <DownloadIcon size={14} /> Xuất khung CT
              </button>
              {suaDuoc && (
                <button type="button" className="dt-nut-chinh" onClick={() => setMoThemHp(v => !v)}>
                  <PlusIcon size={14} /> Thêm học phần vào khung
                </button>
              )}
            </div>
          </div>

          <div className="dt-kpi-luoi">
            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Tổng số tín chỉ</span>
                <span className="dt-kpi-so">{tongTc} TC</span>
                <span className="dt-kpi-phu">{ct.length} học phần trong khung</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
                <MortarBoardIcon size={17} />
              </span>
            </div>

            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Học phần bắt buộc</span>
                <span className="dt-kpi-so">{tcBatBuoc} TC</span>
                <span className="dt-kpi-phu">{ct.filter(c => c.loai === 'BAT_BUOC').length} học phần</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
                <BookIcon size={17} />
              </span>
            </div>

            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Học phần tự chọn</span>
                <span className="dt-kpi-so" style={{ color: '#15803d' }}>{tcTuChon} TC</span>
                <span className="dt-kpi-phu">Tối thiểu đạt: {ct[0]?.tin_chi_tu_chon_toi_thieu ?? 0} TC</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
                <StackIcon size={17} />
              </span>
            </div>

            <div className="dt-kpi-the">
              <div className="dt-kpi-chu">
                <span className="dt-kpi-nhan">Nhóm tự chọn</span>
                <span className="dt-kpi-so">{nhom.length} nhóm</span>
                <span className="dt-kpi-phu">Cấu hình nhóm môn tự chọn</span>
              </div>
              <span className="dt-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
                <ShieldCheckIcon size={17} />
              </span>
            </div>
          </div>

          {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
          {loi && <p role="alert">{loi}</p>}

          {suaDuoc && !ct.length && khoa > 0 && (
            <form className="khoi cong-cu" style={{ marginBottom: 14 }} onSubmit={saoChep}>
              <label>Sao chép khung từ khóa <input name="tu" type="number" min={0} max={99} defaultValue={0} style={{ width: 70 }} /></label>
              <button>Sao chép sang K{khoa}</button>
            </form>
          )}

          {suaDuoc && moThemHp && (
            <form className="khoi bieu-mau" style={{ marginBottom: 16 }} onSubmit={them}>
              <h2>Thêm hoặc đổi học phần trong chương trình</h2>
              <label>Học phần (đã được duyệt)<select name="hp" required><option value="">Chọn</option>{ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
              <label>Loại<select name="loai"><option value="BAT_BUOC">Bắt buộc</option><option value="TU_CHON">Tự chọn</option></select></label>
              <label>Nhóm (chỉ cho tự chọn)<select name="nhom"><option value="">Không thuộc nhóm</option>{nhom.map(n => <option key={n.id} value={n.id}>{n.ten}</option>)}</select></label>
              <label>Học kỳ gợi ý (1 đến 16)<input name="ky" type="number" min={1} max={16} /></label>
              <p><button>Lưu</button> <button type="button" onClick={() => setMoThemHp(false)}>Đóng</button></p>
            </form>
          )}

          <section className="khoi" style={{ marginBottom: 16 }}>
            <div className="dt-thanh-loc">
              <div className="dt-loc-trai">
                <div className="dt-loc-pills">
                  <button type="button" className={loaiLoc === 'ALL' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'} onClick={() => setLoaiLoc('ALL')}>
                    Tất cả ({ct.length})
                  </button>
                  <button type="button" className={loaiLoc === 'BAT_BUOC' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'} onClick={() => setLoaiLoc('BAT_BUOC')}>
                    Bắt buộc ({ct.filter(c => c.loai === 'BAT_BUOC').length})
                  </button>
                  <button type="button" className={loaiLoc === 'TU_CHON' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'} onClick={() => setLoaiLoc('TU_CHON')}>
                    Tự chọn ({ct.filter(c => c.loai === 'TU_CHON').length})
                  </button>
                </div>
                <div className="dt-o-tim">
                  <SearchIcon size={14} />
                  <input placeholder="Tìm mã hoặc tên học phần..." value={tuKhoa} onChange={e => setTuKhoa(e.target.value)} />
                </div>
              </div>
              {suaDuoc && nganh > 0 && (
                <label className="ctdt-khoa-nhap">
                  <span>Tín chỉ tự chọn tối thiểu:</span>
                  <input
                    type="number"
                    min={0}
                    max={200}
                    defaultValue={ct[0]?.tin_chi_tu_chon_toi_thieu ?? 0}
                    key={`${nganh}-${ct[0]?.tin_chi_tu_chon_toi_thieu}`}
                    onBlur={e => api.tuChon(nganh, Number(e.target.value)).then(() => xong('Cập nhật tín chỉ tự chọn tối thiểu thành công.'), baoLoi)}
                  />
                </label>
              )}
            </div>

            <div className="cuon">
              <table className="tq-bang">
                <thead>
                  <tr>
                    <th>Học kỳ</th>
                    <th>Mã HP</th>
                    <th>Tên học phần</th>
                    <th>Nhóm tự chọn</th>
                    <th>TC</th>
                    <th>Tiên quyết</th>
                    <th>Tính chất</th>
                    {suaDuoc && <th />}
                  </tr>
                </thead>
                <tbody>
                  {ctLoc.map(c => (
                    <tr key={c.hoc_phan_id}>
                      <td>{c.hoc_ky_goi_y ? `HK${c.hoc_ky_goi_y}` : '—'}</td>
                      <td><strong>{c.ma}</strong></td>
                      <td><strong>{c.ten}</strong></td>
                      <td>{c.nhom ?? '—'}</td>
                      <td>{c.so_tin_chi}</td>
                      <td>{c.tien_quyet || '—'}</td>
                      <td>
                        <span className={c.loai === 'BAT_BUOC' ? 'ctdt-pill-bb' : 'ctdt-pill-tc'}>
                          {LOAI[c.loai]}
                        </span>
                      </td>
                      {suaDuoc && (
                        <td>
                          <button
                            type="button"
                            className="ctdt-nut-xoa"
                            onClick={() => confirm('Bỏ học phần này khỏi chương trình?') && api.xoa(nganh, khoa, c.hoc_phan_id).then(() => xong('Bỏ học phần khỏi chương trình thành công.'), baoLoi)}
                          >
                            Bỏ
                          </button>
                        </td>
                      )}
                    </tr>
                  ))}
                  {!ctLoc.length && (
                    <tr><td colSpan={suaDuoc ? 8 : 7}>Ngành này chưa có học phần nào trong khung chương trình.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          </section>

          <section className="khoi">
            <div className="tq-khoi-dau">
              <h2 className="tq-khoi-tieu-de">Nhóm tự chọn ({nhom.length})</h2>
              {suaDuoc && (
                <button type="button" className="dt-nut-phu" onClick={() => setMoThemNhom(v => !v)}>
                  <PlusIcon size={14} /> Thêm nhóm tự chọn
                </button>
              )}
            </div>
            {suaDuoc && moThemNhom && (
              <form className="bieu-mau" onSubmit={themNhom}>
                <label>Tên nhóm (trùng tên thì cập nhật)<input name="ten" required maxLength={100} /></label>
                <label>Số môn tối thiểu<input name="mon" type="number" min={0} max={50} defaultValue={0} required /></label>
                <label>Tín chỉ tối thiểu<input name="tc" type="number" min={0} max={200} defaultValue={0} required /></label>
                <p><button>Lưu nhóm</button> <button type="button" onClick={() => setMoThemNhom(false)}>Đóng</button></p>
              </form>
            )}
            <div className="cuon">
              <table className="tq-bang">
                <thead><tr><th>Nhóm</th><th>Số môn tối thiểu</th><th>Tín chỉ tối thiểu</th>{suaDuoc && <th />}</tr></thead>
                <tbody>
                  {nhom.map(n => (
                    <tr key={n.id}>
                      <td><strong>{n.ten}</strong></td>
                      <td>{n.so_mon_toi_thieu}</td>
                      <td>{n.tin_chi_toi_thieu}</td>
                      {suaDuoc && (
                        <td>
                          <button type="button" className="ctdt-nut-xoa" onClick={() => confirm('Xóa nhóm này?') && api.xoaNhom(n.id).then(() => xong('Xóa nhóm tự chọn thành công.'), baoLoi)}>Xóa</button>
                        </td>
                      )}
                    </tr>
                  ))}
                  {!nhom.length && <tr><td colSpan={4}>Chưa có nhóm tự chọn.</td></tr>}
                </tbody>
              </table>
            </div>
          </section>
        </>
      )}

      {cheDo === 'tq' && (
        <>
          <div className="dt-dau">
            <div>
              <button type="button" className="ctdt-quay-lai" onClick={() => setCheDo('danh_sach')}>
                <ArrowLeftIcon size={13} /> Quay lại danh sách chương trình đào tạo
              </button>
              <h1>Học phần tiên quyết</h1>
              <p>Tiên quyết dùng chung cho mọi ngành. Sinh viên chưa đạt học phần tiên quyết thì chưa đăng ký được học phần sau.</p>
            </div>
          </div>
          {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
          {loi && <p role="alert">{loi}</p>}
          {suaDuoc && (
            <form className="khoi bieu-mau" style={{ marginBottom: 16 }} onSubmit={themTq}>
              <label>Học phần<select name="hp" required><option value="">Chọn</option>{ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
              <label>Phải đạt trước<select name="tq" required><option value="">Chọn</option>{ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
              <label>Điều kiện<select name="loai"><option value="DAT">Phải đạt</option><option value="HOC_TRUOC">Chỉ cần đã học trước</option></select></label>
              <p><button>Thêm tiên quyết</button></p>
            </form>
          )}
          <div className="khoi cuon">
            <table className="tq-bang">
              <thead><tr><th>Học phần</th><th>Phải đạt trước</th>{suaDuoc && <th />}</tr></thead>
              <tbody>
                {tq.map(t => (
                  <tr key={`${t.hoc_phan_id}-${t.tien_quyet_id}`}>
                    <td><strong>{t.ma}</strong> - {t.ten}</td>
                    <td>{t.ma_tien_quyet} - {t.ten_tien_quyet} ({t.loai === 'DAT' ? 'phải đạt' : 'học trước'})</td>
                    {suaDuoc && (
                      <td>
                        <button type="button" className="ctdt-nut-xoa" onClick={() => api.xoaTienQuyet(t.hoc_phan_id, t.tien_quyet_id).then(() => xong('Bỏ học phần tiên quyết thành công.'), baoLoi)}>Bỏ</button>
                      </td>
                    )}
                  </tr>
                ))}
                {!tq.length && <tr><td colSpan={3}>Chưa có học phần tiên quyết.</td></tr>}
              </tbody>
            </table>
          </div>
        </>
      )}

      {cheDo === 'sv' && (
        <>
          <div className="dt-dau">
            <div>
              <button type="button" className="ctdt-quay-lai" onClick={() => setCheDo('danh_sach')}>
                <ArrowLeftIcon size={13} /> Quay lại danh sách chương trình đào tạo
              </button>
              <h1>Tra cứu tiến độ học tập sinh viên</h1>
              <p>Kiểm tra số tín chỉ đã đạt, học phần bắt buộc còn thiếu và điều kiện tiên quyết</p>
            </div>
          </div>
          {loi && <p role="alert">{loi}</p>}
          <form className="khoi cong-cu" style={{ marginBottom: 16 }} onSubmit={e => { e.preventDefault(); api.tienDoSinhVien(maSv).then(d => { setLoi(''); setTienDo(d) }, baoLoi) }}>
            <input aria-label="Mã sinh viên" placeholder="Nhập mã sinh viên..." value={maSv} onChange={e => setMaSv(e.target.value)} required maxLength={20} />
            <button>Xem tiến độ</button>
          </form>
          {tienDo && <div className="khoi"><BangTienDo ds={tienDo} /></div>}
        </>
      )}
    </>
  )
}

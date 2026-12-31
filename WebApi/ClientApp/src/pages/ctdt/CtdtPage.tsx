import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { ArrowLeftIcon, BookIcon, CalendarIcon, CheckCircleIcon, ClockIcon, DownloadIcon, MortarBoardIcon, PlusIcon, SearchIcon, ShieldCheckIcon, StackIcon, TrashIcon } from '@primer/octicons-react'
import { ctdtApi as api, type Ctdt, type Nhom, type TienDo, type TienQuyet } from '../../api/ctdtApi'
import { daoTaoApi, type Dong, type LuaChon } from '../../api/daoTaoApi'
import { hocVuApi, type HocVu } from '../../api/hocVuApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import { HopThoai, HopThoaiXacNhanXoa, NutLuu } from '../tong-quan/HopThoai'
import '../dao-tao/DaoTaoPage.css'
import './CtdtPage.css'

const LOAI = { BAT_BUOC: 'Bắt buộc', TU_CHON: 'Tự chọn' }
const TT = { DA_DAT: 'Đã đạt', KHONG_DAT: 'Chưa đạt (F)', DANG_HOC: 'Đang học', CHUA_HOC: 'Chưa học' }

function BangTienDo({ ds, gpaTl }: { ds: TienDo[]; gpaTl?: number | null }) {
  const [loc, setLoc] = useState<'CON_THIEU' | 'ALL' | 'DA_DAT' | 'DANG_HOC'>('CON_THIEU')

  if (!ds.length) {
    return (
      <div className="khoi">
        <p style={{ margin: 0, color: '#64748b' }}>Chưa có chương trình đào tạo cho ngành này, hoặc không tìm thấy sinh viên trong phạm vi của bạn.</p>
      </div>
    )
  }

  const bb = ds.filter(d => d.loai === 'BAT_BUOC')
  const bbDat = bb.filter(d => d.trang_thai === 'DA_DAT')
  const tcBbDat = bbDat.reduce((t, d) => t + d.so_tin_chi, 0)
  const tcBbTong = bb.reduce((t, d) => t + d.so_tin_chi, 0) || 1

  const tuChon = ds.filter(d => d.loai === 'TU_CHON')
  const tcTuChonDat = tuChon.filter(d => d.trang_thai === 'DA_DAT').reduce((t, d) => t + d.so_tin_chi, 0)
  const yeuCauTc = ds[0].tin_chi_tu_chon_toi_thieu || tuChon.reduce((t, d) => t + d.so_tin_chi, 0) || 1

  const tcDat = ds.filter(d => d.trang_thai === 'DA_DAT').reduce((t, d) => t + d.so_tin_chi, 0)
  const dangHoc = ds.filter(d => d.trang_thai === 'DANG_HOC')
  const tcDangHoc = dangHoc.reduce((t, d) => t + d.so_tin_chi, 0)
  const mucTieu = ds[0].tin_chi_toi_thieu || ds.reduce((t, d) => t + d.so_tin_chi, 0) || 1
  const pctTong = Math.min(100, Math.round((1000 * tcDat) / mucTieu) / 10)
  const tcConLai = Math.max(0, mucTieu - tcDat - tcDangHoc)

  const nhomList = [...new Map(ds.filter(d => d.nhom).map(d => [d.nhom, d])).values()]
  const tienDoNhom = [
    {
      ten: '1. Học phần Bắt buộc theo chương trình',
      dat: tcBbDat,
      tong: tcBbTong,
      donVi: 'TC',
      mau: '#15803d',
    },
    {
      ten: '2. Học phần Tự chọn định hướng',
      dat: tcTuChonDat,
      tong: yeuCauTc,
      donVi: 'TC',
      mau: '#1d4ed8',
    },
    ...nhomList.map((n, idx) => {
      const dat = ds.filter(d => d.nhom === n.nhom && d.trang_thai === 'DA_DAT')
      const tc = dat.reduce((t, d) => t + d.so_tin_chi, 0)
      return {
        ten: `${idx + 3}. Nhóm tự chọn: ${n.nhom}`,
        dat: tc,
        tong: n.tin_chi_nhom || 1,
        donVi: 'TC',
        mau: '#4f46e5',
      }
    }),
  ]

  const conThieu = ds.filter(d => d.trang_thai === 'CHUA_HOC' || d.trang_thai === 'KHONG_DAT')
  const daDat = ds.filter(d => d.trang_thai === 'DA_DAT')
  const dsHienThi = loc === 'CON_THIEU' ? conThieu : loc === 'DA_DAT' ? daDat : loc === 'DANG_HOC' ? dangHoc : ds

  const pillTrangThai = (tt: TienDo['trang_thai']) => {
    if (tt === 'DA_DAT') return <span className="dt-tag-xanh">{TT[tt]}</span>
    if (tt === 'DANG_HOC') return <span className="td-pill-hoc">{TT[tt]}</span>
    if (tt === 'KHONG_DAT') return <span className="td-pill-truot">{TT[tt]}</span>
    return <span className="td-pill-chua">{TT[tt]}</span>
  }

  return <>
    <div className="dt-kpi-luoi">
      <div className="dt-kpi-the">
        <div className="dt-kpi-chu">
          <span className="dt-kpi-nhan">Tín chỉ tích lũy</span>
          <span className="dt-kpi-so" style={{ color: '#1d4ed8' }}>{tcDat} / {mucTieu}</span>
          <span className="dt-kpi-phu">Hoàn thành {pctTong}%</span>
        </div>
        <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
          <MortarBoardIcon size={17} />
        </span>
      </div>

      <div className="dt-kpi-the">
        <div className="dt-kpi-chu">
          <span className="dt-kpi-nhan">Đang học kỳ này</span>
          <span className="dt-kpi-so">{tcDangHoc} TC</span>
          <span className="dt-kpi-phu">{dangHoc.length} học phần đang theo học</span>
        </div>
        <span className="dt-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
          <BookIcon size={17} />
        </span>
      </div>

      <div className="dt-kpi-the">
        <div className="dt-kpi-chu">
          <span className="dt-kpi-nhan">Tín chỉ còn lại</span>
          <span className="dt-kpi-so">{tcConLai} TC</span>
          <span className="dt-kpi-phu">{conThieu.length} học phần chưa hoàn thành</span>
        </div>
        <span className="dt-kpi-icon" style={{ background: '#ede9fe', color: '#4f46e5' }}>
          <ClockIcon size={17} />
        </span>
      </div>

      <div className="dt-kpi-the">
        <div className="dt-kpi-chu">
          <span className="dt-kpi-nhan">Học phần bắt buộc</span>
          <span className="dt-kpi-so" style={{ color: bbDat.length === bb.length ? '#15803d' : '#d97706' }}>
            {bbDat.length} / {bb.length}
          </span>
          <span className="dt-kpi-phu">
            {bbDat.length === bb.length ? 'Đã hoàn thành bắt buộc' : `Còn thiếu ${bb.length - bbDat.length} học phần`}
          </span>
        </div>
        <span className="dt-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
          <ShieldCheckIcon size={17} />
        </span>
      </div>
    </div>

    <div className="td-hang-giua">
      <section className="khoi">
        <div className="tq-khoi-dau">
          <div>
            <h2 className="tq-khoi-tieu-de">Tiến độ theo khối kiến thức</h2>
            <span style={{ fontSize: 12, color: '#64748b' }}>Tỷ lệ hoàn thành từng nhóm học phần trong khung chương trình đào tạo</span>
          </div>
        </div>
        <div className="td-tien-do-ds">
          {tienDoNhom.map(n => {
            const pct = Math.min(100, Math.round((1000 * n.dat) / n.tong) / 10)
            return (
              <div key={n.ten}>
                <div className="td-tien-do-dong">
                  <strong>{n.ten}</strong>
                  <span>{n.dat} / {n.tong} {n.donVi} · {pct}%</span>
                </div>
                <div className="td-thanh-nen">
                  <div className="td-thanh-gia-tri" style={{ width: `${pct}%`, background: n.mau }} />
                </div>
              </div>
            )
          })}
        </div>
      </section>

      <section className="khoi">
        <div className="tq-khoi-dau">
          <div>
            <h2 className="tq-khoi-tieu-de">Điều kiện xét công nhận tốt nghiệp</h2>
            <span style={{ fontSize: 12, color: '#64748b' }}>Kiểm tra các tiêu chuẩn bắt buộc theo chương trình</span>
          </div>
        </div>
        <div className="td-dieu-kien-ds">
          {gpaTl !== undefined && (
            <div className="td-dieu-kien-muc">
              <span className="td-dk-trai">
                <CheckCircleIcon size={15} className={(gpaTl ?? 0) >= 2 ? 'td-dk-dat' : 'td-dk-cho'} />
                GPA tích lũy &gt;= 2.00
              </span>
              <span className={(gpaTl ?? 0) >= 2 ? 'td-dk-dat' : 'td-dk-cho'} style={{ fontWeight: 600 }}>
                {gpaTl != null ? `${gpaTl} / 4.00` : 'Chưa có'}
              </span>
            </div>
          )}
          <div className="td-dieu-kien-muc">
            <span className="td-dk-trai">
              <CheckCircleIcon size={15} className={bbDat.length === bb.length ? 'td-dk-dat' : 'td-dk-cho'} />
              Hoàn thành học phần bắt buộc
            </span>
            <span className={bbDat.length === bb.length ? 'td-dk-dat' : 'td-dk-cho'} style={{ fontWeight: 600 }}>
              {bbDat.length} / {bb.length} HP
            </span>
          </div>
          <div className="td-dieu-kien-muc">
            <span className="td-dk-trai">
              <CheckCircleIcon size={15} className={tcTuChonDat >= ds[0].tin_chi_tu_chon_toi_thieu ? 'td-dk-dat' : 'td-dk-cho'} />
              Tín chỉ tự chọn tối thiểu
            </span>
            <span className={tcTuChonDat >= ds[0].tin_chi_tu_chon_toi_thieu ? 'td-dk-dat' : 'td-dk-cho'} style={{ fontWeight: 600 }}>
              {tcTuChonDat} / {ds[0].tin_chi_tu_chon_toi_thieu} TC
            </span>
          </div>
          <div className="td-dieu-kien-muc">
            <span className="td-dk-trai">
              <ClockIcon size={15} className={tcDat >= mucTieu ? 'td-dk-dat' : 'td-dk-cho'} />
              Tích lũy đủ {mucTieu} tín chỉ
            </span>
            <span className={tcDat >= mucTieu ? 'td-dk-dat' : 'td-dk-cho'} style={{ fontWeight: 600 }}>
              {tcDat} / {mucTieu} TC
            </span>
          </div>
        </div>
      </section>
    </div>

    <section className="khoi">
      <div className="tq-khoi-dau">
        <div>
          <h2 className="tq-khoi-tieu-de">
            {loc === 'CON_THIEU' ? 'Học phần còn thiếu theo khung chương trình' : 'Danh sách học phần theo khung chương trình'}
          </h2>
          <span style={{ fontSize: 12, color: '#64748b' }}>Theo dõi trạng thái hoàn thành, điểm và điều kiện tiên quyết từng học phần</span>
        </div>
        <div className="dt-loc-pills">
          <button type="button" className={loc === 'CON_THIEU' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'} onClick={() => setLoc('CON_THIEU')}>
            Còn thiếu ({conThieu.length})
          </button>
          <button type="button" className={loc === 'DANG_HOC' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'} onClick={() => setLoc('DANG_HOC')}>
            Đang học ({dangHoc.length})
          </button>
          <button type="button" className={loc === 'DA_DAT' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'} onClick={() => setLoc('DA_DAT')}>
            Đã đạt ({daDat.length})
          </button>
          <button type="button" className={loc === 'ALL' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'} onClick={() => setLoc('ALL')}>
            Tất cả ({ds.length})
          </button>
        </div>
      </div>

      <div className="cuon">
        <table className="tq-bang">
          <thead>
            <tr>
              <th>Mã HP</th>
              <th>Tên học phần</th>
              <th>Loại / Nhóm</th>
              <th>Số TC</th>
              <th>Kỳ gợi ý</th>
              <th>Tiên quyết</th>
              <th>Điểm</th>
              <th>Trạng thái</th>
            </tr>
          </thead>
          <tbody>
            {dsHienThi.map(d => (
              <tr key={d.ma}>
                <td><strong>{d.ma}</strong></td>
                <td><strong>{d.ten}</strong></td>
                <td>{LOAI[d.loai]}{d.nhom ? ` (${d.nhom})` : ''}</td>
                <td>{d.so_tin_chi}</td>
                <td>{d.hoc_ky_goi_y ? `HK${d.hoc_ky_goi_y}` : '—'}</td>
                <td>
                  {d.tien_quyet || '—'}
                  {d.tien_quyet && !d.du_tien_quyet && d.trang_thai !== 'DA_DAT' ? ' (chưa đạt)' : ''}
                </td>
                <td>{d.tong_ket !== null ? `${d.tong_ket} (${d.chu})` : '—'}</td>
                <td>{pillTrangThai(d.trang_thai)}</td>
              </tr>
            ))}
            {!dsHienThi.length && (
              <tr><td colSpan={8}>Không có học phần nào trong mục này.</td></tr>
            )}
          </tbody>
        </table>
      </div>
    </section>
  </>
}

export function TienDoPage() {
  const [ds, setDs] = useState<TienDo[]>([])
  const [hocVu, setHocVu] = useState<HocVu[]>([])
  const [loi, setLoi] = useState('')

  useEffect(() => {
    void Promise.all([
      api.tienDo().then(setDs),
      hocVuApi.cuaToi().then(setHocVu).catch(() => [] as HocVu[]),
    ]).catch((e: Error) => setLoi(e.message))
  }, [])

  const moiNhat = hocVu[hocVu.length - 1]
  const nganh = ds[0]?.ten_nganh
  const mucTieu = ds[0]?.tin_chi_toi_thieu

  return <>
    <div className="dt-dau">
      <div>
        <h1>Tiến độ học tập</h1>
        <p>
          {nganh ? `Chương trình đào tạo: ${nganh}${mucTieu ? ` · Tổng ${mucTieu} tín chỉ` : ''}` : 'Tính trên điểm đã được công bố và điều kiện tiên quyết theo khung chương trình'}
        </p>
      </div>
      {mucTieu ? (
        <span className="sv-mssv-pill">
          <CalendarIcon size={14} /> Mục tiêu tốt nghiệp: {mucTieu} tín chỉ
        </span>
      ) : null}
    </div>
    {loi && <p role="alert">{loi}</p>}
    <BangTienDo ds={ds} gpaTl={moiNhat?.gpa_tl ?? null} />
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
  const [suaHp, setSuaHp] = useState<Partial<Ctdt> | null>(null)
  const [xoaHp, setXoaHp] = useState<Ctdt | null>(null)
  const [suaNhom, setSuaNhom] = useState<Partial<Nhom> | null>(null)
  const [xoaNhomItem, setXoaNhomItem] = useState<Nhom | null>(null)
  const [moThemTq, setMoThemTq] = useState(false)
  const [xoaTqItem, setXoaTqItem] = useState<TienQuyet | null>(null)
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
    const hpId = suaHp?.hoc_phan_id ?? Number(f.get('hp'))
    api.luu(nganh, khoa, hpId, String(f.get('loai')), Number(f.get('ky')) || null, Number(f.get('nhom')) || null).then(() => {
      form.reset()
      setSuaHp(null)
      return xong('Lưu học phần vào chương trình thành công.')
    }, baoLoi)
  }

  function themNhom(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    api.luuNhom({ nganh_id: nganh, khoa_hoc: khoa, ten: String(f.get('ten')), so_mon_toi_thieu: Number(f.get('mon')), tin_chi_toi_thieu: Number(f.get('tc')) }).then(() => {
      form.reset()
      setSuaNhom(null)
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
    api.luuTienQuyet(Number(f.get('hp')), Number(f.get('tq')), String(f.get('loai'))).then(() => {
      setMoThemTq(false)
      return xong('Thêm học phần tiên quyết thành công.')
    }, baoLoi)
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
                <button type="button" className="dt-nut-chinh" onClick={() => setSuaHp({})}>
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
                          <div className="dt-thao-tac">
                            <button type="button" className="dt-nut-sua" onClick={() => setSuaHp(c)}>
                              Sửa
                            </button>
                            <button type="button" className="dt-nut-xoa" onClick={() => setXoaHp(c)}>
                              Xóa
                            </button>
                          </div>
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
                <button type="button" className="dt-nut-chinh" onClick={() => setSuaNhom({})}>
                  <PlusIcon size={14} /> Thêm nhóm tự chọn
                </button>
              )}
            </div>
            <div className="cuon">
              <table className="tq-bang">
                <thead><tr><th>Nhóm</th><th>Số môn tối thiểu</th><th>Tín chỉ tối thiểu</th>{suaDuoc && <th>Thao tác</th>}</tr></thead>
                <tbody>
                  {nhom.map(n => (
                    <tr key={n.id}>
                      <td><strong>{n.ten}</strong></td>
                      <td>{n.so_mon_toi_thieu}</td>
                      <td>{n.tin_chi_toi_thieu}</td>
                      {suaDuoc && (
                        <td>
                          <div className="dt-thao-tac">
                            <button type="button" className="dt-nut-sua" onClick={() => setSuaNhom(n)}>Sửa</button>
                            <button type="button" className="dt-nut-xoa" onClick={() => setXoaNhomItem(n)}>Xóa</button>
                          </div>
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
            {suaDuoc && (
              <button type="button" className="dt-nut-chinh" onClick={() => setMoThemTq(true)}>
                <PlusIcon size={14} /> Thêm tiên quyết
              </button>
            )}
          </div>
          {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
          {loi && <p role="alert">{loi}</p>}
          <div className="khoi cuon">
            <table className="tq-bang">
              <thead><tr><th>Học phần</th><th>Phải đạt trước</th>{suaDuoc && <th>Thao tác</th>}</tr></thead>
              <tbody>
                {tq.map(t => (
                  <tr key={`${t.hoc_phan_id}-${t.tien_quyet_id}`}>
                    <td><strong>{t.ma}</strong> - {t.ten}</td>
                    <td>{t.ma_tien_quyet} - {t.ten_tien_quyet} ({t.loai === 'DAT' ? 'phải đạt' : 'học trước'})</td>
                    {suaDuoc && (
                      <td>
                        <button type="button" className="dt-nut-xoa" onClick={() => setXoaTqItem(t)}>Xóa</button>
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

      <HopThoai
        mo={suaHp !== null}
        loai={suaHp?.hoc_phan_id ? 'sua' : 'them'}
        tieuDe={suaHp?.hoc_phan_id ? 'Chỉnh sửa học phần trong khung' : 'Thêm học phần vào khung chương trình'}
        moTa={suaHp?.hoc_phan_id ? 'Cập nhật tính chất, nhóm tự chọn và học kỳ gợi ý' : 'Khai báo học phần đã duyệt vào khung chương trình đào tạo'}
        onDong={() => setSuaHp(null)}
      >
        {suaHp && (
          <form key={suaHp.hoc_phan_id ?? 0} onSubmit={them}>
            <div className="ht-than">
              {suaHp.hoc_phan_id && (
                <div className="ht-tom-tat">
                  <div className="ht-tom-tat-trai">
                    <span className="ht-ma-tag">{suaHp.ma}</span>
                    <span className="ht-tom-tat-ten">{suaHp.ten}</span>
                  </div>
                  <span className="ht-tom-tat-phu">{suaHp.so_tin_chi} tín chỉ</span>
                </div>
              )}

              <div className="ht-luoi-2">
                {!suaHp.hoc_phan_id && (
                  <div className="ht-truong ht-truong-rong">
                    <label className="ht-nhan" htmlFor="ctdt-hp">
                      Học phần (đã được duyệt)<span className="ht-bat-buoc">*</span>
                    </label>
                    <select id="ctdt-hp" name="hp" className="ht-o-chon" required>
                      <option value="">Chọn học phần</option>
                      {ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                    </select>
                  </div>
                )}

                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="ctdt-loai">Tính chất</label>
                  <select id="ctdt-loai" name="loai" className="ht-o-chon" defaultValue={suaHp.loai ?? 'BAT_BUOC'}>
                    <option value="BAT_BUOC">Bắt buộc</option>
                    <option value="TU_CHON">Tự chọn</option>
                  </select>
                </div>

                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="ctdt-ky">Học kỳ gợi ý (1–16)</label>
                  <input id="ctdt-ky" name="ky" type="number" min={1} max={16} className="ht-o-nhap" defaultValue={suaHp.hoc_ky_goi_y ?? ''} />
                </div>

                <div className="ht-truong ht-truong-rong">
                  <label className="ht-nhan" htmlFor="ctdt-nhom">Nhóm tự chọn (nếu là học phần tự chọn)</label>
                  <select id="ctdt-nhom" name="nhom" className="ht-o-chon" defaultValue={suaHp.nhom_id ?? ''}>
                    <option value="">Không thuộc nhóm</option>
                    {nhom.map(n => <option key={n.id} value={n.id}>{n.ten}</option>)}
                  </select>
                </div>
              </div>
            </div>

            <footer className="ht-chan">
              {suaHp.hoc_phan_id && (
                <button
                  type="button"
                  className="ht-nut-xoa-chu"
                  onClick={() => {
                    const muc = ct.find(x => x.hoc_phan_id === suaHp.hoc_phan_id)
                    setSuaHp(null)
                    if (muc) setXoaHp(muc)
                  }}
                >
                  <TrashIcon size={14} /> Xóa học phần này
                </button>
              )}
              <div className="ht-chan-phai">
                <button type="button" className="ht-nut-huy" onClick={() => setSuaHp(null)}>Hủy bỏ</button>
                <NutLuu nhan={suaHp.hoc_phan_id ? 'Lưu thay đổi' : 'Lưu học phần mới'} />
              </div>
            </footer>
          </form>
        )}
      </HopThoai>

      <HopThoaiXacNhanXoa
        mo={xoaHp !== null}
        tieuDe="Xác nhận xóa học phần khỏi khung"
        maXacNhan={xoaHp?.ma ?? ''}
        tenDoiTuong={xoaHp?.ten ?? ''}
        thongTinPhu={xoaHp ? `${xoaHp.so_tin_chi} tín chỉ · ${LOAI[xoaHp.loai]}` : undefined}
        canhBao="Học phần sẽ bị gỡ khỏi khung chương trình đào tạo hiện tại. Dữ liệu điểm đã học của sinh viên vẫn được lưu trữ."
        onDong={() => setXoaHp(null)}
        onXacNhan={async () => {
          if (!xoaHp) return
          await api.xoa(nganh, khoa, xoaHp.hoc_phan_id)
          setXoaHp(null)
          await xong('Bỏ học phần khỏi chương trình thành công.')
        }}
      />

      <HopThoai
        mo={suaNhom !== null}
        loai={suaNhom?.id ? 'sua' : 'them'}
        tieuDe={suaNhom?.id ? 'Chỉnh sửa nhóm tự chọn' : 'Thêm nhóm tự chọn mới'}
        moTa="Đặt tên nhóm, số môn và số tín chỉ tối thiểu cần tích lũy"
        nho
        onDong={() => setSuaNhom(null)}
      >
        {suaNhom && (
          <form key={suaNhom.id ?? 0} onSubmit={themNhom}>
            <div className="ht-than">
              <div className="ht-luoi-2">
                <div className="ht-truong ht-truong-rong">
                  <label className="ht-nhan" htmlFor="ctdt-nhom-ten">
                    Tên nhóm (trùng tên thì cập nhật)<span className="ht-bat-buoc">*</span>
                  </label>
                  <input id="ctdt-nhom-ten" name="ten" className="ht-o-nhap" required maxLength={100} defaultValue={suaNhom.ten ?? ''} />
                </div>
                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="ctdt-nhom-mon">Số môn tối thiểu<span className="ht-bat-buoc">*</span></label>
                  <input id="ctdt-nhom-mon" name="mon" type="number" min={0} max={50} className="ht-o-nhap" defaultValue={suaNhom.so_mon_toi_thieu ?? 0} required />
                </div>
                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="ctdt-nhom-tc">Tín chỉ tối thiểu<span className="ht-bat-buoc">*</span></label>
                  <input id="ctdt-nhom-tc" name="tc" type="number" min={0} max={200} className="ht-o-nhap" defaultValue={suaNhom.tin_chi_toi_thieu ?? 0} required />
                </div>
              </div>
            </div>
            <footer className="ht-chan">
              {suaNhom.id && (
                <button
                  type="button"
                  className="ht-nut-xoa-chu"
                  onClick={() => {
                    const muc = nhom.find(x => x.id === suaNhom.id)
                    setSuaNhom(null)
                    if (muc) setXoaNhomItem(muc)
                  }}
                >
                  <TrashIcon size={14} /> Xóa nhóm này
                </button>
              )}
              <div className="ht-chan-phai">
                <button type="button" className="ht-nut-huy" onClick={() => setSuaNhom(null)}>Hủy bỏ</button>
                <NutLuu nhan={suaNhom.id ? 'Lưu thay đổi' : 'Lưu nhóm mới'} />
              </div>
            </footer>
          </form>
        )}
      </HopThoai>

      <HopThoaiXacNhanXoa
        mo={xoaNhomItem !== null}
        tieuDe="Xác nhận xóa nhóm tự chọn"
        maXacNhan={xoaNhomItem?.ten ?? ''}
        tenDoiTuong={xoaNhomItem?.ten ?? ''}
        thongTinPhu={xoaNhomItem ? `Tối thiểu ${xoaNhomItem.so_mon_toi_thieu} môn · ${xoaNhomItem.tin_chi_toi_thieu} tín chỉ` : undefined}
        canhBao="Nhóm tự chọn sẽ bị xóa khỏi khung chương trình đào tạo của ngành và khóa này."
        onDong={() => setXoaNhomItem(null)}
        onXacNhan={async () => {
          if (!xoaNhomItem) return
          await api.xoaNhom(xoaNhomItem.id)
          setXoaNhomItem(null)
          await xong('Xóa nhóm tự chọn thành công.')
        }}
      />

      <HopThoai
        mo={moThemTq}
        loai="them"
        tieuDe="Thêm học phần tiên quyết"
        moTa="Thiết lập điều kiện phải đạt hoặc học trước khi đăng ký học phần"
        nho
        onDong={() => setMoThemTq(false)}
      >
        <form onSubmit={themTq}>
          <div className="ht-than">
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="tq-hp">Học phần<span className="ht-bat-buoc">*</span></label>
              <select id="tq-hp" name="hp" className="ht-o-chon" required>
                <option value="">Chọn học phần</option>
                {ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
              </select>
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="tq-truoc">Phải đạt trước<span className="ht-bat-buoc">*</span></label>
              <select id="tq-truoc" name="tq" className="ht-o-chon" required>
                <option value="">Chọn học phần tiên quyết</option>
                {ds('HOC_PHAN').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
              </select>
            </div>
            <div className="ht-truong">
              <label className="ht-nhan" htmlFor="tq-loai">Điều kiện</label>
              <select id="tq-loai" name="loai" className="ht-o-chon">
                <option value="DAT">Phải đạt</option>
                <option value="HOC_TRUOC">Chỉ cần đã học trước</option>
              </select>
            </div>
          </div>
          <footer className="ht-chan">
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => setMoThemTq(false)}>Hủy bỏ</button>
              <NutLuu nhan="Lưu tiên quyết" />
            </div>
          </footer>
        </form>
      </HopThoai>

      <HopThoaiXacNhanXoa
        mo={xoaTqItem !== null}
        tieuDe="Xác nhận xóa học phần tiên quyết"
        maXacNhan={xoaTqItem?.ma ?? ''}
        tenDoiTuong={xoaTqItem ? `${xoaTqItem.ma} - ${xoaTqItem.ten}` : ''}
        thongTinPhu={xoaTqItem ? `Tiên quyết: ${xoaTqItem.ma_tien_quyet} - ${xoaTqItem.ten_tien_quyet}` : undefined}
        canhBao="Sau khi xóa, sinh viên có thể đăng ký học phần này mà không cần điều kiện tiên quyết trên."
        onDong={() => setXoaTqItem(null)}
        onXacNhan={async () => {
          if (!xoaTqItem) return
          await api.xoaTienQuyet(xoaTqItem.hoc_phan_id, xoaTqItem.tien_quyet_id)
          setXoaTqItem(null)
          await xong('Bỏ học phần tiên quyết thành công.')
        }}
      />
    </>
  )
}

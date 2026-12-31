import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { BellIcon, CalendarIcon, CheckIcon, ChevronLeftIcon, ChevronRightIcon, MortarBoardIcon, PlusIcon } from '@primer/octicons-react'
import { thoiKhoaBieuApi as api, type Lich, type Phong } from '../../api/thoiKhoaBieuApi'
import { khaoThiApi, type LichThi } from '../../api/khaoThiApi'
import type { LuaChon } from '../../api/daoTaoApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import { HopThoai, HopThoaiXacNhanXoa, NutLuu } from '../tong-quan/HopThoai'
import './ThoiKhoaBieuPage.css'

const THU = [2, 3, 4, 5, 6, 7, 8]
const tenThu = (t: number) => (t === 8 ? 'CN' : `Thứ ${t}`)

const CA_HOC = [
  { ten: 'Sáng', tiet: 'Tiết 1–5', gio: '07:00–11:30', tu: 1, den: 5 },
  { ten: 'Chiều', tiet: 'Tiết 6–10', gio: '13:00–17:30', tu: 6, den: 10 },
  { ten: 'Tối', tiet: 'Tiết 11–14', gio: '18:00–21:00', tu: 11, den: 14 },
]

function thuTrongTuan(d: Date) {
  const day = d.getDay()
  return day === 0 ? 8 : day + 1
}

function dauTuan(ngay: Date) {
  const d = new Date(ngay)
  const diff = (d.getDay() + 6) % 7
  d.setDate(d.getDate() - diff)
  d.setHours(0, 0, 0, 0)
  return d
}

function dinhDangNgay(d: Date) {
  return `${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}`
}

export default function ThoiKhoaBieuPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<Lich[]>([])
  const [lichThi, setLichThi] = useState<LichThi[]>([])
  const [lop, setLop] = useState<LuaChon[]>([])
  const [phong, setPhong] = useState<Phong[]>([])
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const [tab, setTab] = useState<'lich' | 'phong'>('lich')
  const [cheDo, setCheDo] = useState<'ngay' | 'tuan' | 'bang'>('tuan')
  const [hocKyChon, setHocKyChon] = useState('')
  const [tuanLech, setTuanLech] = useState(0)
  const [hienLichHoc, setHienLichHoc] = useState(true)
  const [hienLichThi, setHienLichThi] = useState(true)
  const [ngayChon, setNgayChon] = useState(() => thuTrongTuan(new Date()))
  const [moThemLich, setMoThemLich] = useState(false)
  const [xoaLich, setXoaLich] = useState<Lich | null>(null)
  const [suaPhong, setSuaPhong] = useState<Partial<Phong> | null>(null)

  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () =>
    Promise.all([
      api.lich().then(setDs),
      khaoThiApi.lich().then(setLichThi).catch(() => [] as LichThi[]),
      suaDuoc ? api.phong().then(setPhong) : 0,
      suaDuoc ? api.luaChon().then(setLop) : 0,
    ]).catch(baoLoi)

  useEffect(() => {
    void tai()
  }, [])

  const xong = async (thongDiep: string) => {
    setLoi('')
    await tai()
    setTin(thongDiep)
  }

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const form = e.currentTarget
    const f = new FormData(form)
    const so = (k: string) => Number(f.get(k))
    api.luu({ id: 0, lop_id: so('lop'), thu: so('thu'), tiet_bat_dau: so('tiet'), so_tiet: so('so_tiet'), phong_id: so('phong') })
      .then(() => {
        form.reset()
        setMoThemLich(false)
        return xong('Tạo lịch học thành công.')
      }, baoLoi)
  }

  function luuPhong(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luuPhong({ id: suaPhong?.id ?? 0, ma: String(f.get('ma')), ten: String(f.get('ten')), suc_chua: Number(f.get('suc_chua')) })
      .then(() => {
        const thongDiep = suaPhong?.id ? 'Cập nhật phòng học thành công.' : 'Tạo phòng học thành công.'
        setSuaPhong(null)
        return xong(thongDiep)
      }, baoLoi)
  }

  const kyList = useMemo(() => [...new Set(ds.map(d => d.hoc_ky))], [ds])
  const hkHienTai = kyList.includes(hocKyChon) ? hocKyChon : (kyList[0] ?? '')
  const lichTrongKy = useMemo(
    () => (hkHienTai ? ds.filter(d => d.hoc_ky === hkHienTai) : ds),
    [ds, hkHienTai],
  )

  const homNay = new Date()
  const thuHomNay = thuTrongTuan(homNay)
  const ngayDauTuan = useMemo(() => {
    const d = dauTuan(new Date())
    d.setDate(d.getDate() + tuanLech * 7)
    return d
  }, [tuanLech])
  const ngayCuoiTuan = useMemo(() => {
    const d = new Date(ngayDauTuan)
    d.setDate(d.getDate() + 6)
    return d
  }, [ngayDauTuan])

  const tongTiet = lichTrongKy.reduce((s, l) => s + l.so_tiet, 0)
  const soHocPhan = new Set(lichTrongKy.map(l => l.ma_lop)).size
  const buoiTiepTheo = useMemo(() => {
    if (!lichTrongKy.length) return null
    const sapXep = [...lichTrongKy].sort((a, b) => a.thu - b.thu || a.tiet_bat_dau - b.tiet_bat_dau)
    return sapXep.find(l => l.thu >= thuHomNay) ?? sapXep[0]
  }, [lichTrongKy, thuHomNay])

  const lichThiTrongTuan = useMemo(() => {
    return lichThi.filter(t => {
      const d = new Date(t.ngay_thi)
      return d >= ngayDauTuan && d <= ngayCuoiTuan
    })
  }, [lichThi, ngayDauTuan, ngayCuoiTuan])

  const coChuNhat = lichTrongKy.some(l => l.thu === 8) || lichThiTrongTuan.some(t => thuTrongTuan(new Date(t.ngay_thi)) === 8)
  const cotThu = coChuNhat ? THU : THU.slice(0, 6)

  const laThucHanh = (l: Lich) => /thực hành|lab/i.test(l.ten) || /lab/i.test(l.ma_phong)

  return (
    <>
      <div className="tkb-dau">
        <div>
          <h1>Thời khóa biểu</h1>
          <p>{hkHienTai ? `Học kỳ ${hkHienTai} · Lịch lặp hàng tuần theo lớp học phần` : 'Lịch lặp hằng tuần trong học kỳ'}</p>
        </div>
        {kyList.length > 0 && (
          <ChonMuc
            ariaLabel="Chọn học kỳ"
            icon={<CalendarIcon size={14} />}
            giaTri={hkHienTai}
            danhSach={kyList.map(k => ({ giaTri: k, nhan: `Học kỳ ${k}` }))}
            onChange={setHocKyChon}
          />
        )}
      </div>

      {loi && <p role="alert">{loi}</p>}
      {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}

      {suaDuoc && (
        <div className="cong-cu" style={{ marginBottom: 14 }}>
          <button onClick={() => setTab('lich')} disabled={tab === 'lich'}>Lịch học</button>
          <button onClick={() => setTab('phong')} disabled={tab === 'phong'}>Phòng học ({phong.length})</button>
          {tab === 'lich' && (
            <button type="button" className="dt-nut-chinh" onClick={() => setMoThemLich(true)}>
              <PlusIcon size={14} /> Thêm buổi học
            </button>
          )}
          {tab === 'phong' && (
            <button type="button" className="dt-nut-chinh" onClick={() => setSuaPhong({})}>
              <PlusIcon size={14} /> Thêm phòng mới
            </button>
          )}
        </div>
      )}

      {tab === 'lich' && (
        <>
          <div className="tkb-kpi-luoi">
            <div className="tkb-kpi-the">
              <div className="tkb-kpi-chu">
                <span className="tkb-kpi-nhan">Tổng buổi học tuần này</span>
                <span className="tkb-kpi-gia-tri">{lichTrongKy.length} buổi · {tongTiet} tiết</span>
              </div>
              <span className="tkb-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
                <CalendarIcon size={17} />
              </span>
            </div>

            <div className="tkb-kpi-the">
              <div className="tkb-kpi-chu">
                <span className="tkb-kpi-nhan">Lớp học phần đang học</span>
                <span className="tkb-kpi-gia-tri">{soHocPhan} lớp học phần</span>
              </div>
              <span className="tkb-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
                <MortarBoardIcon size={17} />
              </span>
            </div>

            <div className="tkb-kpi-the">
              <div className="tkb-kpi-chu">
                <span className="tkb-kpi-nhan">Buổi học tiếp theo</span>
                {buoiTiepTheo ? (
                  <>
                    <span className="tkb-kpi-gia-tri" style={{ fontSize: 16, color: '#1d4ed8' }}>
                      {tenThu(buoiTiepTheo.thu)} · Tiết {buoiTiepTheo.tiet_bat_dau}–{buoiTiepTheo.tiet_bat_dau + buoiTiepTheo.so_tiet - 1}
                    </span>
                    <span className="tkb-kpi-phu">{buoiTiepTheo.ten} · P.{buoiTiepTheo.ma_phong}</span>
                  </>
                ) : (
                  <span className="tkb-kpi-gia-tri" style={{ fontSize: 16 }}>Chưa có lịch</span>
                )}
              </div>
              <span className="tkb-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
                <BellIcon size={17} />
              </span>
            </div>
          </div>

          <div className="tkb-khung">
            <div className="tkb-thanh-cong-cu">
              <div className="tkb-tabs">
                <button type="button" className={cheDo === 'ngay' ? 'tkb-tab dang-chon' : 'tkb-tab'} onClick={() => setCheDo('ngay')}>
                  Lịch ngày
                </button>
                <button type="button" className={cheDo === 'tuan' ? 'tkb-tab dang-chon' : 'tkb-tab'} onClick={() => setCheDo('tuan')}>
                  Lịch tuần
                </button>
                <button type="button" className={cheDo === 'bang' ? 'tkb-tab dang-chon' : 'tkb-tab'} onClick={() => setCheDo('bang')}>
                  Lịch dạng bảng
                </button>
              </div>

              <div className="tkb-dieu-huong-tuan">
                <span>{dinhDangNgay(ngayDauTuan)}/{ngayDauTuan.getFullYear()} – {dinhDangNgay(ngayCuoiTuan)}/{ngayCuoiTuan.getFullYear()}</span>
                <button type="button" className="tkb-nut-tuan" aria-label="Tuần trước" onClick={() => setTuanLech(w => w - 1)}>
                  <ChevronLeftIcon size={14} />
                </button>
                <button type="button" className="tkb-nut-tuan" onClick={() => setTuanLech(0)}>
                  Tuần này
                </button>
                <button type="button" className="tkb-nut-tuan" aria-label="Tuần sau" onClick={() => setTuanLech(w => w + 1)}>
                  <ChevronRightIcon size={14} />
                </button>
              </div>
            </div>

            <div className="tkb-loc-hang">
              <button
                type="button"
                className={hienLichHoc ? 'tkb-chip bat-xanh' : 'tkb-chip'}
                onClick={() => setHienLichHoc(v => !v)}
              >
                {hienLichHoc && <CheckIcon size={13} />} Lịch học
              </button>
              <button
                type="button"
                className={hienLichThi ? 'tkb-chip bat-cam' : 'tkb-chip'}
                onClick={() => setHienLichThi(v => !v)}
              >
                {hienLichThi && <CheckIcon size={13} />} Lịch thi ({lichThiTrongTuan.length})
              </button>
            </div>

            {cheDo === 'tuan' && (
              <div className="tkb-luoi-boc">
                <table className="tkb-luoi">
                  <thead>
                    <tr>
                      <th className="tkb-ca-o">Ca học</th>
                      {cotThu.map((t, idx) => {
                        const ngayCot = new Date(ngayDauTuan)
                        ngayCot.setDate(ngayCot.getDate() + idx)
                        const laHomNay = tuanLech === 0 && t === thuHomNay
                        return (
                          <th key={t} className={laHomNay ? 'tkb-hom-nay' : ''}>
                            {tenThu(t)}{laHomNay ? ' (Hôm nay)' : ''}
                            <small>{dinhDangNgay(ngayCot)}</small>
                          </th>
                        )
                      })}
                    </tr>
                  </thead>
                  <tbody>
                    {CA_HOC.map(ca => (
                      <tr key={ca.ten}>
                        <td className="tkb-ca-o">
                          <strong>{ca.ten}</strong>
                          <small>{ca.tiet}</small>
                          <small>{ca.gio}</small>
                        </td>
                        {cotThu.map(t => {
                          const buoiTrongO = hienLichHoc
                            ? lichTrongKy.filter(l => l.thu === t && l.tiet_bat_dau >= ca.tu && l.tiet_bat_dau <= ca.den)
                            : []
                          const thiTrongO = hienLichThi
                            ? lichThiTrongTuan.filter(lt => {
                                const thuThi = thuTrongTuan(new Date(lt.ngay_thi))
                                const caThi = lt.ca_thi <= 2 ? 'Sáng' : lt.ca_thi <= 4 ? 'Chiều' : 'Tối'
                                return thuThi === t && caThi === ca.ten
                              })
                            : []
                          return (
                            <td key={t}>
                              <div className="tkb-o-ds">
                                {buoiTrongO.map(l => {
                                  const th = laThucHanh(l)
                                  return (
                                    <div key={l.id} className={`tkb-buoi-the ${th ? 'tkb-buoi-th' : 'tkb-buoi-lt'}`}>
                                      <div className="tkb-buoi-dau">
                                        <span>{l.ma_lop}</span>
                                        <span className="tkb-buoi-tag">{th ? 'TH' : 'LT'}</span>
                                      </div>
                                      <div className="tkb-buoi-ten">{l.ten}</div>
                                      <div className="tkb-buoi-phu">Tiết {l.tiet_bat_dau}–{l.tiet_bat_dau + l.so_tiet - 1} · P.{l.ma_phong}</div>
                                      <div className="tkb-buoi-phu">{l.giang_vien ?? 'Chưa phân công'}</div>
                                    </div>
                                  )
                                })}
                                {thiTrongO.map(lt => (
                                  <div key={`thi-${lt.id}`} className="tkb-buoi-the tkb-buoi-thi">
                                    <div className="tkb-buoi-dau">
                                      <span>{lt.ma_lop}</span>
                                      <span className="tkb-buoi-tag">THI</span>
                                    </div>
                                    <div className="tkb-buoi-ten">{lt.ten}</div>
                                    <div className="tkb-buoi-phu">{lt.gio_bat_dau} · {lt.phong_cua_toi ?? lt.phong ?? 'Chờ xếp phòng'}</div>
                                  </div>
                                ))}
                              </div>
                            </td>
                          )
                        })}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}

            {cheDo === 'ngay' && (
              <>
                <div className="tkb-ngay-thanh">
                  {cotThu.map(t => (
                    <button
                      key={t}
                      type="button"
                      className={ngayChon === t ? 'tkb-ngay-nut dang-chon' : 'tkb-ngay-nut'}
                      onClick={() => setNgayChon(t)}
                    >
                      {tenThu(t)}
                    </button>
                  ))}
                </div>
                <div className="tkb-ngay-ds">
                  {lichTrongKy
                    .filter(l => hienLichHoc && l.thu === ngayChon)
                    .sort((a, b) => a.tiet_bat_dau - b.tiet_bat_dau)
                    .map(l => {
                      const th = laThucHanh(l)
                      return (
                        <div key={l.id} className={`tkb-buoi-the ${th ? 'tkb-buoi-th' : 'tkb-buoi-lt'}`}>
                          <div className="tkb-buoi-dau">
                            <span>{l.ma_lop}</span>
                            <span className="tkb-buoi-tag">{th ? 'TH' : 'LT'}</span>
                          </div>
                          <div className="tkb-buoi-ten">{l.ten}</div>
                          <div className="tkb-buoi-phu">Tiết {l.tiet_bat_dau}–{l.tiet_bat_dau + l.so_tiet - 1} · Phòng {l.ma_phong}</div>
                          <div className="tkb-buoi-phu">{l.giang_vien ?? 'Chưa phân công'}</div>
                        </div>
                      )
                    })}
                  {!lichTrongKy.some(l => hienLichHoc && l.thu === ngayChon) && (
                    <p style={{ color: '#64748b', fontSize: 13 }}>Không có buổi học nào trong {tenThu(ngayChon)}.</p>
                  )}
                </div>
              </>
            )}

            {cheDo === 'bang' && (
              <div className="cuon" style={{ padding: '12px 20px' }}>
                <table>
                  <thead>
                    <tr>
                      <th>Học kỳ</th>
                      <th>Lớp</th>
                      <th>Học phần</th>
                      <th>Thứ</th>
                      <th>Tiết</th>
                      <th>Phòng</th>
                      <th>Giảng viên</th>
                      {suaDuoc && <th />}
                    </tr>
                  </thead>
                  <tbody>
                    {lichTrongKy.map(d => (
                      <tr key={d.id}>
                        <td>{d.hoc_ky}</td>
                        <td>{d.ma_lop}</td>
                        <td>{d.ten}</td>
                        <td>{tenThu(d.thu)}</td>
                        <td>{d.tiet_bat_dau}–{d.tiet_bat_dau + d.so_tiet - 1}</td>
                        <td>{d.ma_phong}</td>
                        <td>{d.giang_vien ?? 'Chưa phân công'}</td>
                        {suaDuoc && (
                          <td>
                            <button type="button" className="dt-nut-xoa" onClick={() => setXoaLich(d)}>Xóa</button>
                          </td>
                        )}
                      </tr>
                    ))}
                    {!lichTrongKy.length && (
                      <tr><td colSpan={suaDuoc ? 8 : 7}>Chưa có lịch học.</td></tr>
                    )}
                  </tbody>
                </table>
              </div>
            )}

            <div className="tkb-chan">
              <div className="tkb-chu-giai">
                <span className="tkb-cham tkb-cham-lt">Lý thuyết (LT)</span>
                <span className="tkb-cham tkb-cham-th">Thực hành / Lab (TH)</span>
                <span className="tkb-cham tkb-cham-thi">Lịch thi</span>
              </div>
              <span>Nhấn "Lịch dạng bảng" để xem lịch học dạng bảng chi tiết theo từng học phần.</span>
            </div>
          </div>
        </>
      )}

      {suaDuoc && tab === 'phong' && (
        <div className="khoi cuon">
          <table className="tq-bang">
            <thead><tr><th>Mã</th><th>Tên</th><th>Sức chứa</th><th>Thao tác</th></tr></thead>
            <tbody>
              {phong.map(p => (
                <tr key={p.id}>
                  <td><strong>{p.ma}</strong></td>
                  <td>{p.ten}</td>
                  <td>{p.suc_chua}</td>
                  <td><button type="button" className="dt-nut-sua" onClick={() => setSuaPhong(p)}>Sửa</button></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      <HopThoai
        mo={moThemLich}
        loai="them"
        tieuDe="Thêm buổi học mới"
        moTa="Xếp lịch học hằng tuần cho lớp học phần và kiểm tra trùng phòng/giảng viên"
        onDong={() => setMoThemLich(false)}
      >
        <form onSubmit={luu}>
          <div className="ht-than">
            <div className="ht-luoi-2">
              <div className="ht-truong ht-truong-rong">
                <label className="ht-nhan" htmlFor="tkb-lop">Lớp học phần<span className="ht-bat-buoc">*</span></label>
                <select id="tkb-lop" name="lop" className="ht-o-chon" required>
                  <option value="">Chọn lớp học phần</option>
                  {lop.map(l => <option key={l.id} value={l.id}>{l.ten}</option>)}
                </select>
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="tkb-thu">Thứ</label>
                <select id="tkb-thu" name="thu" className="ht-o-chon">
                  {THU.map(t => <option key={t} value={t}>{tenThu(t)}</option>)}
                </select>
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="tkb-phong">Phòng học<span className="ht-bat-buoc">*</span></label>
                <select id="tkb-phong" name="phong" className="ht-o-chon" required>
                  <option value="">Chọn phòng</option>
                  {phong.map(p => <option key={p.id} value={p.id}>{p.ma} ({p.suc_chua} chỗ)</option>)}
                </select>
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="tkb-tiet">Tiết bắt đầu (1–14)<span className="ht-bat-buoc">*</span></label>
                <input id="tkb-tiet" name="tiet" type="number" min={1} max={14} className="ht-o-nhap" required />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="tkb-so-tiet">Số tiết (1–6)<span className="ht-bat-buoc">*</span></label>
                <input id="tkb-so-tiet" name="so_tiet" type="number" min={1} max={6} className="ht-o-nhap" required />
              </div>
            </div>
            {!phong.length && <p role="alert" style={{ margin: 0 }}>Chưa có phòng nào. Mở thẻ "Phòng học" để thêm phòng trước.</p>}
          </div>
          <footer className="ht-chan">
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => setMoThemLich(false)}>Hủy bỏ</button>
              <NutLuu nhan="Lưu buổi học" />
            </div>
          </footer>
        </form>
      </HopThoai>

      <HopThoaiXacNhanXoa
        mo={xoaLich !== null}
        tieuDe="Xác nhận xóa buổi học"
        maXacNhan={xoaLich?.ma_lop ?? ''}
        tenDoiTuong={xoaLich ? `${xoaLich.ma_lop} - ${xoaLich.ten}` : ''}
        thongTinPhu={xoaLich ? `${tenThu(xoaLich.thu)} · Tiết ${xoaLich.tiet_bat_dau}–${xoaLich.tiet_bat_dau + xoaLich.so_tiet - 1} · Phòng ${xoaLich.ma_phong}` : undefined}
        canhBao="Buổi học sẽ bị xóa khỏi thời khóa biểu của giảng viên và sinh viên lớp này."
        onDong={() => setXoaLich(null)}
        onXacNhan={async () => {
          if (!xoaLich) return
          await api.xoa(xoaLich.id)
          setXoaLich(null)
          await xong('Xóa buổi học thành công.')
        }}
      />

      <HopThoai
        mo={suaPhong !== null}
        loai={suaPhong?.id ? 'sua' : 'them'}
        tieuDe={suaPhong?.id ? 'Chỉnh sửa thông tin phòng học' : 'Thêm phòng học mới'}
        moTa="Khai báo mã phòng, tên phòng và sức chứa tối đa"
        nho
        onDong={() => setSuaPhong(null)}
      >
        {suaPhong && (
          <form key={suaPhong.id ?? 0} onSubmit={luuPhong}>
            <div className="ht-than">
              <div className="ht-luoi-2">
                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="ph-ma">Mã phòng<span className="ht-bat-buoc">*</span></label>
                  <input id="ph-ma" name="ma" className="ht-o-nhap" required maxLength={20} defaultValue={suaPhong.ma} />
                </div>
                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="ph-suc">Sức chứa<span className="ht-bat-buoc">*</span></label>
                  <input id="ph-suc" name="suc_chua" type="number" min={1} max={1000} className="ht-o-nhap" required defaultValue={suaPhong.suc_chua} />
                </div>
                <div className="ht-truong ht-truong-rong">
                  <label className="ht-nhan" htmlFor="ph-ten">Tên phòng<span className="ht-bat-buoc">*</span></label>
                  <input id="ph-ten" name="ten" className="ht-o-nhap" required maxLength={200} defaultValue={suaPhong.ten} />
                </div>
              </div>
            </div>
            <footer className="ht-chan">
              <div className="ht-chan-phai">
                <button type="button" className="ht-nut-huy" onClick={() => setSuaPhong(null)}>Hủy bỏ</button>
                <NutLuu nhan={suaPhong.id ? 'Lưu thay đổi' : 'Lưu phòng mới'} />
              </div>
            </footer>
          </form>
        )}
      </HopThoai>
    </>
  )
}

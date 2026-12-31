import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { CalendarIcon, ClockIcon, EyeIcon, PlusIcon, SearchIcon, SyncIcon } from '@primer/octicons-react'
import { taiChinhApi, type Chan } from '../../api/taiChinhApi'
import { dangKyApi, type Dot, type Lop } from '../../api/dangKyApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import { HopThoai, NutLuu } from '../tong-quan/HopThoai'
import './DangKyPage.css'

export function DangKyPage() {
  const [ds, setDs] = useState<Lop[]>([])
  const [dots, setDots] = useState<Dot[]>([])
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const [dangGui, setDangGui] = useState(false)
  const [chan, setChan] = useState<Chan | null>(null)
  const [hocKyChon, setHocKyChon] = useState('')
  const [tab, setTab] = useState<'dang_ky' | 'da_dang_ky'>('dang_ky')
  const [tuKhoaMon, setTuKhoaMon] = useState('')
  const [monChon, setMonChon] = useState('')
  const [tuKhoaLop, setTuKhoaLop] = useState('')
  const [gvLoc, setGvLoc] = useState('ALL')
  const [thuLoc, setThuLoc] = useState('ALL')
  const [chiTietId, setChiTietId] = useState<number | null>(null)

  const tai = () =>
    Promise.all([
      dangKyApi.lop().then(setDs),
      dangKyApi.dot().then(setDots).catch(() => undefined),
    ]).catch((e: Error) => { setTin(''); setLoi(e.message) })

  useEffect(() => {
    void tai()
    taiChinhApi.chanCuaToi().then(setChan, () => undefined)
  }, [])

  const kyList = useMemo(() => [...new Set(ds.map(l => l.hoc_ky))], [ds])
  const hkHienTai = kyList.includes(hocKyChon) ? hocKyChon : (kyList[0] ?? '')
  const lopTrongKy = useMemo(() => ds.filter(l => l.hoc_ky === hkHienTai), [ds, hkHienTai])
  const dotHienTai = dots.find(d => d.hoc_ky === hkHienTai)

  const lopDaDangKy = useMemo(() => lopTrongKy.filter(l => l.da_chon), [lopTrongKy])
  const tongTinChi = lopDaDangKy.reduce((t, l) => t + l.so_tin_chi, 0)
  const tinChiToiDa = lopTrongKy.find(l => l.tin_chi_toi_da)?.tin_chi_toi_da ?? dotHienTai?.tin_chi_toi_da ?? 0

  const monList = useMemo(() => {
    const map = new Map<string, { ten: string; tinChi: number; ma: string; daDangKy: boolean }>()
    for (const l of lopTrongKy) {
      const cu = map.get(l.ten)
      if (!cu) {
        map.set(l.ten, { ten: l.ten, tinChi: l.so_tin_chi, ma: l.ma, daDangKy: l.da_chon })
      } else if (l.da_chon) {
        cu.daDangKy = true
      }
    }
    const q = tuKhoaMon.trim().toLowerCase()
    return [...map.values()].filter(
      m => !q || m.ten.toLowerCase().includes(q) || m.ma.toLowerCase().includes(q),
    )
  }, [lopTrongKy, tuKhoaMon])

  const monDangChon = monList.some(m => m.ten === monChon) ? monChon : (monList[0]?.ten ?? '')

  const lopCuaMon = useMemo(
    () => lopTrongKy.filter(l => l.ten === monDangChon),
    [lopTrongKy, monDangChon],
  )

  const dsGiangVien = useMemo(
    () => [...new Set(lopCuaMon.map(l => l.giang_vien).filter((g): g is string => Boolean(g)))],
    [lopCuaMon],
  )

  const lopHienThi = useMemo(() => {
    const q = tuKhoaLop.trim().toLowerCase()
    return lopCuaMon.filter(l => {
      if (q && !l.ma.toLowerCase().includes(q) && !(l.giang_vien ?? '').toLowerCase().includes(q)) return false
      if (gvLoc !== 'ALL' && l.giang_vien !== gvLoc) return false
      if (thuLoc !== 'ALL' && !(l.lich ?? '').includes(thuLoc)) return false
      return true
    })
  }, [lopCuaMon, tuKhoaLop, gvLoc, thuLoc])

  async function lam(viec: () => Promise<void>, thongDiep: string) {
    setDangGui(true)
    setTin('')
    setLoi('')
    let daLuu = false
    try {
      await viec()
      daLuu = true
    } catch (e) {
      setLoi(e instanceof Error ? e.message : 'Không thể cập nhật đăng ký.')
    }
    await tai()
    if (daLuu) setTin(thongDiep)
    setDangGui(false)
  }

  const dinhDangGio = (s?: string) => (s ? new Date(s).toLocaleString('vi-VN', { hour: '2-digit', minute: '2-digit', day: '2-digit', month: '2-digit', year: 'numeric' }) : '')

  return (
    <>
      <div className="dk-dau">
        <div>
          <h1>Đăng ký học phần</h1>
          {kyList.length > 0 && (
            <div className="dk-ke-hoach">
              <span>Kế hoạch:</span>
              <ChonMuc
                ariaLabel="Học kỳ đăng ký"
                giaTri={hkHienTai}
                danhSach={kyList.map(k => ({ giaTri: k, nhan: `Đăng ký học kỳ ${k}` }))}
                onChange={setHocKyChon}
              />
            </div>
          )}
        </div>
        {hkHienTai && (
          <div className="dk-han">
            <span><CalendarIcon size={14} /> Học kỳ <strong>{hkHienTai}</strong></span>
            {dotHienTai && (
              <span>
                <ClockIcon size={14} /> Hạn đăng ký{' '}
                <strong>{dinhDangGio(dotHienTai.tu_ngay)} → {dinhDangGio(dotHienTai.den_ngay)}</strong>
              </span>
            )}
          </div>
        )}
      </div>

      {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
      {loi && <p role="alert">{loi}</p>}
      {chan && <p role="alert">Bạn đang nợ học phí. Nợ học kỳ trước thì không đăng ký được kỳ sau.</p>}

      {!ds.length ? (
        <div className="khoi"><p>Hiện không có đợt đăng ký đang mở.</p></div>
      ) : (
        <div className="dk-khung">
          <div className="dk-thanh-tab">
            <div className="dk-tabs">
              <button
                type="button"
                className={tab === 'dang_ky' ? 'dk-tab dang-chon' : 'dk-tab'}
                onClick={() => setTab('dang_ky')}
              >
                Đăng ký học
              </button>
              <button
                type="button"
                className={tab === 'da_dang_ky' ? 'dk-tab dang-chon' : 'dk-tab'}
                onClick={() => setTab('da_dang_ky')}
              >
                Đã đăng ký ({lopDaDangKy.length})
              </button>
            </div>

            <div className="dk-tin-chi-hop">
              <div className="dk-tin-chi-chu">
                <span>T/C đã đăng ký <strong>{tongTinChi}{tinChiToiDa ? ` / ${tinChiToiDa}` : ''}</strong></span>
              </div>
              {tinChiToiDa > 0 && (
                <div className="dk-tin-chi-thanh">
                  <div
                    className="dk-tin-chi-gia-tri"
                    style={{ width: `${Math.min(100, Math.round((100 * tongTinChi) / tinChiToiDa))}%` }}
                  />
                </div>
              )}
            </div>
          </div>

          {tab === 'dang_ky' ? (
            <div className="dk-than">
              <div className="dk-cot-trai">
                <div className="dk-o-tim">
                  <SearchIcon size={14} />
                  <input
                    placeholder="Tìm theo mã/tên học phần"
                    value={tuKhoaMon}
                    onChange={e => setTuKhoaMon(e.target.value)}
                  />
                </div>
                <div className="dk-ds-mon">
                  {monList.map(m => (
                    <button
                      key={m.ten}
                      type="button"
                      className={m.ten === monDangChon ? 'dk-mon-the dang-chon' : 'dk-mon-the'}
                      onClick={() => {
                        setMonChon(m.ten)
                        setGvLoc('ALL')
                        setThuLoc('ALL')
                      }}
                    >
                      <div className="dk-mon-tren">
                        <span>{m.ma} ({m.tinChi}TC)</span>
                        <span className={m.daDangKy ? 'dk-nhan-xanh' : 'dk-nhan-xam'}>
                          {m.daDangKy ? 'Đã đăng ký' : 'Đang mở'}
                        </span>
                      </div>
                      <span className="dk-mon-ten">{m.ten}</span>
                    </button>
                  ))}
                  {!monList.length && <p style={{ fontSize: 12.5, color: '#64748b' }}>Không tìm thấy học phần phù hợp.</p>}
                </div>
              </div>

              <div className="dk-cot-phai">
                <div className="dk-bo-loc">
                  <div className="dk-o-tim">
                    <SearchIcon size={14} />
                    <input
                      placeholder="Tìm theo mã lớp, giảng viên"
                      value={tuKhoaLop}
                      onChange={e => setTuKhoaLop(e.target.value)}
                    />
                  </div>
                  <select className="dk-chon-nho" aria-label="Lọc giảng viên" value={gvLoc} onChange={e => setGvLoc(e.target.value)}>
                    <option value="ALL">Giảng viên</option>
                    {dsGiangVien.map(g => <option key={g} value={g}>{g}</option>)}
                  </select>
                  <select className="dk-chon-nho" aria-label="Lọc thứ học" value={thuLoc} onChange={e => setThuLoc(e.target.value)}>
                    <option value="ALL">Thứ học</option>
                    {['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7'].map(t => (
                      <option key={t} value={t}>{t}</option>
                    ))}
                  </select>
                  <button type="button" className="dk-nut-lam-moi" title="Làm mới danh sách" onClick={() => void tai()}>
                    <SyncIcon size={14} />
                  </button>
                </div>

                <div className="dk-lop-luoi">
                  {lopHienThi.map(l => {
                    const day = l.da_dang_ky >= l.si_so_toi_da
                    return (
                      <div key={l.lop_id} className={l.da_chon ? 'dk-lop-the da-chon' : 'dk-lop-the'}>
                        <div className="dk-lop-dau">
                          <span className="dk-lop-ma-tag">Lớp chính</span>
                          <span>{l.ma}</span>
                        </div>
                        <h3 className="dk-lop-ten">{l.ten} ({l.ma})</h3>
                        <div className="dk-lop-chi-tiet">
                          <div className="dk-lop-dong">
                            <span>Lịch học:</span>
                            <strong>{l.lich ?? 'Chưa xếp lịch'}</strong>
                          </div>
                          <div className="dk-lop-dong">
                            <span>Tín chỉ:</span>
                            <strong>{l.so_tin_chi} TC</strong>
                          </div>
                          <div className="dk-lop-dong">
                            <span>Giảng viên:</span>
                            <span className="dk-gv-pill">{l.giang_vien ?? 'Chưa phân công'}</span>
                          </div>
                          {chiTietId === l.lop_id && (
                            <div className="dk-lop-dong">
                              <span>Sĩ số hiện tại:</span>
                              <strong>{l.da_dang_ky} / {l.si_so_toi_da} sinh viên</strong>
                            </div>
                          )}
                        </div>
                        <div className="dk-lop-chan">
                          <button
                            type="button"
                            className="dk-nut-xem"
                            title="Xem chi tiết lớp"
                            onClick={() => setChiTietId(id => (id === l.lop_id ? null : l.lop_id))}
                          >
                            <EyeIcon size={14} />
                          </button>
                          {!l.dang_mo ? (
                            <button type="button" className="dk-nut-dk" disabled>
                              Đã khóa đợt ({l.da_dang_ky}/{l.si_so_toi_da})
                            </button>
                          ) : l.da_chon ? (
                            <button
                              type="button"
                              className="dk-nut-huy"
                              disabled={dangGui}
                              onClick={() => confirm(`Hủy lớp ${l.ma}?`) && lam(() => dangKyApi.huy(l.lop_id), 'Hủy đăng ký lớp học phần thành công.')}
                            >
                              Hủy đăng ký ({l.da_dang_ky}/{l.si_so_toi_da})
                            </button>
                          ) : (
                            <button
                              type="button"
                              className="dk-nut-dk"
                              disabled={dangGui || day}
                              onClick={() => lam(() => dangKyApi.dangKy(l.lop_id), 'Đăng ký lớp học phần thành công.')}
                            >
                              {day ? `Đã đầy (${l.da_dang_ky}/${l.si_so_toi_da})` : `Đăng ký (${l.da_dang_ky}/${l.si_so_toi_da})`}
                            </button>
                          )}
                        </div>
                      </div>
                    )
                  })}
                  {!lopHienThi.length && <p style={{ fontSize: 13, color: '#64748b' }}>Không có lớp học phần phù hợp bộ lọc.</p>}
                </div>
              </div>
            </div>
          ) : (
            <div className="dk-da-dk-bang cuon">
              <table>
                <thead>
                  <tr>
                    <th>Mã lớp</th>
                    <th>Học phần</th>
                    <th>Tín chỉ</th>
                    <th>Giảng viên</th>
                    <th>Lịch học</th>
                    <th>Sĩ số</th>
                    <th />
                  </tr>
                </thead>
                <tbody>
                  {lopDaDangKy.map(l => (
                    <tr key={l.lop_id}>
                      <td><strong>{l.ma}</strong></td>
                      <td>{l.ten}</td>
                      <td>{l.so_tin_chi}</td>
                      <td>{l.giang_vien ?? 'Chưa phân công'}</td>
                      <td>{l.lich ?? 'Chưa xếp lịch'}</td>
                      <td>{l.da_dang_ky}/{l.si_so_toi_da}</td>
                      <td>
                        {!l.dang_mo ? (
                          <span>Đã đăng ký</span>
                        ) : (
                          <button
                            type="button"
                            className="dk-nut-huy"
                            style={{ padding: '5px 12px', height: 'auto' }}
                            disabled={dangGui}
                            onClick={() => confirm(`Hủy lớp ${l.ma}?`) && lam(() => dangKyApi.huy(l.lop_id), 'Hủy đăng ký lớp học phần thành công.')}
                          >
                            Hủy
                          </button>
                        )}
                      </td>
                    </tr>
                  ))}
                  {!lopDaDangKy.length && (
                    <tr><td colSpan={7}>Bạn chưa đăng ký lớp học phần nào trong học kỳ này.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          )}
        </div>
      )}
    </>
  )
}

export function DotDangKyPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<Dot[]>([])
  const [sua, setSua] = useState<Partial<Dot> | null>(null)
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => dangKyApi.dot().then(setDs, baoLoi)
  useEffect(() => { void tai() }, [])
  const gio = (s: string) => new Date(s).toLocaleString('vi-VN')

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    dangKyApi.luuDot({
      id: sua?.id ?? 0, hoc_ky: String(f.get('hoc_ky')), tu_ngay: String(f.get('tu_ngay')),
      den_ngay: String(f.get('den_ngay')), tin_chi_toi_da: Number(f.get('max')),
    }).then(async () => {
      const thongDiep = sua?.id ? 'Cập nhật đợt đăng ký thành công.' : 'Tạo đợt đăng ký thành công.'
      setSua(null)
      setLoi('')
      await tai()
      setTin(thongDiep)
    }, baoLoi)
  }

  return <>
    <div className="dk-dau">
      <div>
        <h1>Đợt đăng ký</h1>
      </div>
      {suaDuoc && (
        <button type="button" className="dt-nut-chinh" onClick={() => setSua({})}>
          <PlusIcon size={14} /> Thêm đợt mới
        </button>
      )}
    </div>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <div className="khoi cuon"><table className="tq-bang"><thead><tr><th>Học kỳ</th><th>Mở từ</th><th>Đóng lúc</th><th>Tín chỉ tối đa</th>{suaDuoc && <th>Thao tác</th>}</tr></thead>
      <tbody>{ds.map(d => <tr key={d.id}><td><strong>{d.hoc_ky}</strong></td><td>{gio(d.tu_ngay)}</td><td>{gio(d.den_ngay)}</td><td>{d.tin_chi_toi_da}</td>
        {suaDuoc && <td><button type="button" className="dt-nut-sua" onClick={() => setSua(d)}>Sửa</button></td>}</tr>)}</tbody></table></div>

    <HopThoai
      mo={sua !== null}
      loai={sua?.id ? 'sua' : 'them'}
      tieuDe={sua?.id ? 'Chỉnh sửa đợt đăng ký' : 'Thêm mới đợt đăng ký'}
      moTa="Thiết lập thời gian mở/đóng và giới hạn tín chỉ cho học kỳ"
      nho
      onDong={() => setSua(null)}
    >
      {sua && (
        <form key={sua.id ?? 0} onSubmit={luu}>
          <div className="ht-than">
            <div className="ht-luoi-2">
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="dot-hk">Học kỳ<span className="ht-bat-buoc">*</span></label>
                <input id="dot-hk" name="hoc_ky" className="ht-o-nhap" required maxLength={20} placeholder="2026-2027.1" defaultValue={sua.hoc_ky} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="dot-max">Tín chỉ tối đa<span className="ht-bat-buoc">*</span></label>
                <input id="dot-max" name="max" type="number" className="ht-o-nhap" min={1} max={50} required defaultValue={sua.tin_chi_toi_da ?? 25} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="dot-tu">Mở từ<span className="ht-bat-buoc">*</span></label>
                <input id="dot-tu" name="tu_ngay" type="datetime-local" className="ht-o-nhap" required defaultValue={sua.tu_ngay?.slice(0, 16)} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="dot-den">Đóng lúc<span className="ht-bat-buoc">*</span></label>
                <input id="dot-den" name="den_ngay" type="datetime-local" className="ht-o-nhap" required defaultValue={sua.den_ngay?.slice(0, 16)} />
              </div>
            </div>
          </div>
          <footer className="ht-chan">
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => setSua(null)}>Hủy bỏ</button>
              <NutLuu nhan={sua.id ? 'Lưu thay đổi' : 'Lưu đợt mới'} />
            </div>
          </footer>
        </form>
      )}
    </HopThoai>
  </>
}

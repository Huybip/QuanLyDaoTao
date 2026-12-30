import { useEffect, useMemo, useState } from 'react'
import Chart from 'echarts-for-react'
import { CheckCircleIcon, DownloadIcon, GraphIcon, MortarBoardIcon, SearchIcon, StackIcon } from '@primer/octicons-react'
import { hocVuApi, type HocVu } from '../../api/hocVuApi'
import { diemApi, type DiemDong, type DiemLop } from '../../api/diemApi'
import { sinhVienApi, type SinhVien } from '../../api/sinhVienApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import './KetQuaPage.css'

const TRANG_THAI = { NHAP: 'Đang nhập', CHO_DUYET: 'Chờ duyệt', DA_DUYET: 'Đã công bố' }
const KIEU = [[10, 30, 60], [10, 40, 50]]
const so = (v: number | null) => (v === null ? '' : String(v))

export default function KetQuaPage({ quyen }: { quyen: string[] }) {
  const [lop, setLop] = useState<DiemLop[]>([])
  const [cuaToi, setCuaToi] = useState<DiemDong[]>([])
  const [hocVu, setHocVu] = useState<HocVu[]>([])
  const [sv, setSv] = useState<SinhVien | null>(null)
  const [mo, setMo] = useState<DiemLop | null>(null)
  const [hocKyLoc, setHocKyLoc] = useState('ALL')
  const [tuKhoa, setTuKhoa] = useState('')
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')

  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }

  async function taiBangDiem() {
    const r = await fetch('/api/hoc-vu/bang-diem')
    if (!r.ok) {
      setLoi((await r.json().catch(() => null))?.message ?? 'Không tải được bảng điểm.')
      return
    }
    setLoi('')
    const url = URL.createObjectURL(await r.blob())
    const a = document.createElement('a')
    a.href = url
    a.download = 'bang-diem.csv'
    a.click()
    URL.revokeObjectURL(url)
  }

  const tai = () =>
    Promise.all([
      diemApi.lop().then(setLop),
      diemApi.cuaToi().then(setCuaToi),
      hocVuApi.cuaToi().then(setHocVu),
      sinhVienApi.cuaToi().then(setSv).catch(() => null),
    ]).catch(baoLoi)

  useEffect(() => {
    void tai()
  }, [])

  const kyList = useMemo(
    () => [...new Set(cuaToi.map(d => d.hoc_ky).filter((k): k is string => Boolean(k)))],
    [cuaToi],
  )

  const diemLoc = useMemo(() => {
    const q = tuKhoa.trim().toLowerCase()
    return cuaToi.filter(d => {
      if (hocKyLoc !== 'ALL' && d.hoc_ky !== hocKyLoc) return false
      if (q && !(d.ten ?? '').toLowerCase().includes(q) && !(d.ma_lop ?? '').toLowerCase().includes(q)) return false
      return true
    })
  }, [cuaToi, hocKyLoc, tuKhoa])

  const moiNhat = hocVu[hocVu.length - 1]
  const diemCoSo = cuaToi.filter(d => d.tong_ket !== null)
  const tongTcCoDiem = diemCoSo.reduce((s, d) => s + (d.so_tin_chi ?? 0), 0)
  const tbHe10 = tongTcCoDiem
    ? Math.round((100 * diemCoSo.reduce((s, d) => s + (d.tong_ket ?? 0) * (d.so_tin_chi ?? 0), 0)) / tongTcCoDiem) / 100
    : 0

  const soDat = diemCoSo.filter(d => (d.he4 ?? 0) > 0 || (d.chu ?? 'F') !== 'F').length
  const soNo = diemCoSo.length - soDat

  const demChu = (nhom: string[]) => diemCoSo.filter(d => nhom.includes((d.chu ?? '').toUpperCase())).length
  const tongHp = diemCoSo.length || 1
  const phanBo = [
    { ten: 'Điểm A / A+ (Xuất sắc)', so: demChu(['A', 'A+']), mau: '#2563eb' },
    { ten: 'Điểm B / B+ (Khá - Giỏi)', so: demChu(['B', 'B+']), mau: '#16a34a' },
    { ten: 'Điểm C / C+ (Trung bình)', so: demChu(['C', 'C+']), mau: '#d97706' },
    { ten: 'Điểm D / F (Cảnh báo / Học lại)', so: demChu(['D', 'D+', 'F']), mau: '#dc2626' },
  ]

  if (mo) {
    return (
      <ChiTiet
        lop={lop.find(l => l.id === mo.id) ?? mo}
        quyen={quyen}
        dong={thongDiep => {
          setMo(null)
          setTin(thongDiep ?? '')
          void tai()
        }}
        lamMoi={tai}
      />
    )
  }

  return (
    <>
      <div className="kq-dau">
        <div>
          <h1>Kết quả học tập</h1>
          {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
          <p>{sv ? `Ngành ${sv.ten_nganh} (K${sv.khoa_hoc}) · Lớp ${sv.ma_lop}` : 'Tổng hợp điểm số, GPA và kết quả rèn luyện học tập'}</p>
        </div>
        {cuaToi.length > 0 && (
          <div className="kq-cong-cu">
            <ChonMuc
              ariaLabel="Lọc học kỳ"
              giaTri={hocKyLoc}
              danhSach={[
                { giaTri: 'ALL', nhan: 'Tất cả học kỳ' },
                ...kyList.map(k => ({ giaTri: k, nhan: `Học kỳ ${k}` })),
              ]}
              onChange={setHocKyLoc}
            />
            <div className="kq-o-tim">
              <SearchIcon size={14} />
              <input
                placeholder="Tìm mã, tên học phần..."
                value={tuKhoa}
                onChange={e => setTuKhoa(e.target.value)}
              />
            </div>
            <button type="button" className="kq-nut-tai" onClick={() => void taiBangDiem()}>
              <DownloadIcon size={14} /> Tải CSV
            </button>
          </div>
        )}
      </div>

      {loi && <p role="alert">{loi}</p>}

      {(cuaToi.length > 0 || hocVu.length > 0) && (
        <>
          <div className="kq-kpi-luoi">
            <div className="kq-kpi-the">
              <div className="kq-kpi-chu">
                <span className="kq-kpi-nhan">GPA tích lũy (Hệ 4)</span>
                <span className="kq-kpi-so" style={{ color: '#1d4ed8' }}>{moiNhat?.gpa_tl ?? '—'}</span>
                <span className="kq-kpi-phu">Xếp loại: {moiNhat?.xep_loai_tl ?? 'Chưa xếp loại'}</span>
              </div>
              <span className="kq-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
                <MortarBoardIcon size={17} />
              </span>
            </div>

            <div className="kq-kpi-the">
              <div className="kq-kpi-chu">
                <span className="kq-kpi-nhan">Điểm TB (Hệ 10)</span>
                <span className="kq-kpi-so">{diemCoSo.length ? tbHe10 : '—'}</span>
                <span className="kq-kpi-phu">Tính trên {diemCoSo.length} học phần có điểm</span>
              </div>
              <span className="kq-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
                <GraphIcon size={17} />
              </span>
            </div>

            <div className="kq-kpi-the">
              <div className="kq-kpi-chu">
                <span className="kq-kpi-nhan">Tín chỉ tích lũy</span>
                <span className="kq-kpi-so">{moiNhat?.tc_tl ?? 0}</span>
                <span className="kq-kpi-phu">Tín chỉ đã tích lũy</span>
              </div>
              <span className="kq-kpi-icon" style={{ background: '#ede9fe', color: '#4f46e5' }}>
                <StackIcon size={17} />
              </span>
            </div>

            <div className="kq-kpi-the">
              <div className="kq-kpi-chu">
                <span className="kq-kpi-nhan">Học phần đạt / Nợ</span>
                <span className="kq-kpi-so">{soDat} / {soNo}</span>
                <span className="kq-kpi-phu">{soNo === 0 ? 'Không có học phần nợ' : `${soNo} học phần cần học lại`}</span>
              </div>
              <span className="kq-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
                <CheckCircleIcon size={17} />
              </span>
            </div>
          </div>

          <div className="kq-hang-giua">
            <section className="khoi">
              <div className="tq-khoi-dau">
                <div>
                  <h2 className="tq-khoi-tieu-de">Xu hướng GPA theo học kỳ</h2>
                  <span style={{ fontSize: 12, color: '#64748b' }}>Điểm trung bình học kỳ (thang 4.00)</span>
                </div>
                {moiNhat?.gpa_tl != null && <span className="tq-the-nho">Tích lũy: {moiNhat.gpa_tl}</span>}
              </div>
              {hocVu.length ? (
                <Chart
                  style={{ height: 220 }}
                  option={{
                    tooltip: { trigger: 'axis' },
                    grid: { left: 36, right: 16, top: 26, bottom: 26 },
                    xAxis: { type: 'category', data: hocVu.map(h => h.hoc_ky), axisLine: { lineStyle: { color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11 } },
                    yAxis: { min: 0, max: 4, splitLine: { lineStyle: { type: 'dashed', color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11 } },
                    series: [{
                      name: 'GPA học kỳ',
                      type: 'bar',
                      barMaxWidth: 34,
                      label: { show: true, position: 'top', color: '#1e293b', fontWeight: 600 },
                      data: hocVu.map((h, i) => ({
                        value: h.gpa_hk ?? 0,
                        itemStyle: {
                          color: i === hocVu.length - 1 ? '#1d4ed8' : '#93c5fd',
                          borderRadius: [6, 6, 0, 0],
                        },
                      })),
                    }],
                  }}
                />
              ) : <p className="tq-trong">Chưa có dữ liệu GPA theo học kỳ.</p>}
            </section>

            <section className="khoi">
              <div className="tq-khoi-dau">
                <div>
                  <h2 className="tq-khoi-tieu-de">Phân bố điểm chữ ({diemCoSo.length} học phần)</h2>
                  <span style={{ fontSize: 12, color: '#64748b' }}>Thống kê xếp loại toàn khóa đến hiện tại</span>
                </div>
              </div>
              <div className="kq-phan-bo-ds">
                {phanBo.map(p => {
                  const pct = Math.round((1000 * p.so) / tongHp) / 10
                  return (
                    <div key={p.ten}>
                      <div className="kq-phan-bo-dong">
                        <strong>{p.ten}</strong>
                        <span>{p.so} HP · {pct}%</span>
                      </div>
                      <div className="kq-thanh-nen">
                        <div className="kq-thanh-gia-tri" style={{ width: `${pct}%`, background: p.mau }} />
                      </div>
                    </div>
                  )
                })}
              </div>
            </section>
          </div>
        </>
      )}

      {cuaToi.length > 0 && (
        <section className="khoi">
          <div className="tq-khoi-dau">
            <div>
              <h2 className="tq-khoi-tieu-de">Bảng điểm chi tiết học phần</h2>
              <span style={{ fontSize: 12, color: '#64748b' }}>Điểm thành phần, tổng kết thang 10 và quy đổi thang 4</span>
            </div>
            <span className="tq-the-nho">{diemLoc.length} học phần</span>
          </div>
          <div className="cuon">
            <table className="tq-bang">
              <thead>
                <tr>
                  <th>Học kỳ</th>
                  <th>Mã lớp</th>
                  <th>Tên học phần</th>
                  <th>TC</th>
                  <th>CC</th>
                  <th>GK</th>
                  <th>CK</th>
                  <th>Tổng kết</th>
                  <th>Điểm chữ</th>
                  <th>Hệ 4</th>
                  <th>Trạng thái</th>
                </tr>
              </thead>
              <tbody>
                {diemLoc.map(d => {
                  const dat = d.tong_ket !== null && ((d.he4 ?? 0) > 0 || (d.chu ?? 'F') !== 'F')
                  return (
                    <tr key={d.dang_ky_id}>
                      <td>{d.hoc_ky}</td>
                      <td>{d.ma_lop}</td>
                      <td><strong>{d.ten}</strong></td>
                      <td>{d.so_tin_chi}</td>
                      <td>{d.diem_cc ?? '—'}</td>
                      <td>{d.diem_gk ?? '—'}</td>
                      <td>{d.diem_ck ?? '—'}</td>
                      <td><strong>{d.tong_ket ?? '—'}</strong></td>
                      <td>{d.chu ? <span className="kq-diem-chu-pill">{d.chu}</span> : '—'}</td>
                      <td>{d.he4 ?? '—'}</td>
                      <td>
                        {d.tong_ket === null ? (
                          <span className="tq-the-nho">Chưa có điểm</span>
                        ) : dat ? (
                          <span className="kq-dat-pill">Đạt</span>
                        ) : (
                          <span className="kq-truot-pill">Không đạt</span>
                        )}
                      </td>
                    </tr>
                  )
                })}
                {!diemLoc.length && (
                  <tr><td colSpan={11}>Không có học phần nào khớp điều kiện lọc.</td></tr>
                )}
              </tbody>
            </table>
          </div>
        </section>
      )}

      {lop.length > 0 && (
        <section className="khoi" style={{ marginTop: 16 }}>
          <div className="tq-khoi-dau">
            <h2 className="tq-khoi-tieu-de">Điểm theo lớp học phần</h2>
          </div>
          <div className="cuon">
            <table>
              <thead><tr><th>Học kỳ</th><th>Lớp</th><th>Học phần</th><th>Sĩ số</th><th>Trọng số CC-GK-CK</th><th>Trạng thái</th><th /></tr></thead>
              <tbody>
                {lop.map(l => (
                  <tr key={l.id}>
                    <td>{l.hoc_ky}</td><td>{l.ma}</td><td>{l.ten}</td><td>{l.si_so}</td>
                    <td>{l.trong_so_cc}-{l.trong_so_gk}-{l.trong_so_ck}</td><td>{TRANG_THAI[l.trang_thai_diem]}</td>
                    <td><button onClick={() => setMo(l)}>Mở</button></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      )}

      {!cuaToi.length && !lop.length && !loi && <p>Chưa có điểm nào để hiển thị.</p>}
    </>
  )
}

function ChiTiet({ lop, quyen, dong, lamMoi }: { lop: DiemLop; quyen: string[]; dong: (thongDiep?: string) => void; lamMoi: () => Promise<unknown> }) {
  const [ds, setDs] = useState<DiemDong[]>([])
  const [tin, setTin] = useState('')
  const [loi, setLoi] = useState('')
  const nhap = lop.la_giang_vien && lop.trang_thai_diem === 'NHAP' && quyen.includes('DIEM_NHAP')
  const duyet = lop.trang_thai_diem === 'CHO_DUYET' && quyen.includes('DIEM_DUYET')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => diemApi.chiTiet(lop.id).then(setDs, baoLoi)
  useEffect(() => { void tai() }, [])
  const sua = (id: number, k: 'diem_cc' | 'diem_gk' | 'diem_ck', v: string) =>
    setDs(ds.map(d => d.dang_ky_id === id ? { ...d, [k]: v === '' ? null : Number(v) } : d))
  const luu = () => diemApi.luu(lop.id, ds.map(d => ({ id: d.dang_ky_id, cc: d.diem_cc, gk: d.diem_gk, ck: d.diem_ck })))
  const chay = (viec: () => Promise<void>, thongDiep: string, ve = false) => viec().then(async () => {
    setLoi('')
    if (ve) { dong(thongDiep); return }
    await Promise.all([lamMoi(), tai()])
    setTin(thongDiep)
  }, baoLoi)

  return <>
    <h1>{lop.ma} - {lop.ten}</h1>
    <p>Học kỳ {lop.hoc_ky}. Trạng thái: <strong>{TRANG_THAI[lop.trang_thai_diem]}</strong>. Trọng số chuyên cần - giữa kỳ - cuối kỳ: {lop.trong_so_cc}-{lop.trong_so_gk}-{lop.trong_so_ck}.</p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    <p className="cong-cu">
      <button onClick={() => dong()}>Quay lại</button>
      {nhap && KIEU.map(([a, b, c]) => <button key={`${a}${b}`} onClick={() => chay(() => diemApi.trongSo(lop.id, a, b, c), 'Cập nhật trọng số điểm thành công.')}>Trọng số {a}-{b}-{c}</button>)}
      {nhap && <button onClick={() => chay(luu, 'Lưu điểm thành công.')}>Lưu điểm</button>}
      {nhap && <button onClick={() => confirm('Gửi duyệt sẽ khóa việc sửa điểm. Tiếp tục?') && chay(async () => { await luu(); await diemApi.guiDuyet(lop.id) }, 'Lưu điểm và gửi duyệt thành công.')}>Lưu và gửi duyệt</button>}
      {duyet && <button onClick={() => chay(() => diemApi.duyet(lop.id), 'Phê duyệt và công bố điểm thành công.', true)}>Phê duyệt và công bố</button>}
      {duyet && <button onClick={() => chay(() => diemApi.traLai(lop.id), 'Trả lại bảng điểm thành công.', true)}>Trả lại</button>}
    </p>
    <div className="khoi cuon"><table>
      <thead><tr><th>Mã sinh viên</th><th>Họ tên</th><th>Chuyên cần</th><th>Giữa kỳ</th><th>Cuối kỳ</th><th>Tổng kết (10)</th><th>Điểm chữ</th><th>Hệ 4</th></tr></thead>
      <tbody>{ds.map(d => <tr key={d.dang_ky_id}><td>{d.ten_dang_nhap}</td><td>{d.ho_ten}</td>
        {(['diem_cc', 'diem_gk', 'diem_ck'] as const).map(k => <td key={k}>{nhap
          ? <input type="number" min={0} max={10} step={0.1} style={{ width: 70 }} value={so(d[k])} onChange={e => sua(d.dang_ky_id, k, e.target.value)} />
          : d[k]}</td>)}
        <td>{d.tong_ket}</td><td>{d.chu}</td><td>{d.he4}</td></tr>)}
      {!ds.length && <tr><td colSpan={8}>Lớp chưa có sinh viên đăng ký.</td></tr>}</tbody></table></div>
    {nhap && <p>Tổng kết chỉ hiện sau khi lưu và đủ ba điểm. Điểm làm tròn một chữ số thập phân.</p>}
  </>
}

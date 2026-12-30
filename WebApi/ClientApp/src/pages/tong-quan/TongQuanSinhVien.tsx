import { useEffect, useState, type FormEvent, type ReactNode } from 'react'
import Chart from 'echarts-for-react'
import {
  AlertIcon,
  CalendarIcon,
  CheckCircleIcon,
  CreditCardIcon,
  HubotIcon,
  IdBadgeIcon,
  MortarBoardIcon,
  StarIcon,
} from '@primer/octicons-react'
import { ctdtApi, type TienDo } from '../../api/ctdtApi'
import { diemApi, type DiemDong } from '../../api/diemApi'
import { hocVuApi, type HocVu } from '../../api/hocVuApi'
import { sinhVienApi, type SinhVien } from '../../api/sinhVienApi'
import { taiChinhApi, type Phieu } from '../../api/taiChinhApi'
import { thoiKhoaBieuApi, type Lich } from '../../api/thoiKhoaBieuApi'

const THU = [2, 3, 4, 5, 6, 7, 8]
const tenThu = (t: number) => (t === 8 ? 'CN' : `Thứ ${t}`)
const CA = [
  { ten: 'Sáng', gio: '7h-11h', tu: 1, den: 5 },
  { ten: 'Chiều', gio: '13h-17h', tu: 6, den: 10 },
  { ten: 'Tối', gio: '17h-21h', tu: 11, den: 14 },
]

const tien = (n: number) => `${n.toLocaleString('vi-VN')} VNĐ`

function Khoi({ ten, phu, children }: { ten: string; phu?: ReactNode; children: ReactNode }) {
  return (
    <section className="khoi">
      <div className="tq-khoi-dau">
        <h2 className="tq-khoi-tieu-de">{ten}</h2>
        {phu}
      </div>
      {children}
    </section>
  )
}

export default function TongQuanSinhVien({
  hoTen,
  hocKy,
  moMuc,
}: {
  hoTen: string
  hocKy: string | null
  moMuc?: (ma: string) => void
}) {
  const [sv, setSv] = useState<SinhVien | null>(null)
  const [hocVu, setHocVu] = useState<HocVu[]>([])
  const [lich, setLich] = useState<Lich[]>([])
  const [diem, setDiem] = useState<DiemDong[]>([])
  const [phieu, setPhieu] = useState<Phieu[]>([])
  const [tienDo, setTienDo] = useState<TienDo[]>([])
  const [cauHoi, setCauHoi] = useState('')
  const [traLoiAi, setTraLoiAi] = useState('')

  useEffect(() => {
    void Promise.all([
      sinhVienApi.cuaToi().then(setSv).catch(() => null),
      hocVuApi.cuaToi().then(setHocVu).catch(() => []),
      thoiKhoaBieuApi.lich().then(setLich).catch(() => []),
      diemApi.cuaToi().then(setDiem).catch(() => []),
      taiChinhApi.cuaToi().then(setPhieu).catch(() => []),
      ctdtApi.tienDo().then(setTienDo).catch(() => []),
    ])
  }, [])

  const moiNhat = hocVu[hocVu.length - 1]
  const tcTichLuy = moiNhat?.tc_tl ?? 0
  const tcMucTieu = tienDo[0]?.tin_chi_toi_thieu || 130
  const pctTc = Math.min(100, Math.round((1000 * tcTichLuy) / tcMucTieu) / 10)
  const soCanhBao = hocVu.filter(h => h.canh_bao).length
  const hkHienTai = hocKy ?? moiNhat?.hoc_ky ?? lich[0]?.hoc_ky ?? 'Hiện tại'

  const lichTrongKy = lich.filter(l => !hkHienTai || l.hoc_ky === hkHienTai)
  const diemGanDay = diem.filter(d => d.tong_ket !== null).slice(0, 5)

  const tcDangHoc = tienDo.filter(t => t.trang_thai === 'DANG_HOC').reduce((s, t) => s + t.so_tin_chi, 0)
  const tcConLai = Math.max(0, tcMucTieu - tcTichLuy - tcDangHoc)

  const tongNo = phieu.reduce((s, p) => s + p.con_no, 0)
  const tongPhaiDong = phieu.reduce((s, p) => s + p.phai_dong, 0)
  const tongDaDong = phieu.reduce((s, p) => s + p.da_dong, 0)

  function guiAi(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    if (!cauHoi.trim()) return
    setTraLoiAi('Trợ lý học tập AI đang được hoàn thiện. Bạn có thể xem chi tiết tại mục Tiến độ học tập và Cảnh báo học vụ.')
    setCauHoi('')
  }

  return (
    <>
      <div className="sv-banner">
        <div className="sv-banner-trai">
          <span className="sv-banner-icon" aria-hidden="true">
            <MortarBoardIcon size={20} />
          </span>
          <div>
            <h1>Xin chào, {sv?.ho_ten ?? hoTen}!</h1>
            <p>Chúc bạn một học kỳ học tập hiệu quả! Theo dõi lịch học, điểm số và tiến độ tín chỉ tại đây.</p>
          </div>
        </div>
        {sv && (
          <span className="sv-mssv-pill">
            <IdBadgeIcon size={14} /> MSSV: {sv.ma_sv} · {sv.ma_lop}
          </span>
        )}
      </div>

      <div className="tq-kpi-luoi">
        <div className="tq-kpi-the">
          <div className="tq-kpi-tren">
            <span className="tq-kpi-nhan">Tổng tín chỉ tích lũy</span>
            <span className="tq-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
              <MortarBoardIcon size={15} />
            </span>
          </div>
          <div className="tq-kpi-giua">
            <span className="tq-kpi-so">{tcTichLuy} / {tcMucTieu}</span>
            <span className="tq-kpi-badge" style={{ background: '#eff6ff', color: '#1d4ed8' }}>{pctTc}%</span>
          </div>
          <div className="kq-thanh-nen">
            <div className="kq-thanh-gia-tri" style={{ width: `${pctTc}%`, background: '#1d4ed8' }} />
          </div>
        </div>

        <div className="tq-kpi-the">
          <div className="tq-kpi-tren">
            <span className="tq-kpi-nhan">Điểm trung bình tích lũy (Hệ 4)</span>
            <span className="tq-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
              <StarIcon size={15} />
            </span>
          </div>
          <div className="tq-kpi-giua">
            <span className="tq-kpi-so">{moiNhat?.gpa_tl ?? '—'}</span>
          </div>
          <span className="tq-kpi-phu">Xếp loại: {moiNhat?.xep_loai_tl ?? 'Chưa xếp loại'}</span>
        </div>

        <div className="tq-kpi-the">
          <div className="tq-kpi-tren">
            <span className="tq-kpi-nhan">Cảnh báo học vụ</span>
            <span className="tq-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
              <AlertIcon size={15} />
            </span>
          </div>
          <div className="tq-kpi-giua">
            <span className="tq-kpi-so" style={{ color: soCanhBao > 0 ? '#dc2626' : '#15803d' }}>{soCanhBao}</span>
            {moMuc && <button type="button" className="tq-link" onClick={() => moMuc('CANH_BAO')}>Xem chi tiết →</button>}
          </div>
          <span className="tq-kpi-phu">{soCanhBao > 0 ? 'Cần kiểm tra học kỳ gần nhất' : 'Tình trạng học vụ ổn định'}</span>
        </div>

        <div className="tq-kpi-the">
          <div className="tq-kpi-tren">
            <span className="tq-kpi-nhan">Học kỳ hiện tại</span>
            <span className="tq-kpi-icon" style={{ background: '#f1f5f9', color: '#475569' }}>
              <CalendarIcon size={15} />
            </span>
          </div>
          <div className="tq-kpi-giua">
            <span className="tq-kpi-so" style={{ fontSize: 20 }}>{hkHienTai}</span>
          </div>
          <span className="tq-kpi-phu">{lichTrongKy.length} buổi học / tuần</span>
        </div>
      </div>

      <div className="sv-hang-giua">
        <Khoi
          ten="Thời khóa biểu tuần này"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('THOI_KHOA_BIEU')}>Xem đầy đủ →</button> : undefined}
        >
          <div className="cuon">
            <table className="sv-tkb-bang">
              <thead>
                <tr>
                  <th className="sv-tkb-ca">Ca học</th>
                  {THU.map(t => <th key={t}>{tenThu(t)}</th>)}
                </tr>
              </thead>
              <tbody>
                {CA.map(ca => (
                  <tr key={ca.ten}>
                    <td className="sv-tkb-ca">
                      {ca.ten}
                      <small>{ca.gio}</small>
                    </td>
                    {THU.map(t => {
                      const items = lichTrongKy.filter(l => l.thu === t && l.tiet_bat_dau >= ca.tu && l.tiet_bat_dau <= ca.den)
                      return (
                        <td key={t}>
                          {items.map(l => (
                            <div key={l.id} className={/thực hành|lab/i.test(l.ten) ? 'sv-tkb-pill la-th' : 'sv-tkb-pill'}>
                              <strong>{l.ten}</strong>
                              <span>({l.ma_phong})</span>
                            </div>
                          ))}
                        </td>
                      )
                    })}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Khoi>

        <Khoi
          ten="Kết quả học tập gần đây"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('KET_QUA')}>Xem chi tiết →</button> : undefined}
        >
          {diemGanDay.length ? (
            <div className="cuon">
              <table className="tq-bang">
                <thead>
                  <tr><th>Học phần</th><th>GK</th><th>CK</th><th>Tổng kết</th></tr>
                </thead>
                <tbody>
                  {diemGanDay.map(d => (
                    <tr key={d.dang_ky_id}>
                      <td><strong>{d.ten}</strong></td>
                      <td>{d.diem_gk ?? '—'}</td>
                      <td>{d.diem_ck ?? '—'}</td>
                      <td><span className="sv-diem-pill">{d.tong_ket}</span></td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : <p className="tq-trong">Chưa có điểm học phần nào được công bố.</p>}
        </Khoi>
      </div>

      <div className="sv-hang-ba">
        <Khoi ten="Tiến độ học tập">
          <Chart
            style={{ height: 175 }}
            option={{
              color: ['#1d4ed8', '#93c5fd', '#e2e8f0'],
              legend: { right: 4, top: 'middle', orient: 'vertical', itemWidth: 9, itemHeight: 9, icon: 'circle', textStyle: { fontSize: 12, color: '#475569' } },
              title: {
                text: `${pctTc}%`,
                left: '28%',
                top: '42%',
                textAlign: 'center',
                textStyle: { fontSize: 18, fontWeight: 700, color: '#0f172a' },
              },
              series: [{
                type: 'pie',
                radius: ['52%', '74%'],
                center: ['30%', '50%'],
                label: { show: false },
                data: [
                  { name: `Hoàn thành (${tcTichLuy} TC)`, value: tcTichLuy },
                  { name: `Đang học (${tcDangHoc} TC)`, value: tcDangHoc },
                  { name: `Còn lại (${tcConLai} TC)`, value: tcConLai },
                ],
              }],
            }}
          />
        </Khoi>

        <Khoi
          ten="Cảnh báo học vụ"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('CANH_BAO')}>Xem tất cả →</button> : undefined}
        >
          {moiNhat?.canh_bao ? (
            <div className="sv-canh-bao-do">
              <strong>Bạn đang có cảnh báo học vụ ({moiNhat.hoc_ky})</strong>
              <p style={{ margin: '6px 0 0' }}>{moiNhat.ly_do ?? 'Vui lòng liên hệ cố vấn học tập để được hỗ trợ.'}</p>
            </div>
          ) : (
            <div className="sv-canh-bao-xanh">
              <strong><CheckCircleIcon size={14} /> Không có cảnh báo học vụ</strong>
              <p style={{ margin: '6px 0 0' }}>Kết quả học tập của bạn đang đạt yêu cầu quy chế đào tạo.</p>
            </div>
          )}
        </Khoi>

        <Khoi
          ten="Học phí"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('TAI_CHINH')}>Xem chi tiết →</button> : undefined}
        >
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
              <strong style={{ fontSize: 20, color: '#0f172a' }}>{tien(tongNo > 0 ? tongNo : tongDaDong)}</strong>
              <span className="tq-kpi-icon" style={{ background: tongNo > 0 ? '#fef3c7' : '#dcfce7', color: tongNo > 0 ? '#d97706' : '#15803d' }}>
                <CreditCardIcon size={16} />
              </span>
            </div>
            <span style={{ fontSize: 12.5, color: tongNo > 0 ? '#b45309' : '#15803d', fontWeight: 600 }}>
              {tongNo > 0 ? 'Còn nợ học phí cần thanh toán' : 'Đã hoàn tất học phí'}
            </span>
            <div className="kq-thanh-nen">
              <div
                className="kq-thanh-gia-tri"
                style={{
                  width: `${tongPhaiDong ? Math.round((100 * tongDaDong) / tongPhaiDong) : 100}%`,
                  background: tongNo > 0 ? '#d97706' : '#16a34a',
                }}
              />
            </div>
          </div>
        </Khoi>
      </div>

      <div className="sv-hang-cuoi">
        <Khoi ten="Thông báo học vụ mới nhất">
          <div className="tq-hoat-dong-ds">
            <div className="tq-hoat-dong-muc">
              <span className="tq-hd-icon" style={{ background: '#dbeafe', color: '#1d4ed8' }}><CalendarIcon size={14} /></span>
              <div className="tq-hd-noi-dung">
                <strong>Thời khóa biểu học kỳ {hkHienTai}</strong>
                <span>Hiện có {lichTrongKy.length} buổi học mỗi tuần trong kế hoạch học tập.</span>
              </div>
            </div>
            <div className="tq-hoat-dong-muc">
              <span className="tq-hd-icon" style={{ background: '#dcfce7', color: '#15803d' }}><CreditCardIcon size={14} /></span>
              <div className="tq-hoat-dong-noi-dung">
                <strong>Tình trạng học phí</strong>
                <span>{tongNo > 0 ? `Còn ${tien(tongNo)} chưa thanh toán.` : 'Đã hoàn tất toàn bộ học phí đã phát sinh.'}</span>
              </div>
            </div>
          </div>
        </Khoi>

        <Khoi ten="Chat với trợ lý học tập AI">
          <div className="sv-ai-hop">
            <p style={{ margin: 0, fontSize: 12.5, color: '#64748b' }}>
              <HubotIcon size={14} /> Hỏi đáp, tư vấn, hỗ trợ các vấn đề về quy chế và kế hoạch học tập.
            </p>
            {traLoiAi && <p style={{ margin: 0, fontSize: 12.5, color: '#1e40af', background: '#eff6ff', padding: '8px 10px', borderRadius: 8 }}>{traLoiAi}</p>}
            <form className="sv-ai-form" onSubmit={guiAi}>
              <input
                placeholder="Nhập câu hỏi của bạn..."
                value={cauHoi}
                onChange={e => setCauHoi(e.target.value)}
              />
              <button type="submit">Gửi</button>
            </form>
          </div>
        </Khoi>
      </div>
    </>
  )
}

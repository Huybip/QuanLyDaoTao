import { useEffect, useState, type ReactNode } from 'react'
import Chart from 'echarts-for-react'
import {
  AlertIcon,
  BookIcon,
  CalendarIcon,
  CheckCircleIcon,
  MortarBoardIcon,
  OrganizationIcon,
  PeopleIcon,
  ShieldCheckIcon,
  StackIcon,
} from '@primer/octicons-react'
import { daoTaoApi, type Dong } from '../../api/daoTaoApi'
import { diemApi, type DiemLop } from '../../api/diemApi'
import { type TongQuan } from '../../api/tongQuanApi'
import { ChonMuc } from './ChonMuc'

type DuLieuPdt = {
  nganh: Dong[]
  hocPhan: Dong[]
  lopHp: Dong[]
  diemLop: DiemLop[]
}

type YeuCau = {
  ma: string
  donVi: string
  noiDung: string
  trangThai: string
  muc: string
  loai: 'HOC_PHAN' | 'DIEM'
}

const so = (n: number) => n.toLocaleString('vi-VN')

function Khoi({ ten, moTa, phu, children }: { ten: string; moTa?: string; phu?: ReactNode; children: ReactNode }) {
  return (
    <section className="khoi">
      <div className="tq-khoi-dau">
        <div>
          <h2 className="tq-khoi-tieu-de">{ten}</h2>
          {moTa && <span style={{ fontSize: 12, color: '#64748b' }}>{moTa}</span>}
        </div>
        {phu}
      </div>
      {children}
    </section>
  )
}

export default function TongQuanPhongDaoTao({
  d,
  hocKy,
  onDoiHocKy,
  moMuc,
}: {
  d: TongQuan
  hocKy?: string
  onDoiHocKy: (hk: string) => void
  moMuc?: (ma: string) => void
}) {
  const [pdt, setPdt] = useState<DuLieuPdt>({ nganh: [], hocPhan: [], lopHp: [], diemLop: [] })
  const [khoaChon, setKhoaChon] = useState<string>('ALL')
  const [boLocYc, setBoLocYc] = useState<'ALL' | 'HOC_PHAN' | 'DIEM'>('ALL')

  useEffect(() => {
    Promise.all([
      daoTaoApi.danhSach('nganh').catch(() => [] as Dong[]),
      daoTaoApi.danhSach('hoc-phan').catch(() => [] as Dong[]),
      daoTaoApi.danhSach('lop-hoc-phan').catch(() => [] as Dong[]),
      diemApi.lop().catch(() => [] as DiemLop[]),
    ]).then(([nganh, hocPhan, lopHp, diemLop]) => {
      setPdt({ nganh, hocPhan, lopHp, diemLop })
    })
  }, [hocKy])

  const hkHienTai = hocKy ?? d.hoc_ky ?? ''
  const lopTrongKy = hkHienTai ? pdt.lopHp.filter(l => !l.hoc_ky || l.hoc_ky === hkHienTai) : pdt.lopHp
  const lopDaPhanCong = lopTrongKy.filter(l => l.giang_vien_id != null).length
  const lopChuaPhanCong = Math.max(0, lopTrongKy.length - lopDaPhanCong)
  const tyLeMoLop = lopTrongKy.length ? Math.round((1000 * lopDaPhanCong) / lopTrongKy.length) / 10 : 0

  const dangKy = d.dang_ky_theo_khoa_hoc ?? []
  const tongSvDangKy = dangKy.reduce((s, k) => s + k.da_dang_ky, 0)
  const tongSvChuaDangKy = dangKy.reduce((s, k) => s + k.chua_dang_ky, 0)
  const tongSvDot = tongSvDangKy + tongSvChuaDangKy
  const tyLeDangKy = tongSvDot ? Math.round((1000 * tongSvDangKy) / tongSvDot) / 10 : 0

  const diemTrongKy = hkHienTai ? pdt.diemLop.filter(l => l.hoc_ky === hkHienTai) : pdt.diemLop
  const diemDaNop = diemTrongKy.filter(l => l.trang_thai_diem !== 'NHAP').length
  const tyLeKhoaSo = diemTrongKy.length ? Math.round((1000 * diemDaNop) / diemTrongKy.length) / 10 : 0

  const hpDaDuyet = pdt.hocPhan.filter(h => h.trang_thai !== 'CHO_DUYET').length
  const tyLeHpDuyet = pdt.hocPhan.length ? Math.round((1000 * hpDaDuyet) / pdt.hocPhan.length) / 10 : 0

  const theoKhoaLoc = khoaChon === 'ALL' ? (d.theo_khoa ?? []) : (d.theo_khoa ?? []).filter(k => k.ten === khoaChon)

  const kpis = [
    {
      ten: 'Chương trình đào tạo',
      giaTri: so(pdt.nganh.length),
      phu: 'Ngành',
      icon: <MortarBoardIcon size={16} />,
      iconBg: '#e8f0fe',
      iconColor: '#1d4ed8',
    },
    {
      ten: 'Học phần',
      giaTri: so(pdt.hocPhan.length),
      phu: 'Học phần',
      icon: <BookIcon size={16} />,
      iconBg: '#dcfce7',
      iconColor: '#15803d',
    },
    {
      ten: 'Lớp học phần',
      giaTri: so(lopTrongKy.length),
      phu: 'Lớp',
      icon: <StackIcon size={16} />,
      iconBg: '#ede9fe',
      iconColor: '#4f46e5',
    },
    {
      ten: 'Sinh viên đăng ký',
      giaTri: so(tongSvDangKy),
      phu: 'Sinh viên',
      icon: <PeopleIcon size={16} />,
      iconBg: '#fef3c7',
      iconColor: '#d97706',
    },
    {
      ten: 'Tỷ lệ tốt nghiệp đúng hạn',
      giaTri: d.ty_le_dung_han != null ? `${d.ty_le_dung_han}%` : 'Chưa có',
      badge: `${so(d.da_tot_nghiep)} SV`,
      phu: 'Đợt xét tốt nghiệp gần nhất',
      icon: <ShieldCheckIcon size={16} />,
      iconBg: '#dcfce7',
      iconColor: '#15803d',
    },
  ]

  const canhBaoHeThong = [
    {
      tieuDe: `${so(d.canh_bao)} sinh viên đang bị cảnh báo học vụ`,
      phu: `Chiếm ${d.so_sv_xet ? Math.round((1000 * d.canh_bao) / d.so_sv_xet) / 10 : 0}% trên ${so(d.so_sv_xet)} SV được xét`,
      bg: '#fee2e2',
      color: '#dc2626',
    },
    ...(d.hoc_phan_truot ?? []).slice(0, 1).map(hp => ({
      tieuDe: `${hp.ten} có tỷ lệ không đạt ${hp.ty_le_truot}%`,
      phu: `${so(hp.so_truot)}/${so(hp.so_sv)} sinh viên trượt (${hp.don_vi})`,
      bg: '#fef3c7',
      color: '#d97706',
    })),
    {
      tieuDe: `${so(lopChuaPhanCong)} lớp học phần chưa phân công giảng viên`,
      phu: `Học kỳ ${hkHienTai || 'hiện tại'}`,
      bg: '#dbeafe',
      color: '#1d4ed8',
    },
  ]

  const tienDoNghiepVu = [
    {
      ten: 'Mở lớp & phân công giảng dạy',
      trangThai: tyLeMoLop === 100 ? `Hoàn tất · 100%` : `${tyLeMoLop}%`,
      badgeBg: '#dcfce7',
      badgeColor: '#15803d',
      barColor: '#16a34a',
      tyLe: tyLeMoLop,
      phu: `${so(lopDaPhanCong)} / ${so(lopTrongKy.length)} lớp đã phân công giảng viên`,
    },
    {
      ten: 'Đăng ký tín chỉ & điều chỉnh',
      trangThai: `${tyLeDangKy}%`,
      badgeBg: '#dbeafe',
      badgeColor: '#1d4ed8',
      barColor: '#2563eb',
      tyLe: tyLeDangKy,
      phu: `${so(tongSvDangKy)} / ${so(tongSvDot)} lượt sinh viên đã đăng ký`,
    },
    {
      ten: 'Khóa sổ & nộp bảng điểm',
      trangThai: `${tyLeKhoaSo}%`,
      badgeBg: '#fef3c7',
      badgeColor: '#b45309',
      barColor: '#d97706',
      tyLe: tyLeKhoaSo,
      phu: `${so(diemDaNop)} / ${so(diemTrongKy.length)} lớp đã gửi duyệt hoặc phê duyệt điểm`,
    },
    {
      ten: 'Phê duyệt danh mục học phần',
      trangThai: `${pdt.hocPhan.length - hpDaDuyet} chờ duyệt`,
      badgeBg: '#fee2e2',
      badgeColor: '#b91c1c',
      barColor: '#dc2626',
      tyLe: tyLeHpDuyet,
      phu: `Đã duyệt ${so(hpDaDuyet)} / ${so(pdt.hocPhan.length)} học phần`,
    },
  ]

  const yeuCauCho: YeuCau[] = [
    ...pdt.hocPhan
      .filter(h => h.trang_thai === 'CHO_DUYET')
      .map(h => ({
        ma: h.ma,
        donVi: h.ten_cha ?? 'Bộ môn',
        noiDung: `Đề nghị phê duyệt học phần ${h.ten ?? h.ma} (${h.so ?? 0} tín chỉ)`,
        trangThai: 'Chờ duyệt',
        muc: 'HOC_PHAN',
        loai: 'HOC_PHAN' as const,
      })),
    ...diemTrongKy
      .filter(l => l.trang_thai_diem === 'CHO_DUYET')
      .map(l => ({
        ma: l.ma,
        donVi: `Lớp ${l.ma}`,
        noiDung: `Bảng điểm học phần ${l.ten} (${l.si_so} SV) chờ phòng đào tạo phê duyệt`,
        trangThai: 'Chờ duyệt',
        muc: 'KET_QUA',
        loai: 'DIEM' as const,
      })),
  ]

  const yeuCauHienThi = boLocYc === 'ALL' ? yeuCauCho : yeuCauCho.filter(y => y.loai === boLocYc)

  return (
    <>
      <header className="tq-tieu-de">
        <div className="tq-tieu-de-trai">
          <div className="tq-tieu-de-icon" aria-hidden="true">
            <OrganizationIcon size={18} />
          </div>
          <div>
            <h1>Chào mừng, Phòng Đào tạo!</h1>
            <p>Theo dõi và quản lý toàn bộ hoạt động đào tạo của Nhà trường</p>
          </div>
        </div>
        <div className="pdt-bo-loc">
          <ChonMuc
            ariaLabel="Học kỳ"
            icon={<CalendarIcon size={14} />}
            giaTri={d.hoc_ky ?? ''}
            danhSach={(d.danh_sach_hoc_ky ?? []).map(k => ({ giaTri: k.hoc_ky, nhan: `Học kỳ hiện tại: ${k.hoc_ky}` }))}
            onChange={onDoiHocKy}
          />
          <ChonMuc
            ariaLabel="Phạm vi đơn vị"
            giaTri={khoaChon}
            danhSach={[
              { giaTri: 'ALL', nhan: 'Toàn trường' },
              ...(d.theo_khoa ?? []).map(k => ({ giaTri: k.ten, nhan: k.ten })),
            ]}
            onChange={setKhoaChon}
          />
        </div>
      </header>

      <div className="pdt-kpi-luoi">
        {kpis.map(k => (
          <div key={k.ten} className="tq-kpi-the">
            <div className="tq-kpi-tren">
              <span className="tq-kpi-nhan">{k.ten}</span>
              <span className="tq-kpi-icon" style={{ background: k.iconBg, color: k.iconColor }}>
                {k.icon}
              </span>
            </div>
            <div className="tq-kpi-giua">
              <span className="tq-kpi-so">{k.giaTri}</span>
              {k.badge && (
                <span className="tq-kpi-badge" style={{ background: '#ecfdf5', color: '#15803d' }}>
                  {k.badge}
                </span>
              )}
            </div>
            <span className="tq-kpi-phu">{k.phu}</span>
          </div>
        ))}
      </div>

      <div className="tq-hang-giua">
        <Khoi ten="Thống kê đăng ký tín chỉ" phu={<span className="tq-the-nho">Học kỳ này</span>}>
          {dangKy.length ? (
            <Chart
              style={{ height: 245 }}
              option={{
                color: ['#1d4ed8', '#bfdbfe'],
                legend: { top: 0, itemWidth: 10, itemHeight: 10, icon: 'circle', textStyle: { color: '#475569', fontSize: 12 } },
                tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
                grid: { left: 40, right: 12, top: 38, bottom: 26 },
                xAxis: { type: 'category', data: dangKy.map(k => `Khóa ${k.khoa_hoc}`), axisLine: { lineStyle: { color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11 } },
                yAxis: { splitLine: { lineStyle: { type: 'dashed', color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11 } },
                series: [
                  { name: 'Đăng ký', type: 'bar', barMaxWidth: 20, itemStyle: { borderRadius: [4, 4, 0, 0] }, data: dangKy.map(k => k.da_dang_ky) },
                  { name: 'Chưa đăng ký', type: 'bar', barMaxWidth: 20, itemStyle: { borderRadius: [4, 4, 0, 0] }, data: dangKy.map(k => k.chua_dang_ky) },
                ],
              }}
            />
          ) : <p className="tq-trong">Chưa có dữ liệu đăng ký.</p>}
        </Khoi>

        <Khoi
          ten="Tình hình mở lớp học phần"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('LOP_HP')}>Xem chi tiết →</button> : undefined}
        >
          {lopTrongKy.length ? (
            <Chart
              style={{ height: 245 }}
              option={{
                color: ['#1d4ed8', '#e2e8f0'],
                legend: { bottom: 0, itemWidth: 10, itemHeight: 10, icon: 'circle', textStyle: { color: '#475569', fontSize: 12 } },
                tooltip: { trigger: 'item' },
                title: {
                  text: `${tyLeMoLop}%`,
                  subtext: 'Đã phân công',
                  left: 'center',
                  top: '36%',
                  textStyle: { fontSize: 22, fontWeight: 700, color: '#0f172a' },
                  subtextStyle: { fontSize: 11.5, color: '#64748b' },
                },
                series: [{
                  type: 'pie',
                  radius: ['52%', '74%'],
                  center: ['50%', '44%'],
                  label: { show: false },
                  data: [
                    { name: `Đã phân công (${lopDaPhanCong})`, value: lopDaPhanCong },
                    { name: `Chưa phân công (${lopChuaPhanCong})`, value: lopChuaPhanCong },
                  ],
                }],
              }}
            />
          ) : <p className="tq-trong">Chưa có lớp học phần.</p>}
        </Khoi>

        <Khoi
          ten="Cảnh báo và đề xuất từ hệ thống"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('CANH_BAO')}>Xem tất cả →</button> : undefined}
        >
          <div className="tq-hoat-dong-ds">
            {canhBaoHeThong.map((c, i) => (
              <div key={i} className="tq-hoat-dong-muc">
                <span className="tq-hd-icon" style={{ background: c.bg, color: c.color }}>
                  <AlertIcon size={14} />
                </span>
                <div className="tq-hd-noi-dung">
                  <strong>{c.tieuDe}</strong>
                  <span>{c.phu}</span>
                </div>
              </div>
            ))}
          </div>
        </Khoi>
      </div>

      <div className="pdt-hang-hai">
        <Khoi
          ten="Tiến độ nghiệp vụ học kỳ"
          moTa={`Các mốc triển khai đào tạo ${hkHienTai}`}
          phu={<span className="tq-the-nho">{hkHienTai || 'Học kỳ'}</span>}
        >
          <div className="pdt-tien-do-ds">
            {tienDoNghiepVu.map(m => (
              <div key={m.ten}>
                <div className="pdt-tien-do-dau">
                  <strong>{m.ten}</strong>
                  <span className="pdt-trang-thai-pill" style={{ background: m.badgeBg, color: m.badgeColor }}>
                    {m.trangThai}
                  </span>
                </div>
                <div className="pdt-thanh-nen">
                  <div className="pdt-thanh-gia-tri" style={{ width: `${m.tyLe}%`, background: m.barColor }} />
                </div>
                <span className="pdt-tien-do-phu">{m.phu}</span>
              </div>
            ))}
          </div>
        </Khoi>

        <Khoi
          ten="Tổng hợp tình hình đào tạo theo Khoa"
          moTa="Quy mô sinh viên, tốt nghiệp và cảnh báo học vụ"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('LOP_HP')}>Quản lý lớp →</button> : undefined}
        >
          {theoKhoaLoc.length ? (
            <div className="cuon">
              <table className="tq-bang">
                <thead>
                  <tr>
                    <th>Khoa / Viện</th>
                    <th>Tổng SV</th>
                    <th>Đang học</th>
                    <th>Cảnh báo</th>
                    <th>Trạng thái</th>
                  </tr>
                </thead>
                <tbody>
                  {theoKhoaLoc.map(k => {
                    const tyLeCb = k.dang_hoc ? (100 * k.canh_bao) / k.dang_hoc : 0
                    const onDinh = tyLeCb < 10
                    return (
                      <tr key={k.ten}>
                        <td><strong>{k.ten}</strong></td>
                        <td>{so(k.tong_sv)}</td>
                        <td>{so(k.dang_hoc)}</td>
                        <td className="tq-ty-le-do">{so(k.canh_bao)} SV</td>
                        <td>
                          <span
                            className="pdt-trang-thai-pill"
                            style={onDinh
                              ? { background: '#dcfce7', color: '#15803d' }
                              : { background: '#fef3c7', color: '#b45309' }}
                          >
                            {onDinh ? 'Ổn định' : 'Theo dõi'}
                          </span>
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          ) : <p className="tq-trong">Chưa có dữ liệu theo khoa.</p>}
        </Khoi>
      </div>

      <Khoi
        ten="Đề xuất & yêu cầu chờ phê duyệt"
        moTa="Xử lý các học phần và bảng điểm đang chờ phê duyệt"
        phu={
          <div className="pdt-de-xuat-loc">
            <button
              type="button"
              className={boLocYc === 'ALL' ? 'pdt-loc-nut dang-chon' : 'pdt-loc-nut'}
              onClick={() => setBoLocYc('ALL')}
            >
              Tất cả ({yeuCauCho.length})
            </button>
            <button
              type="button"
              className={boLocYc === 'HOC_PHAN' ? 'pdt-loc-nut dang-chon' : 'pdt-loc-nut'}
              onClick={() => setBoLocYc('HOC_PHAN')}
            >
              Học phần ({yeuCauCho.filter(y => y.loai === 'HOC_PHAN').length})
            </button>
            <button
              type="button"
              className={boLocYc === 'DIEM' ? 'pdt-loc-nut dang-chon' : 'pdt-loc-nut'}
              onClick={() => setBoLocYc('DIEM')}
            >
              Bảng điểm ({yeuCauCho.filter(y => y.loai === 'DIEM').length})
            </button>
          </div>
        }
      >
        {yeuCauHienThi.length ? (
          <div className="cuon">
            <table className="tq-bang">
              <thead>
                <tr>
                  <th>Mã YC</th>
                  <th>Đơn vị / Lớp</th>
                  <th>Nội dung đề xuất</th>
                  <th>Trạng thái</th>
                  <th>Thao tác</th>
                </tr>
              </thead>
              <tbody>
                {yeuCauHienThi.map(y => (
                  <tr key={`${y.loai}-${y.ma}`}>
                    <td><strong>{y.ma}</strong></td>
                    <td>{y.donVi}</td>
                    <td>{y.noiDung}</td>
                    <td>
                      <span className="pdt-trang-thai-pill" style={{ background: '#fef3c7', color: '#b45309' }}>
                        {y.trangThai}
                      </span>
                    </td>
                    <td>
                      <button
                        type="button"
                        className="pdt-nut-duyet"
                        onClick={() => moMuc?.(y.muc)}
                      >
                        Phê duyệt
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <p className="tq-trong">
            <CheckCircleIcon size={15} /> Hiện không có đề xuất hay bảng điểm nào đang chờ phê duyệt.
          </p>
        )}
      </Khoi>
    </>
  )
}

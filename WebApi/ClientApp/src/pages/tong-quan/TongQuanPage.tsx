import { useEffect, useState, type ReactNode } from 'react'
import Chart from 'echarts-for-react'
import {
  AlertIcon,
  CalendarIcon,
  CheckCircleIcon,
  GraphIcon,
  HomeIcon,
  MortarBoardIcon,
  OrganizationIcon,
  PeopleIcon,
  ShieldCheckIcon,
} from '@primer/octicons-react'
import { tongQuanApi, type TongQuan } from '../../api/tongQuanApi'
import { ChonMuc } from './ChonMuc'
import TongQuanPhongDaoTao from './TongQuanPhongDaoTao'
import TongQuanSinhVien from './TongQuanSinhVien'
import './TongQuanPage.css'

const NHAN: Record<string, string> = {
  DANG_NHAP: 'Đăng nhập',
  DANG_NHAP_SAI: 'Đăng nhập sai mật khẩu',
  DANG_KY_LOP: 'Đăng ký lớp học phần',
  HUY_LOP: 'Hủy lớp học phần',
  NHAP_DIEM: 'Nhập điểm',
  CAU_HINH_DIEM: 'Đổi trọng số điểm',
  GUI_DUYET_DIEM: 'Gửi duyệt điểm',
  DUYET_DIEM: 'Phê duyệt điểm',
  TRA_LAI_DIEM: 'Trả lại điểm',
  LUU_TAI_KHOAN: 'Lưu tài khoản',
  PHAN_QUYEN: 'Đổi phân quyền',
  TAO_VAI_TRO: 'Tạo vai trò',
  TAO_DON_VI: 'Tạo đơn vị',
  GAN_DON_VI: 'Gán đơn vị',
  LUU_DAO_TAO: 'Lưu ngành/học phần/lớp',
  DUYET_HOC_PHAN: 'Duyệt học phần',
  LUU_DOT_DK: 'Lưu đợt đăng ký',
  LUU_PHONG: 'Lưu phòng học',
  LUU_LICH: 'Xếp lịch học',
  XOA_LICH: 'Xóa buổi học',
  LUU_LOP_HC: 'Lưu lớp hành chính',
  LUU_SINH_VIEN: 'Lưu hồ sơ sinh viên',
}

function truoc(t: string) {
  const phut = Math.max(0, Math.round((Date.now() - new Date(t).getTime()) / 60000))
  return phut < 60 ? `${phut} phút trước` : phut < 1440 ? `${Math.floor(phut / 60)} giờ trước` : `${Math.floor(phut / 1440)} ngày trước`
}

const so = (n: number) => n.toLocaleString('vi-VN')

const Trong = () => <p className="tq-trong">Chưa có dữ liệu cho học kỳ này.</p>

function Khoi({
  ten,
  icon,
  phu,
  children,
}: {
  ten: string
  icon?: ReactNode
  phu?: ReactNode
  children: ReactNode
}) {
  return (
    <section className="khoi">
      <div className="tq-khoi-dau">
        <h2 className="tq-khoi-tieu-de">{icon}{ten}</h2>
        {phu}
      </div>
      {children}
    </section>
  )
}

function mauHoatDong(hanhDong: string) {
  if (hanhDong.includes('SAI') || hanhDong.includes('TRA_LAI') || hanhDong.includes('XOA') || hanhDong.includes('HUY')) {
    return { bg: '#fef3c7', color: '#d97706' }
  }
  if (hanhDong.includes('DUYET') || hanhDong.includes('DANG_KY')) {
    return { bg: '#dcfce7', color: '#15803d' }
  }
  return { bg: '#dbeafe', color: '#1d4ed8' }
}

export default function TongQuanPage({
  vaiTro = [],
  hoTen = '',
  moMuc,
}: {
  vaiTro?: string[]
  hoTen?: string
  moMuc?: (ma: string) => void
}) {
  const [d, setD] = useState<TongQuan>()
  const [hocKy, setHocKy] = useState<string>()
  const [loi, setLoi] = useState('')

  const laSinhVien = vaiTro.includes('SINH_VIEN') && !vaiTro.includes('QUAN_TRI') && !vaiTro.includes('PHONG_DAO_TAO')

  useEffect(() => {
    if (laSinhVien) return
    tongQuanApi.lay(hocKy).then(
      k => { setLoi(''); setD(k) },
      (e: Error) => setLoi(e.message),
    )
  }, [hocKy, laSinhVien])

  if (laSinhVien) {
    return <TongQuanSinhVien hoTen={hoTen} hocKy={null} moMuc={moMuc} />
  }
  if (loi) return <p role="alert">{loi}</p>
  if (!d) return <p>Đang tải...</p>

  if (vaiTro.includes('PHONG_DAO_TAO') && !vaiTro.includes('QUAN_TRI')) {
    return <TongQuanPhongDaoTao d={d} hocKy={hocKy} onDoiHocKy={setHocKy} moMuc={moMuc} />
  }

  const kq = d.ket_qua
  const tongKq = kq ? kq.dat + kq.khong_dat : 0
  const tyLeDat = tongKq ? Math.round((1000 * kq!.dat) / tongKq) / 10 : 0
  const tyLeKhongDat = tongKq ? Math.round((1000 - tyLeDat * 10)) / 10 : 0
  const dangKy = d.dang_ky_theo_khoa_hoc ?? []
  const xuHuong = d.xu_huong ?? []
  const pctCanhBao = d.so_sv_xet ? Math.round((1000 * d.canh_bao) / d.so_sv_xet) / 10 : 0
  const pctDangHoc = d.tong_sv ? Math.round((1000 * d.dang_hoc) / d.tong_sv) / 10 : 0

  const kpis = [
    {
      ten: 'Tổng số sinh viên',
      giaTri: so(d.tong_sv),
      badge: 'Toàn trường',
      badgeBg: '#eff6ff',
      badgeColor: '#1d4ed8',
      phu: 'Tổng quy mô sinh viên hệ thống',
      icon: <PeopleIcon size={16} />,
      iconBg: '#e8f0fe',
      iconColor: '#1d4ed8',
    },
    {
      ten: 'Đang học',
      giaTri: so(d.dang_hoc),
      badge: `${pctDangHoc}%`,
      badgeBg: '#ecfdf5',
      badgeColor: '#15803d',
      phu: `Chiếm ${pctDangHoc}% quy mô`,
      icon: <MortarBoardIcon size={16} />,
      iconBg: '#dcfce7',
      iconColor: '#15803d',
    },
    {
      ten: 'Cảnh báo học vụ',
      giaTri: so(d.canh_bao),
      badge: `${pctCanhBao}%`,
      badgeBg: '#fffbeb',
      badgeColor: '#b45309',
      phu: `${pctCanhBao}% trên ${so(d.so_sv_xet)} SV được xét`,
      icon: <AlertIcon size={16} />,
      iconBg: '#fef3c7',
      iconColor: '#d97706',
    },
    {
      ten: 'Tốt nghiệp đúng hạn',
      giaTri: d.ty_le_dung_han != null ? `${d.ty_le_dung_han}%` : 'Chưa có',
      badge: `${so(d.da_tot_nghiep)} SV`,
      badgeBg: '#f5f3ff',
      badgeColor: '#6d28d9',
      phu: `${so(d.da_tot_nghiep)} sinh viên đã tốt nghiệp`,
      icon: <ShieldCheckIcon size={16} />,
      iconBg: '#ede9fe',
      iconColor: '#6d28d9',
    },
  ]

  return (
    <>
      <header className="tq-tieu-de">
        <div className="tq-tieu-de-trai">
          <div className="tq-tieu-de-icon" aria-hidden="true">
            <HomeIcon size={18} />
          </div>
          <div>
            <h1>Tổng quan hệ thống</h1>
            <p>Dashboard tổng hợp tình hình đào tạo của nhà trường</p>
          </div>
        </div>
        <ChonMuc
          ariaLabel="Học kỳ"
          icon={<CalendarIcon size={14} />}
          giaTri={d.hoc_ky ?? ''}
          danhSach={(d.danh_sach_hoc_ky ?? []).map(k => ({ giaTri: k.hoc_ky, nhan: `Học kỳ: ${k.hoc_ky}` }))}
          onChange={setHocKy}
        />
      </header>

      <div className="tq-kpi-luoi">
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
              <span className="tq-kpi-badge" style={{ background: k.badgeBg, color: k.badgeColor }}>
                {k.badge}
              </span>
            </div>
            <span className="tq-kpi-phu">{k.phu}</span>
          </div>
        ))}
      </div>

      <div className="tq-hang-giua">
        <Khoi
          ten="Tình hình đăng ký tín chỉ"
          phu={<span className="tq-the-nho">Học kỳ hiện tại</span>}
        >
          {dangKy.length ? (
            <Chart
              style={{ height: 250 }}
              option={{
                color: ['#1d4ed8', '#bfdbfe'],
                legend: { top: 0, itemWidth: 10, itemHeight: 10, icon: 'circle', textStyle: { color: '#475569', fontSize: 12 } },
                tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
                grid: { left: 40, right: 12, top: 38, bottom: 26 },
                xAxis: { type: 'category', data: dangKy.map(k => `Khóa ${k.khoa_hoc}`), axisLine: { lineStyle: { color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11 } },
                yAxis: { splitLine: { lineStyle: { type: 'dashed', color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11 } },
                series: [
                  { name: 'Đã đăng ký', type: 'bar', barMaxWidth: 20, itemStyle: { borderRadius: [4, 4, 0, 0] }, data: dangKy.map(k => k.da_dang_ky) },
                  { name: 'Chưa đăng ký', type: 'bar', barMaxWidth: 20, itemStyle: { borderRadius: [4, 4, 0, 0] }, data: dangKy.map(k => k.chua_dang_ky) },
                ],
              }}
            />
          ) : <Trong />}
        </Khoi>

        <Khoi
          ten="Tỷ lệ kết quả học tập"
          phu={<span className="tq-the-nho">Toàn trường</span>}
        >
          {kq && tongKq ? (
            <Chart
              style={{ height: 250 }}
              option={{
                color: ['#158063', '#e59a2e'],
                legend: { top: 0, itemWidth: 10, itemHeight: 10, icon: 'circle', textStyle: { color: '#475569', fontSize: 12 } },
                tooltip: { trigger: 'item' },
                title: {
                  text: `${tyLeDat}%`,
                  subtext: 'Đạt',
                  left: 'center',
                  top: '44%',
                  textStyle: { fontSize: 22, fontWeight: 700, color: '#0f172a' },
                  subtextStyle: { fontSize: 12, color: '#64748b' },
                },
                series: [{
                  type: 'pie',
                  radius: ['52%', '74%'],
                  center: ['50%', '56%'],
                  label: { show: false },
                  data: [
                    { name: `Đạt (${tyLeDat}%)`, value: kq.dat },
                    { name: `Không đạt (${tyLeKhongDat}%)`, value: kq.khong_dat },
                  ],
                }],
              }}
            />
          ) : <Trong />}
        </Khoi>

        <Khoi
          ten="Hoạt động gần đây"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('NHAT_KY')}>Xem tất cả →</button> : undefined}
        >
          {d.hoat_dong?.length ? (
            <div className="tq-hoat-dong-ds">
              {d.hoat_dong.slice(0, 5).map((h, i) => {
                const mau = mauHoatDong(h.hanh_dong)
                return (
                  <div key={i} className="tq-hoat-dong-muc">
                    <span className="tq-hd-icon" style={{ background: mau.bg, color: mau.color }}>
                      <CheckCircleIcon size={14} />
                    </span>
                    <div className="tq-hd-noi-dung">
                      <strong>{NHAN[h.hanh_dong] ?? h.hanh_dong}</strong>
                      <span>{h.ten_dang_nhap ?? 'Hệ thống'}</span>
                      <small>{truoc(h.created_time)}</small>
                    </div>
                  </div>
                )
              })}
            </div>
          ) : (
            <p className="tq-trong">Không có hoạt động hoặc bạn không có quyền xem nhật ký.</p>
          )}
        </Khoi>
      </div>

      <div className="tq-hang-hai">
        <Khoi
          ten="Thống kê theo đơn vị đào tạo"
          phu={<span className="tq-the-nho">Toàn trường</span>}
        >
          {d.theo_khoa?.length ? (
            <div className="cuon">
              <table className="tq-bang">
                <thead>
                  <tr>
                    <th>Đơn vị</th>
                    <th>Tổng SV</th>
                    <th>Đang học</th>
                    <th>Đã tốt nghiệp</th>
                    <th>Cảnh báo học vụ</th>
                  </tr>
                </thead>
                <tbody>
                  {d.theo_khoa.map(k => (
                    <tr key={k.ten}>
                      <td>
                        <span className="tq-don-vi-o">
                          <OrganizationIcon size={14} className="tq-don-vi-icon" />
                          {k.ten}
                        </span>
                      </td>
                      <td>{so(k.tong_sv)}</td>
                      <td>{so(k.dang_hoc)}</td>
                      <td className="tq-ty-le-xanh">{so(k.da_tot_nghiep)}</td>
                      <td>{so(k.canh_bao)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : <Trong />}
        </Khoi>

        <Khoi
          ten="Xu hướng chất lượng đào tạo"
          phu={<span className="tq-the-nho">6 học kỳ gần nhất</span>}
        >
          {xuHuong.length ? (
            <Chart
              style={{ height: 240 }}
              option={{
                color: ['#2563eb', '#7c3aed'],
                legend: { top: 0, itemWidth: 10, itemHeight: 10, icon: 'circle', textStyle: { color: '#475569', fontSize: 12 } },
                tooltip: { trigger: 'axis' },
                grid: { left: 42, right: 16, top: 38, bottom: 26 },
                xAxis: { type: 'category', data: xuHuong.map(k => k.hoc_ky), axisLine: { lineStyle: { color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11 } },
                yAxis: { min: 0, max: 100, splitLine: { lineStyle: { type: 'dashed', color: '#e2e8f0' } }, axisLabel: { color: '#64748b', fontSize: 11, formatter: '{value}%' } },
                series: [
                  { name: 'Tỷ lệ đạt (%)', type: 'line', symbol: 'circle', symbolSize: 6, data: xuHuong.map(k => k.ty_le_dat) },
                  { name: 'Tỷ lệ cảnh báo (%)', type: 'line', symbol: 'circle', symbolSize: 6, data: xuHuong.map(k => k.ty_le_canh_bao) },
                ],
              }}
            />
          ) : <Trong />}
        </Khoi>
      </div>

      <div className="tq-hang-cuoi">
        <Khoi
          ten="Cảnh báo học vụ"
          icon={<GraphIcon size={15} />}
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('CANH_BAO')}>Xem chi tiết →</button> : undefined}
        >
          <div className="tq-canh-bao-hop">
            <span className="tq-cb-icon"><AlertIcon size={16} /></span>
            <div className="tq-cb-chu">
              <strong>
                {so(d.canh_bao)} / {so(d.so_sv_xet)} sinh viên ({pctCanhBao}%) đang bị cảnh báo học vụ ở học kỳ {d.hoc_ky ?? ''}.
              </strong>
              <p>
                Danh sách chi tiết và lý do cảnh báo được tổng hợp tại mục Cảnh báo học vụ.
              </p>
            </div>
          </div>
          <div className="tq-cb-chan">
            <span>Nguồn: Dữ liệu học vụ thực tế</span>
            <span>Học kỳ {d.hoc_ky ?? 'hiện tại'}</span>
          </div>
        </Khoi>

        <Khoi
          ten="Thống kê học phần có tỷ lệ trượt cao"
          phu={moMuc ? <button type="button" className="tq-link" onClick={() => moMuc('KET_QUA')}>Xem tất cả →</button> : undefined}
        >
          {d.hoc_phan_truot?.length ? (
            <div className="cuon">
              <table className="tq-bang">
                <thead>
                  <tr>
                    <th>Học phần</th>
                    <th>Tỷ lệ trượt</th>
                    <th>Số SV trượt</th>
                    <th>Đơn vị phụ trách</th>
                  </tr>
                </thead>
                <tbody>
                  {d.hoc_phan_truot.map(h => (
                    <tr key={h.ten}>
                      <td><strong>{h.ten}</strong></td>
                      <td className="tq-ty-le-do">{h.ty_le_truot}%</td>
                      <td>{so(h.so_truot)}</td>
                      <td>{h.don_vi}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : <Trong />}
        </Khoi>
      </div>
    </>
  )
}

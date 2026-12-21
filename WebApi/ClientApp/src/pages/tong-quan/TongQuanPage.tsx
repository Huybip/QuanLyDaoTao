import { useEffect, useState, type ReactNode } from 'react'
import Chart from 'echarts-for-react'
import { tongQuanApi, type TongQuan } from '../../api/tongQuanApi'

const NHAN: Record<string, string> = {
  DANG_NHAP: 'Đăng nhập', DANG_NHAP_SAI: 'Đăng nhập sai mật khẩu', DANG_KY_LOP: 'Đăng ký lớp học phần', HUY_LOP: 'Hủy lớp học phần',
  NHAP_DIEM: 'Nhập điểm', CAU_HINH_DIEM: 'Đổi trọng số điểm', GUI_DUYET_DIEM: 'Gửi duyệt điểm', DUYET_DIEM: 'Phê duyệt điểm', TRA_LAI_DIEM: 'Trả lại điểm',
  LUU_TAI_KHOAN: 'Lưu tài khoản', PHAN_QUYEN: 'Đổi phân quyền', TAO_VAI_TRO: 'Tạo vai trò', TAO_DON_VI: 'Tạo đơn vị', GAN_DON_VI: 'Gán đơn vị',
  LUU_DAO_TAO: 'Lưu ngành/học phần/lớp', DUYET_HOC_PHAN: 'Duyệt học phần', LUU_DOT_DK: 'Lưu đợt đăng ký', LUU_PHONG: 'Lưu phòng học',
  LUU_LICH: 'Xếp lịch học', XOA_LICH: 'Xóa buổi học', LUU_LOP_HC: 'Lưu lớp hành chính', LUU_SINH_VIEN: 'Lưu hồ sơ sinh viên',
}

function truoc(t: string) {
  const phut = Math.max(0, Math.round((Date.now() - new Date(t).getTime()) / 60000))
  return phut < 60 ? `${phut} phút trước` : phut < 1440 ? `${Math.floor(phut / 60)} giờ trước` : `${Math.floor(phut / 1440)} ngày trước`
}

const Khoi = ({ ten, children }: { ten: string; children: ReactNode }) => <section className="khoi"><h2>{ten}</h2>{children}</section>
const Trong = () => <p>Chưa có dữ liệu cho học kỳ này.</p>
const Bang = ({ cot, dong }: { cot: string[]; dong: (string | number)[][] }) => <div className="cuon"><table>
  <thead><tr>{cot.map(c => <th key={c}>{c}</th>)}</tr></thead>
  <tbody>{dong.map(d => <tr key={d[0]}>{d.map((o, i) => <td key={i}>{o}</td>)}</tr>)}</tbody>
</table></div>
const truc = (data: string[]) => ({ type: 'category', data })
const so = (n: number) => n.toLocaleString('vi-VN')

export default function TongQuanPage() {
  const [d, setD] = useState<TongQuan>()
  const [hocKy, setHocKy] = useState<string>()
  const [loi, setLoi] = useState('')
  useEffect(() => { tongQuanApi.lay(hocKy).then(k => { setLoi(''); setD(k) }, (e: Error) => setLoi(e.message)) }, [hocKy])
  if (loi) return <p role="alert">{loi}</p>
  if (!d) return <p>Đang tải...</p>

  const kq = d.ket_qua
  const tongKq = kq ? kq.dat + kq.khong_dat : 0
  const dangKy = d.dang_ky_theo_khoa_hoc ?? []
  const xuHuong = d.xu_huong ?? []
  const pct = d.so_sv_xet ? Math.round((1000 * d.canh_bao) / d.so_sv_xet) / 10 : 0
  const the: [string, string, string][] = [
    ['Tổng số sinh viên', so(d.tong_sv), '#2f6bdd'], ['Đang học', so(d.dang_hoc), '#1f9d6b'],
    ['Cảnh báo học vụ', so(d.canh_bao), '#d98a1f'],
    ['Tốt nghiệp đúng hạn', d.ty_le_dung_han != null ? `${d.ty_le_dung_han}%` : 'Chưa có', '#7450cf'],
  ]

  return <>
    <header className="tieu-de">
      <div><h1>Tổng quan hệ thống</h1><p>Dashboard tổng hợp tình hình đào tạo của nhà trường</p></div>
      <select aria-label="Học kỳ" value={d.hoc_ky ?? ''} onChange={e => setHocKy(e.target.value)}>
        {(d.danh_sach_hoc_ky ?? []).map(k => <option key={k.hoc_ky} value={k.hoc_ky}>Học kỳ: {k.hoc_ky}</option>)}
      </select>
    </header>
    <div className="the">{the.map(([ten, n, mau]) =>
      <div key={ten} style={{ borderColor: mau, background: `${mau}14` }}>{ten}<b>{n}</b>{ten === 'Tốt nghiệp đúng hạn' && <small>{so(d.da_tot_nghiep)} sinh viên đã tốt nghiệp</small>}</div>)}
    </div>
    <div className="luoi">
      <div className="trai">
        <Khoi ten="Tình hình đăng ký tín chỉ theo khóa">{dangKy.length ? <Chart option={{
          color: ['#2f6bdd', '#b9d3fb'], legend: {}, tooltip: {}, grid: { left: 40, right: 8, bottom: 24 },
          xAxis: truc(dangKy.map(k => `Khóa ${k.khoa_hoc}`)), yAxis: {},
          series: [{ name: 'Đã đăng ký', type: 'bar', data: dangKy.map(k => k.da_dang_ky) }, { name: 'Chưa đăng ký', type: 'bar', data: dangKy.map(k => k.chua_dang_ky) }],
        }} /> : <Trong />}</Khoi>
        <Khoi ten="Tỷ lệ kết quả học tập">{kq && tongKq ? <Chart option={{
          color: ['#2fae8c', '#eda95a'], legend: {}, tooltip: {}, title: { text: `${Math.round((1000 * kq.dat) / tongKq) / 10}%\nĐạt`, left: 'center', top: 'middle' },
          series: [{ type: 'pie', radius: ['50%', '72%'], label: { show: false }, data: [{ name: 'Đạt', value: kq.dat }, { name: 'Không đạt', value: kq.khong_dat }] }],
        }} /> : <Trong />}</Khoi>
        <Khoi ten="Thống kê theo khoa">{d.theo_khoa?.length
          ? <Bang cot={['Khoa', 'Tổng SV', 'Đang học', 'Đã tốt nghiệp', 'Cảnh báo học vụ']} dong={d.theo_khoa.map(k => [k.ten, k.tong_sv, k.dang_hoc, k.da_tot_nghiep, k.canh_bao])} /> : <Trong />}</Khoi>
        <Khoi ten="Xu hướng chất lượng đào tạo">{xuHuong.length ? <Chart option={{
          color: ['#5b8def', '#d98a1f'], legend: {}, tooltip: { trigger: 'axis' }, grid: { left: 40, right: 16, bottom: 24 },
          xAxis: truc(xuHuong.map(k => k.hoc_ky)), yAxis: { min: 0, max: 100 },
          series: [{ name: 'Tỷ lệ đạt (%)', type: 'line', data: xuHuong.map(k => k.ty_le_dat) }, { name: 'Tỷ lệ sinh viên bị cảnh báo (%)', type: 'line', data: xuHuong.map(k => k.ty_le_canh_bao) }],
        }} /> : <Trong />}</Khoi>
      </div>
      <Khoi ten="Hoạt động gần đây">{d.hoat_dong?.length
        ? d.hoat_dong.map((h, i) => <p key={i}><strong>{NHAN[h.hanh_dong] ?? h.hanh_dong}</strong><br />{h.ten_dang_nhap ?? 'Hệ thống'}<br /><small>{truoc(h.created_time)}</small></p>)
        : <p>Không có hoạt động hoặc bạn không có quyền xem nhật ký.</p>}</Khoi>
    </div>
    <div className="trai duoi">
      <Khoi ten="Cảnh báo học vụ"><p className="du-bao"><strong>{so(d.canh_bao)} / {so(d.so_sv_xet)} sinh viên ({pct}%) đang bị cảnh báo học vụ ở học kỳ {d.hoc_ky ?? ''}.</strong><br />
        Danh sách chi tiết và lý do ở mục Cảnh báo học vụ. Chưa có dự báo bằng AI.</p></Khoi>
      <Khoi ten="Học phần có tỷ lệ trượt cao">{d.hoc_phan_truot?.length
        ? <Bang cot={['Học phần', 'Tỷ lệ trượt', 'Số SV trượt', 'Đơn vị phụ trách']} dong={d.hoc_phan_truot.map(h => [h.ten, `${h.ty_le_truot}%`, h.so_truot, h.don_vi])} /> : <Trong />}</Khoi>
    </div>
  </>
}

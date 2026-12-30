import { useEffect, useState, type FormEvent } from 'react'
import { khaoThiApi as api, type LichThi, type ThiSinh } from '../../api/khaoThiApi'
import type { LuaChon } from '../../api/daoTaoApi'

const ngay = (s: string) => new Date(s).toLocaleDateString('vi-VN')

export default function KhaoThiPage({ quanLy }: { quanLy: boolean }) {
  const [ds, setDs] = useState<LichThi[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [sua, setSua] = useState<Partial<LichThi> | null>(null)
  const [xep, setXep] = useState<LichThi | null>(null)
  const [chonPhong, setChonPhong] = useState<number[]>([])
  const [thiSinh, setThiSinh] = useState<{ lich: LichThi; ds: ThiSinh[] } | null>(null)
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => Promise.all([api.lich().then(setDs), quanLy ? api.luaChon().then(setLc) : 0]).catch(baoLoi)
  useEffect(() => { void tai() }, [])
  const xong = async (thongDiep: string) => {
    setLoi('')
    setSua(null)
    setXep(null)
    await tai()
    setTin(thongDiep)
  }
  const nhom = (n: string) => lc.filter(x => x.nhom === n)

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luu({ id: sua?.id ?? 0, lop_id: Number(f.get('lop') ?? sua?.lop_id), ngay_thi: String(f.get('ngay')), ca_thi: Number(f.get('ca')), hinh_thuc: String(f.get('hinh_thuc')) })
      .then(() => xong(sua?.id ? 'Cập nhật lịch thi thành công.' : 'Tạo lịch thi thành công.'), baoLoi)
  }

  return <>
    <h1>Khảo thí</h1>
    <p>{quanLy ? 'Mỗi lớp học phần có một lịch thi. Xếp phòng sẽ chia thí sinh vào các phòng đã chọn và đánh số báo danh. Chỉ lịch đã công bố mới hiện cho sinh viên và giảng viên.' : 'Lịch thi đã được công bố.'}</p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {quanLy && <p><button onClick={() => setSua({})}>Thêm lịch thi</button></p>}
    {sua && <form key={sua.id ?? 0} className="khoi bieu-mau" onSubmit={luu}>
      {!sua.id && <label>Lớp học phần (chưa có lịch thi)<select name="lop" required><option value="">Chọn</option>{nhom('LOP').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>}
      <label>Ngày thi<input name="ngay" type="date" required defaultValue={sua.ngay_thi?.slice(0, 10)} /></label>
      <label>Ca thi<select name="ca" defaultValue={sua.ca_thi ?? 1}>{nhom('CA').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}</select></label>
      <label>Hình thức<input name="hinh_thuc" required maxLength={50} placeholder="Tự luận, trắc nghiệm..." defaultValue={sua.hinh_thuc} /></label>
      <p><button>Lưu</button> <button type="button" onClick={() => setSua(null)}>Hủy</button></p>
    </form>}
    {xep && <div className="khoi bieu-mau">
      <h2>Xếp phòng thi: {xep.ma_lop}, {xep.si_so} thí sinh</h2>
      <fieldset><legend>Chọn phòng (không được trùng lịch thi khác cùng ngày, ca)</legend>
        {nhom('PHONG').map(x => <label key={x.id} className="chon-o"><input type="checkbox" checked={chonPhong.includes(x.id)}
          onChange={e => setChonPhong(e.target.checked ? [...chonPhong, x.id] : chonPhong.filter(i => i !== x.id))} />{x.ten}</label>)}</fieldset>
      <p><button disabled={!chonPhong.length} onClick={() => api.xepPhong(xep.id, chonPhong).then(() => xong('Xếp phòng thi thành công.'), baoLoi)}>Xếp phòng</button> <button onClick={() => setXep(null)}>Hủy</button></p>
    </div>}
    {thiSinh && <div className="khoi cuon"><h2>Thí sinh lớp {thiSinh.lich.ma_lop}</h2><p><button onClick={() => setThiSinh(null)}>Đóng</button></p>
      <table><thead><tr><th>SBD</th><th>Mã SV</th><th>Họ tên</th><th>Phòng</th></tr></thead>
        <tbody>{thiSinh.ds.map(t => <tr key={t.so_bao_danh}><td>{t.so_bao_danh}</td><td>{t.ma_sv}</td><td>{t.ho_ten}</td><td>{t.phong}</td></tr>)}
          {!thiSinh.ds.length && <tr><td colSpan={4}>Chưa xếp phòng.</td></tr>}</tbody></table></div>}
    <div className="khoi cuon"><table>
      <thead><tr><th>Học kỳ</th><th>Lớp</th><th>Học phần</th><th>Ngày</th><th>Giờ</th><th>Hình thức</th><th>Phòng</th><th>SBD của tôi</th>{quanLy && <><th>Xếp chỗ</th><th>Trạng thái</th></>}<th /></tr></thead>
      <tbody>{ds.map(d => <tr key={d.id}><td>{d.hoc_ky}</td><td>{d.ma_lop}</td><td>{d.ten}</td><td>{ngay(d.ngay_thi)}</td><td>{d.gio_bat_dau} ({d.thoi_luong_phut} phút)</td><td>{d.hinh_thuc}</td>
        <td>{d.phong_cua_toi ?? d.phong ?? ''}</td><td>{d.so_bao_danh ?? ''}</td>
        {quanLy && <><td>{d.so_xep}/{d.si_so}</td><td>{d.trang_thai === 'CONG_BO' ? 'Đã công bố' : 'Nháp'}</td></>}
        <td>
          <button onClick={() => api.thiSinh(d.id).then(x => setThiSinh({ lich: d, ds: x }), baoLoi)}>Thí sinh</button>
          {quanLy && d.trang_thai === 'NHAP' && <>
            <button onClick={() => setSua(d)}>Sửa</button>
            <button onClick={() => { setXep(d); setChonPhong([]) }}>Xếp phòng</button>
            <button onClick={() => api.congBo(d.id).then(() => xong('Công bố lịch thi thành công.'), baoLoi)}>Công bố</button>
            <button onClick={() => confirm('Xóa lịch thi này?') && api.xoa(d.id).then(() => xong('Xóa lịch thi thành công.'), baoLoi)}>Xóa</button></>}
          {quanLy && d.trang_thai === 'CONG_BO' && <button onClick={() => api.huyCongBo(d.id).then(() => xong('Hủy công bố lịch thi thành công.'), baoLoi)}>Hủy công bố</button>}
        </td></tr>)}
        {!ds.length && <tr><td colSpan={11}>Chưa có lịch thi.</td></tr>}</tbody></table></div>
  </>
}

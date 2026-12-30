import { useCallback, useEffect, useState, type FormEvent } from 'react'
import { donViApi, type DonVi } from '../../api/donViApi'
import { taiKhoanApi, type TaiKhoan, type VaiTro } from '../../api/taiKhoanApi'

const MOI: TaiKhoan = { id: 0, ten_dang_nhap: '', ho_ten: '', bi_khoa: false, vai_tro: [] }
const thongBao = (e: unknown) => (e instanceof Error ? e.message : 'Có lỗi xảy ra.')

export default function TaiKhoanPage() {
  const [ds, setDs] = useState<TaiKhoan[]>([])
  const [tong, setTong] = useState(0)
  const [trang, setTrang] = useState(0)
  const [tuKhoa, setTuKhoa] = useState('')
  const [vaiTro, setVaiTro] = useState<VaiTro[]>([])
  const [sua, setSua] = useState<TaiKhoan | null>(null)
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')
  const [dangLuu, setDangLuu] = useState(false)
  const [donVi, setDonVi] = useState<DonVi[]>([])
  const baoLoi = (e: unknown) => { setTin(''); setLoi(thongBao(e)) }
  useEffect(() => { donViApi.danhSach().then(setDonVi, e => setLoi(thongBao(e))) }, [])
  const gan = (id: number, v: string) => {
    const [loai, ma] = v.split(':')
    donViApi.gan({ tai_khoan_id: id, khoa_id: loai === 'KHOA' ? Number(ma) : null, bo_mon_id: loai === 'BO_MON' ? Number(ma) : null })
      .then(async () => { setLoi(''); await tai(); setTin('Gán đơn vị cho tài khoản thành công.') }, baoLoi)
  }

  const tai = useCallback(() => taiKhoanApi.danhSach(tuKhoa, trang).then(
    k => { setDs(k.data); setTong(k.total_count) }, e => setLoi(thongBao(e))), [tuKhoa, trang])
  useEffect(() => { void tai() }, [tai])
  useEffect(() => { taiKhoanApi.vaiTro().then(setVaiTro, e => setLoi(thongBao(e))) }, [])

  const mo = (t: TaiKhoan | null) => { setSua(t); setTin(''); setLoi('') }
  const ten = (ma: string) => vaiTro.find(v => v.ma === ma)?.ten ?? ma

  async function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    setDangLuu(true)
    try {
      await taiKhoanApi.luu({
        id: sua!.id, ten_dang_nhap: sua!.id ? sua!.ten_dang_nhap : String(f.get('ten_dang_nhap')),
        ho_ten: String(f.get('ho_ten')), email: String(f.get('email') ?? '') || null, so_dien_thoai: String(f.get('sdt') ?? '') || null, mat_khau: String(f.get('mat_khau')) || undefined,
        vai_tro: f.getAll('vai_tro').map(String), bi_khoa: f.has('bi_khoa'),
      })
      const thongDiep = sua!.id ? 'Cập nhật tài khoản thành công.' : 'Tạo tài khoản thành công.'
      mo(null)
      await tai()
      setTin(thongDiep)
    } catch (err) { baoLoi(err) }
    setDangLuu(false)
  }

  return <>
    <h1>Quản lý người dùng</h1>
    <p className="cong-cu">
      <input aria-label="Tìm tài khoản" placeholder="Tìm theo tên đăng nhập, họ tên" value={tuKhoa} onChange={e => { setTuKhoa(e.target.value); setTrang(0) }} />
      <button onClick={() => mo(MOI)}>Thêm tài khoản</button>
    </p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}
    {sua && <form key={sua.id} className="khoi bieu-mau" onSubmit={luu}>
      <h2>{sua.id ? `Sửa: ${sua.ten_dang_nhap}` : 'Tài khoản mới'}</h2>
      {!sua.id && <label>Tên đăng nhập<input name="ten_dang_nhap" required maxLength={100} autoComplete="off" /></label>}
      <label>Họ tên<input name="ho_ten" required maxLength={200} defaultValue={sua.ho_ten} /></label>
      <label>Email (để nhận thông báo)<input name="email" type="email" maxLength={200} defaultValue={sua.email ?? ''} /></label>
      <label>Số điện thoại (để nhận SMS)<input name="sdt" inputMode="tel" pattern="\+?[0-9]{8,15}" maxLength={16} defaultValue={sua.so_dien_thoai ?? ''} /></label>
      <label>{sua.id ? 'Mật khẩu mới (bỏ trống nếu giữ nguyên)' : 'Mật khẩu (ít nhất 12 ký tự)'}
        <input name="mat_khau" type="password" autoComplete="new-password" required={!sua.id} minLength={12} maxLength={128} /></label>
      <fieldset><legend>Vai trò</legend>{vaiTro.map(v =>
        <label key={v.ma} className="chon-o"><input type="checkbox" name="vai_tro" value={v.ma} defaultChecked={sua.vai_tro.includes(v.ma)} />{v.ten}</label>)}
      </fieldset>
      <label className="chon-o"><input type="checkbox" name="bi_khoa" defaultChecked={sua.bi_khoa} />Khóa tài khoản</label>
      <p><button disabled={dangLuu}>Lưu</button> <button type="button" onClick={() => mo(null)}>Hủy</button></p>
    </form>}
    <div className="khoi cuon"><table>
      <thead><tr><th>Tên đăng nhập</th><th>Họ tên</th><th>Email</th><th>Vai trò</th><th>Đơn vị</th><th>Trạng thái</th><th /></tr></thead>
      <tbody>
        {ds.map(t => <tr key={t.id}><td>{t.ten_dang_nhap}</td><td>{t.ho_ten}</td><td>{t.email}</td><td>{t.vai_tro.map(ten).join(', ')}</td>
          <td><select aria-label={`Đơn vị của ${t.ten_dang_nhap}`} value={t.bo_mon_id ? `BO_MON:${t.bo_mon_id}` : t.khoa_id ? `KHOA:${t.khoa_id}` : ''} onChange={e => gan(t.id, e.target.value)}>
            <option value="">Chưa gán</option>
            {donVi.map(d => <option key={d.loai + d.id} value={`${d.loai}:${d.id}`}>{d.loai === 'BO_MON' ? '— ' : ''}{d.ten}</option>)}
          </select></td>
          <td>{t.bi_khoa ? 'Đã khóa' : 'Hoạt động'}</td><td><button onClick={() => mo(t)}>Sửa</button></td></tr>)}
        {!ds.length && <tr><td colSpan={7}>Không có tài khoản.</td></tr>}
      </tbody>
    </table></div>
    <p className="cong-cu">
      <button disabled={!trang} onClick={() => setTrang(trang - 1)}>Trước</button>
      <span>Trang {trang + 1}, tổng {tong} tài khoản</span>
      <button disabled={(trang + 1) * 20 >= tong} onClick={() => setTrang(trang + 1)}>Sau</button>
    </p>
  </>
}

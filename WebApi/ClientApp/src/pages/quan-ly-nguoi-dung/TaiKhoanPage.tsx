import { useCallback, useEffect, useState, type FormEvent } from 'react'
import { PlusIcon } from '@primer/octicons-react'
import { donViApi, type DonVi } from '../../api/donViApi'
import { taiKhoanApi, type TaiKhoan, type VaiTro } from '../../api/taiKhoanApi'
import { HopThoai, NutLuu } from '../tong-quan/HopThoai'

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

  const tai = useCallback(() => taiKhoanApi.danhSach(tuKhoa, trang).then(
    k => { setDs(k.data); setTong(k.total_count) }, e => setLoi(thongBao(e))), [tuKhoa, trang])
  useEffect(() => { void tai() }, [tai])
  useEffect(() => { taiKhoanApi.vaiTro().then(setVaiTro, e => setLoi(thongBao(e))) }, [])

  const gan = (id: number, v: string) => {
    const [loai, ma] = v.split(':')
    donViApi.gan({ tai_khoan_id: id, khoa_id: loai === 'KHOA' ? Number(ma) : null, bo_mon_id: loai === 'BO_MON' ? Number(ma) : null })
      .then(async () => { setLoi(''); await tai(); setTin('Gán đơn vị cho tài khoản thành công.') }, baoLoi)
  }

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

  const laSua = Boolean(sua?.id)

  return <>
    <div className="dt-dau">
      <div>
        <h1>Quản lý người dùng</h1>
        <p>Quản lý tài khoản đăng nhập, phân công đơn vị và vai trò trong hệ thống</p>
      </div>
      <div className="dt-cong-cu">
        <button type="button" className="dt-nut-chinh" onClick={() => mo(MOI)}>
          <PlusIcon size={14} /> Thêm tài khoản mới
        </button>
      </div>
    </div>

    <p className="cong-cu">
      <input aria-label="Tìm tài khoản" placeholder="Tìm theo tên đăng nhập, họ tên" value={tuKhoa} onChange={e => { setTuKhoa(e.target.value); setTrang(0) }} />
    </p>
    {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
    {loi && <p role="alert">{loi}</p>}

    <div className="khoi cuon"><table className="tq-bang">
      <thead><tr><th>Tên đăng nhập</th><th>Họ tên</th><th>Email</th><th>Vai trò</th><th>Đơn vị</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
      <tbody>
        {ds.map(t => <tr key={t.id}><td><strong>{t.ten_dang_nhap}</strong></td><td>{t.ho_ten}</td><td>{t.email ?? '—'}</td><td>{t.vai_tro.map(ten).join(', ')}</td>
          <td><select aria-label={`Đơn vị của ${t.ten_dang_nhap}`} value={t.bo_mon_id ? `BO_MON:${t.bo_mon_id}` : t.khoa_id ? `KHOA:${t.khoa_id}` : ''} onChange={e => gan(t.id, e.target.value)}>
            <option value="">Chưa gán</option>
            {donVi.map(d => <option key={d.loai + d.id} value={`${d.loai}:${d.id}`}>{d.loai === 'BO_MON' ? '— ' : ''}{d.ten}</option>)}
          </select></td>
          <td><span className={t.bi_khoa ? 'dt-tag-cam' : 'dt-tag-xanh'}>{t.bi_khoa ? 'Đã khóa' : 'Hoạt động'}</span></td>
          <td><button type="button" className="dt-nut-sua" onClick={() => mo(t)}>Sửa</button></td></tr>)}
        {!ds.length && <tr><td colSpan={7}>Không có tài khoản.</td></tr>}
      </tbody>
    </table></div>
    <p className="cong-cu">
      <button disabled={!trang} onClick={() => setTrang(trang - 1)}>Trước</button>
      <span>Trang {trang + 1}, tổng {tong} tài khoản</span>
      <button disabled={(trang + 1) * 20 >= tong} onClick={() => setTrang(trang + 1)}>Sau</button>
    </p>

    <HopThoai
      mo={sua !== null}
      loai={laSua ? 'sua' : 'them'}
      tieuDe={laSua ? 'Chỉnh sửa thông tin tài khoản' : 'Thêm mới tài khoản'}
      moTa={laSua ? 'Cập nhật họ tên, liên hệ, vai trò và trạng thái khóa' : 'Khai báo tài khoản mới vào hệ thống'}
      onDong={() => mo(null)}
    >
      {sua && (
        <form key={sua.id} onSubmit={luu}>
          <div className="ht-than">
            {laSua && (
              <div className="ht-tom-tat">
                <div className="ht-tom-tat-trai">
                  <span className="ht-ma-tag">{sua.ten_dang_nhap}</span>
                  <span className="ht-tom-tat-ten">{sua.ho_ten}</span>
                </div>
                <span className="ht-tom-tat-phu">{sua.bi_khoa ? 'Đã khóa' : 'Hoạt động'}</span>
              </div>
            )}

            <div className="ht-luoi-2">
              {!laSua && (
                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="tk-ten">Tên đăng nhập<span className="ht-bat-buoc">*</span></label>
                  <input id="tk-ten" name="ten_dang_nhap" className="ht-o-nhap" required maxLength={100} autoComplete="off" />
                </div>
              )}
              <div className={laSua ? 'ht-truong ht-truong-rong' : 'ht-truong'}>
                <label className="ht-nhan" htmlFor="tk-ho-ten">Họ tên<span className="ht-bat-buoc">*</span></label>
                <input id="tk-ho-ten" name="ho_ten" className="ht-o-nhap" required maxLength={200} defaultValue={sua.ho_ten} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="tk-email">Email (để nhận thông báo)</label>
                <input id="tk-email" name="email" type="email" className="ht-o-nhap" maxLength={200} defaultValue={sua.email ?? ''} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="tk-sdt">Số điện thoại (để nhận SMS)</label>
                <input id="tk-sdt" name="sdt" inputMode="tel" pattern="\+?[0-9]{8,15}" maxLength={16} className="ht-o-nhap" defaultValue={sua.so_dien_thoai ?? ''} />
              </div>
              <div className="ht-truong ht-truong-rong">
                <label className="ht-nhan" htmlFor="tk-mk">
                  {laSua ? 'Mật khẩu mới (bỏ trống nếu giữ nguyên)' : 'Mật khẩu (ít nhất 12 ký tự)'}
                  {!laSua && <span className="ht-bat-buoc">*</span>}
                </label>
                <input id="tk-mk" name="mat_khau" type="password" autoComplete="new-password" className="ht-o-nhap" required={!laSua} minLength={12} maxLength={128} />
              </div>
            </div>

            <fieldset style={{ border: '1px solid #e2e8f0', borderRadius: 8, padding: 10 }}>
              <legend className="ht-nhan">Vai trò</legend>
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(170px, 1fr))', gap: 6 }}>
                {vaiTro.map(v => (
                  <label key={v.ma} style={{ display: 'flex', gap: 6, alignItems: 'center', fontSize: 13 }}>
                    <input type="checkbox" name="vai_tro" value={v.ma} defaultChecked={sua.vai_tro.includes(v.ma)} />
                    {v.ten}
                  </label>
                ))}
              </div>
            </fieldset>

            <label style={{ display: 'inline-flex', gap: 8, alignItems: 'center', fontSize: 13, fontWeight: 600 }}>
              <input type="checkbox" name="bi_khoa" defaultChecked={sua.bi_khoa} />
              Khóa tài khoản
            </label>
          </div>
          <footer className="ht-chan">
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => mo(null)}>Hủy bỏ</button>
              <button type="submit" className="ht-nut-luu" disabled={dangLuu}>
                {dangLuu ? 'Đang lưu...' : laSua ? 'Lưu thay đổi' : 'Lưu tài khoản mới'}
              </button>
            </div>
          </footer>
        </form>
      )}
    </HopThoai>
  </>
}

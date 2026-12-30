import { useState, type FormEvent } from 'react'
import { EyeClosedIcon, EyeIcon } from '@primer/octicons-react'
import { authApi, type NguoiDung } from '../../api/authApi'
import { THUONG_HIEU } from '../../thuong-hieu'
import './DangNhapPage.css'

type VaiTroTab = 'SINH_VIEN' | 'CO_VAN' | 'PHONG_DT' | 'ADMIN'

const VAI_TRO_TABS: { ma: VaiTroTab; nhan: string; goiY: string }[] = [
  { ma: 'SINH_VIEN', nhan: 'Sinh viên', goiY: '23010184@essoft.edu.vn' },
  { ma: 'CO_VAN', nhan: 'Cố vấn', goiY: 'covan@essoft.edu.vn' },
  { ma: 'PHONG_DT', nhan: 'Phòng ĐT', goiY: 'daotao@essoft.edu.vn' },
  { ma: 'ADMIN', nhan: 'Admin', goiY: 'admin@essoft.edu.vn' },
]

const KHOA_GHI_NHO = 'essoft_ten_dang_nhap'

export default function DangNhapPage({ xong }: { xong: (n: NguoiDung) => void }) {
  const [vaiTro, setVaiTro] = useState<VaiTroTab>('SINH_VIEN')
  const [tenDangNhap, setTenDangNhap] = useState(() => localStorage.getItem(KHOA_GHI_NHO) ?? '')
  const [matKhau, setMatKhau] = useState('')
  const [hienMatKhau, setHienMatKhau] = useState(false)
  const [ghiNho, setGhiNho] = useState(() => Boolean(localStorage.getItem(KHOA_GHI_NHO)))
  const [loi, setLoi] = useState('')
  const [thongBao, setThongBao] = useState('')
  const [dangGui, setDangGui] = useState(false)

  const tabHienTai = VAI_TRO_TABS.find(t => t.ma === vaiTro) ?? VAI_TRO_TABS[0]

  async function gui(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    setDangGui(true)
    setLoi('')
    setThongBao('')
    try {
      const kq = await authApi.dangNhap(tenDangNhap.trim(), matKhau)
      if (ghiNho) localStorage.setItem(KHOA_GHI_NHO, tenDangNhap.trim())
      else localStorage.removeItem(KHOA_GHI_NHO)
      xong(kq)
    } catch (err) {
      setLoi(err instanceof Error ? err.message : 'Đăng nhập thất bại.')
      setDangGui(false)
    }
  }

  function xuLyQuenMatKhau() {
    setLoi('')
    setThongBao('Vui lòng liên hệ Phòng Đào tạo hoặc Quản trị viên để được hỗ trợ cấp lại mật khẩu.')
  }

  function xuLyDangNhapGoogle() {
    setLoi('')
    setThongBao('Đăng nhập bằng Google hiện chưa được kích hoạt. Vui lòng sử dụng tài khoản nhà trường.')
  }

  return (
    <div className="dn-trang">
      <div className="dn-trai">
        <img
          className="dn-anh"
          src="/dang-nhap-campus.png"
          alt="Khuôn viên trường đại học"
        />
      </div>

      <div className="dn-phai">
        <div className="dn-hop">
          <div className="dn-thuong-hieu">
            <div className="dn-logo" aria-hidden="true">
              <svg width="18" height="18" viewBox="0 0 18 18" fill="none">
                <path
                  d="M4 4h10v2.4H6.6v2.1h6v2.2h-6v2.3H14V15.4H4V4Z"
                  fill="currentColor"
                />
              </svg>
            </div>
            <div className="dn-thuong-hieu-chu">
              <span className="dn-ten">{THUONG_HIEU.ten.toUpperCase()}</span>
              <span className="dn-mo-ta">{THUONG_HIEU.moTa}</span>
            </div>
          </div>

          <h1 className="dn-tieu-de">Chào mừng quay trở lại</h1>
          <p className="dn-phu-de">Đăng nhập tài khoản nhà trường để tiếp tục.</p>

          <div className="dn-vai-tro" role="tablist" aria-label="Loại tài khoản">
            {VAI_TRO_TABS.map(t => (
              <button
                key={t.ma}
                type="button"
                role="tab"
                aria-selected={vaiTro === t.ma}
                className={vaiTro === t.ma ? 'dn-tab dang-chon' : 'dn-tab'}
                onClick={() => setVaiTro(t.ma)}
              >
                {t.nhan}
              </button>
            ))}
          </div>

          <form className="dn-bieu-mau" onSubmit={gui}>
            <div className="dn-truong">
              <label className="dn-nhan" htmlFor="dn-ten">
                Email / Mã đăng nhập<span className="dn-bat-buoc">*</span>
              </label>
              <input
                id="dn-ten"
                name="ten"
                className="dn-o-nhap"
                value={tenDangNhap}
                onChange={e => setTenDangNhap(e.target.value)}
                placeholder={tabHienTai.goiY}
                autoComplete="username"
                required
                maxLength={100}
              />
            </div>

            <div className="dn-truong">
              <div className="dn-nhan-hang">
                <label className="dn-nhan" htmlFor="dn-mk">
                  Mật khẩu<span className="dn-bat-buoc">*</span>
                </label>
                <button
                  type="button"
                  className="dn-quen-mk"
                  onClick={xuLyQuenMatKhau}
                >
                  Quên mật khẩu?
                </button>
              </div>
              <div className="dn-o-nhap-boc">
                <input
                  id="dn-mk"
                  name="mk"
                  className="dn-o-nhap dn-o-nhap-mk"
                  type={hienMatKhau ? 'text' : 'password'}
                  value={matKhau}
                  onChange={e => setMatKhau(e.target.value)}
                  placeholder="••••••••••••"
                  autoComplete="current-password"
                  required
                  maxLength={128}
                />
                <button
                  type="button"
                  className="dn-nut-mat"
                  aria-label={hienMatKhau ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'}
                  onClick={() => setHienMatKhau(v => !v)}
                >
                  {hienMatKhau ? <EyeClosedIcon size={16} /> : <EyeIcon size={16} />}
                </button>
              </div>
            </div>

            <label className="dn-ghi-nho">
              <input
                type="checkbox"
                checked={ghiNho}
                onChange={e => setGhiNho(e.target.checked)}
              />
              <span>Ghi nhớ phiên đăng nhập</span>
            </label>

            {loi && (
              <p className="dn-thong-bao dn-thong-bao-loi" role="alert">
                {loi}
              </p>
            )}
            {thongBao && (
              <p className="dn-thong-bao dn-thong-bao-tin" role="status">
                {thongBao}
              </p>
            )}

            <button className="dn-nut-chinh" type="submit" disabled={dangGui}>
              {dangGui ? 'Đang đăng nhập...' : 'Đăng nhập'}
            </button>
          </form>

          <div className="dn-ngan">Hoặc</div>

          <button
            type="button"
            className="dn-nut-google"
            onClick={xuLyDangNhapGoogle}
          >
            <svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true">
              <path
                fill="#EA4335"
                d="M12 5.04c1.64 0 3.11.56 4.27 1.67l3.2-3.2C17.53 1.71 14.96.6 12 .6 7.36.6 3.35 3.26 1.41 7.15l3.73 2.9C6.02 7.38 8.76 5.04 12 5.04Z"
              />
              <path
                fill="#4285F4"
                d="M23.49 12.27c0-.78-.07-1.53-.2-2.27H12v4.3h6.45a5.52 5.52 0 0 1-2.39 3.62l3.69 2.86c2.16-1.99 3.74-4.92 3.74-8.51Z"
              />
              <path
                fill="#FBBC05"
                d="M5.14 14.95a7.2 7.2 0 0 1 0-4.9L1.41 7.15a11.4 11.4 0 0 0 0 10.7l3.73-2.9Z"
              />
              <path
                fill="#34A853"
                d="M12 23.4c3.24 0 5.96-1.07 7.95-2.91l-3.69-2.86c-1.07.72-2.44 1.15-4.26 1.15-3.24 0-5.98-2.34-6.86-5.43l-3.73 2.9C3.35 20.14 7.36 23.4 12 23.4Z"
              />
            </svg>
            <span>Đăng nhập bằng Google</span>
          </button>

          <p className="dn-chan-hop">
            Tài khoản được cấp bởi Phòng Đào tạo nhà trường.
          </p>
        </div>
      </div>
    </div>
  )
}

import { useState, type FormEvent } from 'react'
import { authApi, type NguoiDung } from '../../api/authApi'
import { THUONG_HIEU } from '../../thuong-hieu'

export default function DangNhapPage({ xong }: { xong: (n: NguoiDung) => void }) {
  const [loi, setLoi] = useState('')
  const [dangGui, setDangGui] = useState(false)
  async function gui(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    setDangGui(true)
    setLoi('')
    try {
      xong(await authApi.dangNhap(String(f.get('ten')), String(f.get('mk'))))
    } catch (err) {
      setLoi(err instanceof Error ? err.message : 'Đăng nhập thất bại.')
      setDangGui(false)
    }
  }
  return <form className="dang-nhap khoi" onSubmit={gui}>
    <h1>{THUONG_HIEU.ten}</h1><p>{THUONG_HIEU.moTa}</p>
    <label>Tên đăng nhập<input name="ten" autoComplete="username" required maxLength={100} /></label>
    <label>Mật khẩu<input name="mk" type="password" autoComplete="current-password" required maxLength={128} /></label>
    {loi && <p role="alert">{loi}</p>}
    <button disabled={dangGui}>Đăng nhập</button>
  </form>
}

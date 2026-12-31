import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { AppButton, Button, DaiTheSoLieu, DataTable, Page, PageCaption, SelectboxBase, TextInput, type DataTableColumn, type SelectOption } from '../../components-ui'
import { giangVienApi as api, type GiangVien } from '../../api/giangVienApi'
import type { LuaChon } from '../../api/daoTaoApi'
import { HopThoai, NutLuu } from '../tong-quan/HopThoai'
import './GiangVienPage.css'

export const TRANG_THAI_GV: Record<string, string> = { DANG_DAY: 'Đang dạy', NGHI_PHEP: 'Nghỉ phép', NGHI_VIEC: 'Nghỉ việc', CHUA_HO_SO: 'Chưa tạo hồ sơ' }

const CAC_TRANG_THAI: SelectOption[] = Object.entries(TRANG_THAI_GV)
  .filter(([value]) => value !== 'CHUA_HO_SO')
  .map(([value, label]) => ({ value, label }))
const so = (value: number) => value.toLocaleString('vi-VN')

export default function GiangVienPage({ suaDuoc }: { suaDuoc: boolean }) {
  const [ds, setDs] = useState<GiangVien[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [tuKhoa, setTuKhoa] = useState('')
  const [hocKy, setHocKy] = useState('')
  const [trangThai, setTrangThai] = useState('')
  const [sua, setSua] = useState<Partial<GiangVien> | null>(null)
  const [dangTai, setDangTai] = useState(true)
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')

  const baoLoi = (e: Error) => { setTin(''); setLoi(e.message) }
  const tai = () => {
    setDangTai(true)
    return api.danhSach(tuKhoa, hocKy).then(
      rows => { setDs(rows); setLoi('') },
      baoLoi,
    ).finally(() => setDangTai(false))
  }
  const taiLc = () => suaDuoc ? api.luaChon().then(setLc, baoLoi) : Promise.resolve()

  useEffect(() => { void taiLc() }, [])
  useEffect(() => { void tai() }, [tuKhoa, hocKy])

  const hienThi = useMemo(
    () => trangThai ? ds.filter(g => g.trang_thai === trangThai) : ds,
    [ds, trangThai],
  )
  const tongLop = hienThi.reduce((tong, g) => tong + g.so_lop, 0)
  const tongTinChi = hienThi.reduce((tong, g) => tong + g.tong_tin_chi, 0)
  const dangDay = hienThi.filter(g => g.trang_thai === 'DANG_DAY').length

  const xong = async (thongDiep: string) => {
    setLoi('')
    setSua(null)
    await Promise.all([tai(), taiLc()])
    setTin(thongDiep)
  }

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    api.luu({
      id: sua?.id ?? 0,
      tai_khoan_id: Number(f.get('tk') ?? sua?.tai_khoan_id),
      ma_gv: String(f.get('ma_gv')),
      hoc_vi: String(f.get('hoc_vi')) || null,
      trang_thai: String(f.get('tt')),
    }).then(
      () => xong(sua?.id ? 'Cập nhật hồ sơ giảng viên thành công.' : 'Tạo hồ sơ giảng viên thành công.'),
      baoLoi,
    )
  }

  const cot: DataTableColumn<GiangVien>[] = [
    { key: 'ma_gv', tieuDe: 'Mã GV', render: g => <strong>{g.ma_gv ?? '—'}</strong> },
    { key: 'ho_ten', tieuDe: 'Giảng viên', render: g => <span className="gv-ten">{g.ho_ten}<small>{g.ten_bo_mon ?? 'Chưa gán bộ môn'}</small></span> },
    { key: 'hoc_vi', tieuDe: 'Học vị', render: g => g.hoc_vi ?? '—' },
    { key: 'hoc_ky', tieuDe: 'Học kỳ', render: g => g.hoc_ky ?? '—' },
    { key: 'so_lop', tieuDe: 'Số lớp', canLe: 'giua', render: g => so(g.so_lop) },
    { key: 'tong_tin_chi', tieuDe: 'Tín chỉ', canLe: 'giua', render: g => so(g.tong_tin_chi) },
    { key: 'trang_thai', tieuDe: 'Trạng thái', render: g => (
      <span className={`gv-trang-thai gv-trang-thai-${g.trang_thai.toLocaleLowerCase()}`}>
        {TRANG_THAI_GV[g.trang_thai] ?? g.trang_thai}
      </span>
    ) },
    ...(suaDuoc ? [{
      key: 'thao-tac',
      tieuDe: '',
      render: (g: GiangVien) => !g.id && !g.ten_bo_mon
        ? <Button bienThe="vien" kichThuoc="nho" disabled title="Gán bộ môn cho tài khoản trước khi tạo hồ sơ">Gán bộ môn trước</Button>
        : <Button bienThe="vien" kichThuoc="nho" onClick={() => setSua(g.id ? g : { id: 0, tai_khoan_id: g.tai_khoan_id })}>{g.id ? 'Sửa' : 'Tạo hồ sơ'}</Button>,
    }] : []),
  ]

  return (
    <Page>
      <PageCaption
        tieuDe="Quản lý giảng viên"
        moTa="Theo dõi hồ sơ và khối lượng giảng dạy theo học kỳ trong phạm vi được phân quyền."
      >
        {suaDuoc && <AppButton onClick={() => setSua({})}>Thêm giảng viên</AppButton>}
      </PageCaption>

      {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
      {loi && <p className="gv-loi" role="alert">{loi}</p>}

      <section className="gv-kpi" aria-label="Tổng quan giảng viên">
        <DaiTheSoLieu nhan="Giảng viên trong danh sách" giaTri={so(hienThi.length)} chiTiet="Theo tìm kiếm và bộ lọc hiện tại" />
        <DaiTheSoLieu nhan="Đang giảng dạy" giaTri={so(dangDay)} bienThe="xanh-la" chiTiet="Hồ sơ có trạng thái đang dạy" />
        <DaiTheSoLieu nhan="Tổng lớp được phân công" giaTri={so(tongLop)} bienThe="tim" chiTiet={hocKy ? `Học kỳ ${hocKy}` : 'Học kỳ mới nhất có lớp'} />
        <DaiTheSoLieu nhan="Tổng tín chỉ" giaTri={so(tongTinChi)} bienThe="cam" chiTiet="Trong danh sách đang hiển thị" />
      </section>

      <section className="gv-bang">
        <header className="gv-bang-dau">
          <div>
            <h2>Danh sách giảng viên</h2>
            <p>{dangTai ? 'Đang tải dữ liệu...' : `${so(hienThi.length)} giảng viên`}</p>
          </div>
          <div className="gv-bo-loc">
            <TextInput
              nhan="Tìm giảng viên"
              aria-label="Tìm theo mã hoặc họ tên"
              placeholder="Nhập mã hoặc họ tên"
              value={tuKhoa}
              onChange={e => setTuKhoa(e.target.value)}
            />
            <TextInput
              nhan="Học kỳ"
              aria-label="Lọc theo học kỳ"
              placeholder="Để trống: học kỳ mới nhất"
              maxLength={20}
              value={hocKy}
              onChange={e => setHocKy(e.target.value)}
            />
            <SelectboxBase
              nhan="Trạng thái"
              aria-label="Lọc theo trạng thái"
              value={trangThai}
              onChange={e => setTrangThai(e.target.value)}
              options={CAC_TRANG_THAI}
              placeholder="Mọi trạng thái"
            />
            <Button bienThe="vien" onClick={() => void tai()} disabled={dangTai}>Làm mới</Button>
          </div>
        </header>
        {dangTai && !ds.length
          ? <p className="gv-trong">Đang tải danh sách giảng viên...</p>
          : <DataTable
              columns={cot}
              rows={hienThi}
              rowKey={g => g.id || -g.tai_khoan_id}
              emptyMessage="Không tìm thấy giảng viên phù hợp."
              caption="Danh sách giảng viên và khối lượng giảng dạy"
            />}
        <p className="gv-ghi-chu">Danh sách lấy theo phạm vi quyền; tài khoản chưa có hồ sơ được đánh dấu riêng. Quản trị viên/Phòng đào tạo cũng thấy tài khoản chưa gán bộ môn để hoàn thiện phân công.</p>
      </section>

      <HopThoai
        mo={sua !== null}
        loai={sua?.id ? 'sua' : 'them'}
        tieuDe={sua?.id ? 'Cập nhật hồ sơ giảng viên' : 'Thêm mới hồ sơ giảng viên'}
        moTa="Khai báo mã giảng viên, học vị và trạng thái giảng dạy"
        nho
        onDong={() => setSua(null)}
      >
        {sua && <form key={sua.id || sua.tai_khoan_id || 0} onSubmit={luu}>
          <div className="ht-than">
            {sua.id ? (
              <div className="ht-tom-tat">
                <div className="ht-tom-tat-trai">
                  <span className="ht-ma-tag">{sua.ma_gv}</span>
                  <span className="ht-tom-tat-ten">{sua.ho_ten}</span>
                </div>
                <span className="ht-tom-tat-phu">{sua.ten_bo_mon ?? ''}</span>
              </div>
            ) : null}
            <div className="ht-luoi-2">
              {!sua.id && (
                <div className="ht-truong ht-truong-rong">
                  <label className="ht-nhan" htmlFor="gv-tk">Tài khoản giảng viên<span className="ht-bat-buoc">*</span></label>
                  <select id="gv-tk" name="tk" className="ht-o-chon" required defaultValue={String(sua.tai_khoan_id ?? '')}>
                    <option value="">Chọn tài khoản</option>
                    {lc.filter(x => x.nhom === 'TK').map(x => <option key={x.id} value={x.id}>{x.ten}</option>)}
                  </select>
                  {!lc.some(x => x.nhom === 'TK') && (
                    <p className="gv-loi" role="alert" style={{ margin: '4px 0 0' }}>Chưa có tài khoản giảng viên thuộc phạm vi quản lý và đã được gán bộ môn.</p>
                  )}
                </div>
              )}
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="gv-ma">Mã giảng viên<span className="ht-bat-buoc">*</span></label>
                <input id="gv-ma" name="ma_gv" className="ht-o-nhap" required maxLength={20} defaultValue={sua.ma_gv ?? ''} />
              </div>
              <div className="ht-truong">
                <label className="ht-nhan" htmlFor="gv-hv">Học vị</label>
                <input id="gv-hv" name="hoc_vi" className="ht-o-nhap" maxLength={50} defaultValue={sua.hoc_vi ?? ''} />
              </div>
              <div className="ht-truong ht-truong-rong">
                <label className="ht-nhan" htmlFor="gv-tt">Trạng thái</label>
                <select id="gv-tt" name="tt" className="ht-o-chon" defaultValue={sua.trang_thai ?? 'DANG_DAY'}>
                  {CAC_TRANG_THAI.map(t => <option key={t.value} value={t.value}>{t.label}</option>)}
                </select>
              </div>
            </div>
          </div>
          <footer className="ht-chan">
            <div className="ht-chan-phai">
              <button type="button" className="ht-nut-huy" onClick={() => setSua(null)}>Hủy bỏ</button>
              <NutLuu nhan={sua.id ? 'Lưu thay đổi' : 'Lưu hồ sơ mới'} />
            </div>
          </footer>
        </form>}
      </HopThoai>
    </Page>
  )
}

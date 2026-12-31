import { useEffect, useMemo, useState, type FormEvent } from 'react'
import { BookIcon, CheckCircleIcon, ClockIcon, DownloadIcon, MortarBoardIcon, PeopleIcon, PlusIcon, SearchIcon, StackIcon, TrashIcon } from '@primer/octicons-react'
import { ctdtApi, type TienQuyet } from '../../api/ctdtApi'
import { daoTaoApi, type Dong, type LuaChon } from '../../api/daoTaoApi'
import { ChonMuc } from '../tong-quan/ChonMuc'
import { HopThoai, HopThoaiXacNhanXoa, NutLuu } from '../tong-quan/HopThoai'
import './DaoTaoPage.css'

const CAU_HINH = {
  DAO_TAO: {
    loai: 'nganh',
    ten: 'Ngành',
    tieuDe: 'Quản lý danh mục ngành đào tạo',
    moTa: 'Quản lý mã ngành, đơn vị khoa phụ trách và cấu trúc đào tạo',
    cha: 'Khoa',
    so: '',
  },
  HOC_PHAN: {
    loai: 'hoc-phan',
    ten: 'Học phần',
    tieuDe: 'Quản lý danh mục học phần',
    moTa: 'Chuẩn hóa mã học phần, định mức tín chỉ, học phần tiên quyết và trạng thái phê duyệt',
    cha: 'Bộ môn',
    so: 'Số tín chỉ',
  },
  LOP_HP: {
    loai: 'lop',
    ten: 'Lớp học phần',
    tieuDe: 'Quản lý lớp học phần',
    moTa: 'Danh sách lớp học phần, sĩ số tối đa, học kỳ và phân công giảng viên',
    cha: 'Học phần',
    so: 'Sĩ số tối đa',
  },
}

export default function DaoTaoPage({ ma, quyen }: { ma: keyof typeof CAU_HINH; quyen: string[] }) {
  const c = CAU_HINH[ma]
  const lop = ma === 'LOP_HP'
  const hocPhan = ma === 'HOC_PHAN'
  const suaDuoc = quyen.includes(`${ma}_SUA`)

  const [ds, setDs] = useState<Dong[]>([])
  const [lc, setLc] = useState<LuaChon[]>([])
  const [tq, setTq] = useState<TienQuyet[]>([])
  const [sua, setSua] = useState<Partial<Dong> | null>(null)
  const [xoaItem, setXoaItem] = useState<Dong | null>(null)
  const [tuKhoa, setTuKhoa] = useState('')
  const [chaLoc, setChaLoc] = useState('ALL')
  const [trangThaiLoc, setTrangThaiLoc] = useState<'ALL' | 'DA_DUYET' | 'NHAP'>('ALL')
  const [loi, setLoi] = useState('')
  const [tin, setTin] = useState('')

  const baoLoi = (e: Error) => {
    setTin('')
    setLoi(e.message)
  }

  const tai = () =>
    Promise.all([
      daoTaoApi.danhSach(c.loai).then(setDs),
      hocPhan ? ctdtApi.tienQuyet().then(setTq).catch(() => [] as TienQuyet[]) : Promise.resolve(),
    ]).catch(baoLoi)

  useEffect(() => {
    void tai()
    if (suaDuoc) daoTaoApi.luaChon(c.loai).then(setLc, baoLoi)
  }, [ma])

  const xong = async (thongDiep: string) => {
    setLoi('')
    await tai()
    setTin(thongDiep)
  }

  function luu(e: FormEvent<HTMLFormElement>) {
    e.preventDefault()
    const f = new FormData(e.currentTarget)
    const chu = (k: string) => String(f.get(k) ?? '') || null
    daoTaoApi
      .luu(c.loai, {
        id: sua?.id ?? 0,
        ma: chu('ma'),
        ten: chu('ten'),
        cha_id: Number(f.get('cha_id')),
        so: Number(f.get('so')) || null,
        hoc_ky: chu('hoc_ky'),
        giang_vien_id: Number(f.get('gv')) || null,
      })
      .then(() => {
        const thongDiep = sua?.id ? `Cập nhật ${c.ten.toLowerCase()} thành công.` : `Tạo ${c.ten.toLowerCase()} thành công.`
        setSua(null)
        return xong(thongDiep)
      }, baoLoi)
  }

  const dsCha = useMemo(
    () => [...new Set(ds.map(d => d.ten_cha).filter((x): x is string => Boolean(x)))],
    [ds],
  )

  const dsLoc = useMemo(() => {
    const q = tuKhoa.trim().toLowerCase()
    return ds.filter(d => {
      if (chaLoc !== 'ALL' && d.ten_cha !== chaLoc) return false
      if (hocPhan && trangThaiLoc === 'DA_DUYET' && d.trang_thai !== 'DA_DUYET') return false
      if (hocPhan && trangThaiLoc === 'NHAP' && d.trang_thai === 'DA_DUYET') return false
      if (
        q &&
        !d.ma.toLowerCase().includes(q) &&
        !(d.ten ?? '').toLowerCase().includes(q) &&
        !(d.ten_cha ?? '').toLowerCase().includes(q)
      ) {
        return false
      }
      return true
    })
  }, [ds, chaLoc, trangThaiLoc, tuKhoa, hocPhan])

  const soDaDuyet = ds.filter(d => d.trang_thai === 'DA_DUYET').length
  const soChoDuyet = ds.length - soDaDuyet
  const mapTq = useMemo(() => {
    const m = new Map<number, string[]>()
    for (const t of tq) {
      const cu = m.get(t.hoc_phan_id) ?? []
      cu.push(t.ma_tien_quyet)
      m.set(t.hoc_phan_id, cu)
    }
    return m
  }, [tq])

  const laSua = Boolean(sua?.id)

  return (
    <>
      <div className="dt-dau">
        <div>
          <h1>{c.tieuDe}</h1>
          <p>{c.moTa}</p>
        </div>
        <div className="dt-cong-cu">
          {dsCha.length > 0 && (
            <ChonMuc
              ariaLabel={`Lọc theo ${c.cha}`}
              giaTri={chaLoc}
              danhSach={[
                { giaTri: 'ALL', nhan: `Tất cả ${c.cha} (${ds.length})` },
                ...dsCha.map(ten => ({ giaTri: ten, nhan: ten })),
              ]}
              onChange={setChaLoc}
            />
          )}
          {quyen.includes('DAO_TAO_XUAT') && (
            <a className="dt-nut-phu" href={`/api/dao-tao/${c.loai}/xuat`} download>
              <DownloadIcon size={14} /> Xuất CSV
            </a>
          )}
          {suaDuoc && (
            <button type="button" className="dt-nut-chinh" onClick={() => setSua({})}>
              <PlusIcon size={14} /> Tạo {c.ten.toLowerCase()} mới
            </button>
          )}
        </div>
      </div>

      {hocPhan ? (
        <div className="dt-kpi-luoi">
          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Tổng số học phần</span>
              <span className="dt-kpi-so">{ds.length} HP</span>
              <span className="dt-kpi-phu">Thuộc {dsCha.length} bộ môn</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
              <BookIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Đã phê duyệt</span>
              <span className="dt-kpi-so" style={{ color: '#15803d' }}>{soDaDuyet} HP</span>
              <span className="dt-kpi-phu">{ds.length ? `${Math.round((1000 * soDaDuyet) / ds.length) / 10}% danh mục` : '0%'}</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
              <CheckCircleIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Chờ phê duyệt</span>
              <span className="dt-kpi-so" style={{ color: soChoDuyet ? '#d97706' : '#0f172a' }}>{soChoDuyet} HP</span>
              <span className="dt-kpi-phu">{ds.length ? `${Math.round((1000 * soChoDuyet) / ds.length) / 10}% danh mục` : '0%'}</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
              <ClockIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Có học phần tiên quyết</span>
              <span className="dt-kpi-so">{mapTq.size} HP</span>
              <span className="dt-kpi-phu">Theo cấu hình tiên quyết</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#ede9fe', color: '#4f46e5' }}>
              <StackIcon size={17} />
            </span>
          </div>
        </div>
      ) : (
        <div className="dt-kpi-luoi" style={{ gridTemplateColumns: 'repeat(3, minmax(0, 1fr))' }}>
          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Tổng số {c.ten.toLowerCase()}</span>
              <span className="dt-kpi-so">{ds.length}</span>
              <span className="dt-kpi-phu">Đang quản lý trong hệ thống</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#e8f0fe', color: '#1d4ed8' }}>
              <MortarBoardIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">Số {c.cha.toLowerCase()}</span>
              <span className="dt-kpi-so">{dsCha.length}</span>
              <span className="dt-kpi-phu">Đơn vị phụ trách</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#dcfce7', color: '#15803d' }}>
              <StackIcon size={17} />
            </span>
          </div>

          <div className="dt-kpi-the">
            <div className="dt-kpi-chu">
              <span className="dt-kpi-nhan">{lop ? 'Đã phân công giảng viên' : 'Kết quả lọc'}</span>
              <span className="dt-kpi-so">
                {lop ? ds.filter(d => d.giang_vien_id != null).length : dsLoc.length}
              </span>
              <span className="dt-kpi-phu">{lop ? `Trên tổng ${ds.length} lớp` : 'Đang hiển thị'}</span>
            </div>
            <span className="dt-kpi-icon" style={{ background: '#fef3c7', color: '#d97706' }}>
              <PeopleIcon size={17} />
            </span>
          </div>
        </div>
      )}

      {tin && <p className="thong-bao-thanh-cong" role="status">{tin}</p>}
      {loi && <p role="alert">{loi}</p>}

      <section className="khoi">
        <div className="dt-thanh-loc">
          <div className="dt-loc-trai">
            <div className="dt-o-tim">
              <SearchIcon size={14} />
              <input
                placeholder={`Tìm mã hoặc tên ${c.ten.toLowerCase()}...`}
                value={tuKhoa}
                onChange={e => setTuKhoa(e.target.value)}
              />
            </div>
            {hocPhan && (
              <div className="dt-loc-pills">
                <button
                  type="button"
                  className={trangThaiLoc === 'ALL' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'}
                  onClick={() => setTrangThaiLoc('ALL')}
                >
                  Tất cả ({ds.length})
                </button>
                <button
                  type="button"
                  className={trangThaiLoc === 'DA_DUYET' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'}
                  onClick={() => setTrangThaiLoc('DA_DUYET')}
                >
                  Đã duyệt ({soDaDuyet})
                </button>
                <button
                  type="button"
                  className={trangThaiLoc === 'NHAP' ? 'dt-pill-nut dang-chon' : 'dt-pill-nut'}
                  onClick={() => setTrangThaiLoc('NHAP')}
                >
                  Chờ duyệt ({soChoDuyet})
                </button>
              </div>
            )}
          </div>
          <span style={{ fontSize: 12.5, color: '#64748b' }}>Hiển thị {dsLoc.length} {c.ten.toLowerCase()}</span>
        </div>

        <div className="cuon">
          <table className="tq-bang">
            <thead>
              <tr>
                <th>Mã</th>
                <th>{c.ten}</th>
                <th>{c.cha}</th>
                {c.so && <th>{c.so}</th>}
                {lop && <><th>Học kỳ</th><th>Giảng viên</th></>}
                {hocPhan && <th>Trạng thái</th>}
                <th>Thao tác</th>
              </tr>
            </thead>
            <tbody>
              {dsLoc.map(d => {
                const dsTq = mapTq.get(d.id)
                return (
                  <tr key={d.id}>
                    <td><strong>{d.ma}</strong></td>
                    <td>
                      <strong>{d.ten}</strong>
                      {hocPhan && dsTq && dsTq.length > 0 && (
                        <span className="dt-ten-phu">Tiên quyết: {dsTq.join(', ')}</span>
                      )}
                    </td>
                    <td>{d.ten_cha}</td>
                    {c.so && <td>{d.so}</td>}
                    {lop && <><td>{d.hoc_ky}</td><td>{d.ten_giang_vien ?? 'Chưa phân công'}</td></>}
                    {hocPhan && (
                      <td>
                        <span className={d.trang_thai === 'DA_DUYET' ? 'dt-tag-xanh' : 'dt-tag-cam'}>
                          {d.trang_thai === 'DA_DUYET' ? 'Đã duyệt' : 'Chờ duyệt'}
                        </span>
                      </td>
                    )}
                    <td>
                      <div className="dt-thao-tac">
                        {suaDuoc && (
                          <>
                            <button type="button" className="dt-nut-sua" onClick={() => setSua(d)}>
                              Sửa
                            </button>
                            <button type="button" className="dt-nut-xoa" onClick={() => setXoaItem(d)}>
                              Xóa
                            </button>
                          </>
                        )}
                        {d.trang_thai === 'NHAP' && quyen.includes('HOC_PHAN_DUYET') && (
                          <button
                            type="button"
                            className="dt-nut-duyet"
                            onClick={() => daoTaoApi.duyet(d.id).then(() => xong('Duyệt học phần thành công.'), baoLoi)}
                          >
                            Duyệt
                          </button>
                        )}
                      </div>
                    </td>
                  </tr>
                )
              })}
              {!dsLoc.length && (
                <tr><td colSpan={8}>Chưa có dữ liệu trong phạm vi của bạn.</td></tr>
              )}
            </tbody>
          </table>
        </div>
      </section>

      <HopThoai
        mo={sua !== null}
        loai={laSua ? 'sua' : 'them'}
        tieuDe={laSua ? `Chỉnh sửa thông tin ${c.ten.toLowerCase()}` : `Thêm mới ${c.ten.toLowerCase()}`}
        moTa={
          laSua
            ? `Cập nhật thông tin ${c.ten.toLowerCase()} trong danh mục đào tạo`
            : `Khai báo thông tin ${c.ten.toLowerCase()} mới vào danh mục đào tạo toàn trường`
        }
        onDong={() => setSua(null)}
      >
        {sua && (
          <form key={sua.id ?? 0} onSubmit={luu}>
            <div className="ht-than">
              {laSua && (
                <div className="ht-tom-tat">
                  <div className="ht-tom-tat-trai">
                    <span className="ht-ma-tag">{sua.ma}</span>
                    <span className="ht-tom-tat-ten">{sua.ten ?? sua.ma}</span>
                  </div>
                  <span className="ht-tom-tat-phu">{sua.ten_cha ?? c.cha}</span>
                </div>
              )}

              <div className="ht-luoi-2">
                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="dt-ma">
                    Mã {c.ten.toLowerCase()}<span className="ht-bat-buoc">*</span>
                  </label>
                  <input
                    id="dt-ma"
                    name="ma"
                    className="ht-o-nhap"
                    required
                    maxLength={20}
                    defaultValue={sua.ma ?? ''}
                    placeholder={hocPhan ? 'VD: IT4510' : 'Nhập mã...'}
                  />
                </div>

                <div className="ht-truong">
                  <label className="ht-nhan" htmlFor="dt-cha">
                    {c.cha} phụ trách<span className="ht-bat-buoc">*</span>
                  </label>
                  <select id="dt-cha" name="cha_id" className="ht-o-chon" required defaultValue={sua.cha_id ?? ''}>
                    <option value="">Chọn {c.cha.toLowerCase()}</option>
                    {lc.filter(x => x.nhom === 'CHA').map(x => (
                      <option key={x.id} value={x.id}>{x.ten}</option>
                    ))}
                  </select>
                </div>

                {!lop && (
                  <div className="ht-truong ht-truong-rong">
                    <label className="ht-nhan" htmlFor="dt-ten">
                      Tên {c.ten.toLowerCase()}<span className="ht-bat-buoc">*</span>
                    </label>
                    <input
                      id="dt-ten"
                      name="ten"
                      className="ht-o-nhap"
                      required
                      maxLength={200}
                      defaultValue={sua.ten ?? ''}
                      placeholder={`Nhập tên ${c.ten.toLowerCase()}...`}
                    />
                  </div>
                )}

                {c.so && (
                  <div className="ht-truong">
                    <label className="ht-nhan" htmlFor="dt-so">
                      {c.so}<span className="ht-bat-buoc">*</span>
                    </label>
                    <input
                      id="dt-so"
                      name="so"
                      type="number"
                      className="ht-o-nhap"
                      required
                      min={1}
                      max={lop ? 500 : 20}
                      defaultValue={sua.so ?? ''}
                    />
                  </div>
                )}

                {lop && (
                  <>
                    <div className="ht-truong">
                      <label className="ht-nhan" htmlFor="dt-hk">
                        Học kỳ<span className="ht-bat-buoc">*</span>
                      </label>
                      <input
                        id="dt-hk"
                        name="hoc_ky"
                        className="ht-o-nhap"
                        required
                        maxLength={20}
                        placeholder="2026-2027.1"
                        defaultValue={sua.hoc_ky ?? ''}
                      />
                    </div>
                    <div className="ht-truong ht-truong-rong">
                      <label className="ht-nhan" htmlFor="dt-gv">Giảng viên</label>
                      <select id="dt-gv" name="gv" className="ht-o-chon" defaultValue={sua.giang_vien_id ?? ''}>
                        <option value="">Chưa phân công</option>
                        {lc.filter(x => x.nhom === 'GV').map(x => (
                          <option key={x.id} value={x.id}>{x.ten}</option>
                        ))}
                      </select>
                    </div>
                  </>
                )}
              </div>
            </div>

            <footer className="ht-chan">
              {laSua && sua.id && (
                <button
                  type="button"
                  className="ht-nut-xoa-chu"
                  onClick={() => {
                    const muc = ds.find(x => x.id === sua.id) ?? (sua as Dong)
                    setSua(null)
                    setXoaItem(muc)
                  }}
                >
                  <TrashIcon size={14} /> Xóa {c.ten.toLowerCase()} này
                </button>
              )}
              <div className="ht-chan-phai">
                <button type="button" className="ht-nut-huy" onClick={() => setSua(null)}>Hủy bỏ</button>
                <NutLuu nhan={laSua ? 'Lưu thay đổi' : `Lưu ${c.ten.toLowerCase()} mới`} />
              </div>
            </footer>
          </form>
        )}
      </HopThoai>

      <HopThoaiXacNhanXoa
        mo={xoaItem !== null}
        tieuDe={`Xác nhận xóa ${c.ten.toLowerCase()}`}
        maXacNhan={xoaItem?.ma ?? ''}
        tenDoiTuong={xoaItem?.ten ?? xoaItem?.ma ?? ''}
        thongTinPhu={
          xoaItem
            ? `${xoaItem.ten_cha ?? ''}${xoaItem.so ? ` · ${c.so}: ${xoaItem.so}` : ''}`
            : undefined
        }
        trangThaiTag={hocPhan ? (xoaItem?.trang_thai === 'DA_DUYET' ? 'Đã duyệt' : 'Chờ duyệt') : undefined}
        canhBao={`Dữ liệu liên quan đến ${c.ten.toLowerCase()} này (lớp học phần, kết quả học tập, chương trình đào tạo) cần được bảo toàn.`}
        onDong={() => setXoaItem(null)}
        onXacNhan={() => {
          throw new Error(`Chức năng xóa ${c.ten.toLowerCase()} hiện chưa được kích hoạt ở máy chủ để bảo toàn dữ liệu liên kết.`)
        }}
      />
    </>
  )
}

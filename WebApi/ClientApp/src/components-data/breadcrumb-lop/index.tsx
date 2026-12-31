export type DuongDan = {
  nhan: string
  onClick?: () => void
}

export type BreadcrumbLopProps = {
  danhSach: readonly DuongDan[]
  ariaLabel?: string
}

export function BreadcrumbLop({ danhSach, ariaLabel = 'Đường dẫn lớp' }: BreadcrumbLopProps) {
  return (
    <nav aria-label={ariaLabel}>
      <ol className="cd-breadcrumb">
        {danhSach.map((muc, index) => {
          const hienTai = index === danhSach.length - 1
          return (
            <li key={`${muc.nhan}-${index}`}>
              {muc.onClick && !hienTai
                ? <button type="button" onClick={muc.onClick}>{muc.nhan}</button>
                : <span aria-current={hienTai ? 'page' : undefined}>{muc.nhan}</span>}
            </li>
          )
        })}
      </ol>
    </nav>
  )
}
